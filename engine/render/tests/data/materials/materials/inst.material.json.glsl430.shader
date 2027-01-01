{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _7490[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[75];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 7) in vec3 fa_lm;\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_fog_behind;\nfloat fa_fog_behind_k;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _11174;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _11174 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _11174 = uv;\n    }\n    return _11174;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _2357 = fa_mesh_fs_params[19].x < 0.0;\n    bool _2364;\n    if (!_2357)\n    {\n        _2364 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _2364 = _2357;\n    }\n    bool _2372;\n    if (!_2364)\n    {\n        _2372 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _2372 = _2364;\n    }\n    bool _2379;\n    if (!_2372)\n    {\n        _2379 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _2379 = _2372;\n    }\n    bool _2386;\n    if (!_2379)\n    {\n        _2386 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _2386 = _2379;\n    }\n    if (_2386)\n    {\n        return vec4(0.0);\n    }\n    vec4 _2395 = vec4(world_pos, 1.0);\n    float _2401 = dot(fa_mesh_fs_params[16], _2395);\n    if (!(_2401 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _2423 = vec2(dot(fa_mesh_fs_params[14], _2395), dot(fa_mesh_fs_params[15], _2395)) / vec2(_2401);\n    int _2427 = int(fa_mesh_fs_params[18].x);\n    int _2431 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _2431) + clamp(int(floor(((_2423.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _2431 - 1)) * _2427)) + clamp(int(floor(((_2423.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _2427 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2507 = fa_cluster_texel(param);\n    return ivec2(int(_2507.x), int(_2507.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _9472 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _9475 = fwidth(_9472);\n    bool _9478 = fa_mesh_fs_params[25].y > 0.5;\n    bool _9485;\n    if (!_9478)\n    {\n        _9485 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _9485 = _9478;\n    }\n    if (_9485)\n    {\n        fa_rt_slope = min(1.5 * _9475, 0.100000001490116119384765625 * _9472);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _9500 = fa_cluster_lookup(param);\n    fa_cl_slot = _9500.x;\n    fa_cl_local = _9500.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _10745;\n    if (info.x < 0.0)\n    {\n        _10745 = (-1.0) - info.x;\n    }\n    else\n    {\n        _10745 = info.x;\n    }\n    int _10756 = int(_10745);\n    int param = _10756 + (level >> 1);\n    vec4 _10763 = fa_vt_texel(param);\n    vec2 _10768;\n    if ((level & 1) == 0)\n    {\n        _10768 = _10763.xy;\n    }\n    else\n    {\n        _10768 = _10763.zw;\n    }\n    vec2 _10786 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _10789 = fract(uv);\n    vec2 _10803 = min(floor((_10789 * _10786) * vec2(0.0078125)), ceil(_10786 * vec2(0.0078125)) - vec2(1.0));\n    int _10819 = (int(_10768.x) + (int(_10803.y) * int(_10768.y))) + int(_10803.x);\n    int param_1 = (_10756 + 8) + (_10819 >> 2);\n    vec4 _10827 = fa_vt_texel(param_1);\n    int _10830 = _10819 & 3;\n    float _10834;\n    if (_10830 == 0)\n    {\n        _10834 = _10827.x;\n    }\n    else\n    {\n        float _10842;\n        if (_10830 == 1)\n        {\n            _10842 = _10827.y;\n        }\n        else\n        {\n            float _10850;\n            if (_10830 == 2)\n            {\n                _10850 = _10827.z;\n            }\n            else\n            {\n                _10850 = _10827.w;\n            }\n            _10842 = _10850;\n        }\n        _10834 = _10842;\n    }\n    float _10864 = max(_10834 - 1.0, 0.0);\n    float _10868 = floor(_10864 * 0.000244140625);\n    float _10873 = _10864 - (_10868 * 4096.0);\n    float _10877 = floor(_10873 * 0.015625);\n    vec2 _10893 = max(floor(info.yz * exp2(-_10868)), vec2(1.0));\n    return vec4((((vec2(_10873 - (_10877 * 64.0), _10877) * 136.0) + vec2(4.0)) + clamp((_10789 * _10893) - (min(floor(_10803 * exp2(float(level) - _10868)), ceil(_10893 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _10893 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _10946 = dx * info.yz;\n    vec2 _10951 = dy * info.yz;\n    float _10955 = dot(_10946, _10946);\n    float _10959 = dot(_10951, _10951);\n    float _10980 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10989 = clamp((0.5 * log2(max(max(min(_10955, _10959), max(_10955, _10959) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _10980);\n    float _10992 = floor(_10989);\n    weight = _10989 - _10992;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_10992);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_10992 + 1.0, _10980));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _11019 = dx * tap.zw;\n    vec2 _11024 = dy * tap.zw;\n    float _11032 = max(length(_11019), length(_11024)) * side;\n    float _11036;\n    if (_11032 > 4.0)\n    {\n        _11036 = 4.0 / _11032;\n    }\n    else\n    {\n        _11036 = 1.0;\n    }\n    return vec4(_11019 * _11036, _11024 * _11036);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _11078 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _11084 = min(_11078, vec2(128.0) - _11078);\n    vec3 _11097 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _11105 = bvec3(min(_11084.x, _11084.y) < 2.0);\n    return vec4(vec3(_11105.x ? vec3(0.0).x : _11097.x, _11105.y ? vec3(0.0).y : _11097.y, _11105.z ? vec3(0.0).z : _11097.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _11158 = fa_linear_to_srgb(param);\n        c = _11158;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _11166 = fa_srgb_to_linear(param_1);\n            c = _11166;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _1095;\n    if (i.front_facing)\n    {\n        _1095 = i.world_normal;\n    }\n    else\n    {\n        _1095 = -i.world_normal;\n    }\n    vec3 _1118 = normalize(i.world_tangent.xyz - (_1095 * dot(_1095, i.world_tangent.xyz)));\n    vec3 _1141 = normalize(((_1118 * m.x) + ((cross(_1095, _1118) * i.world_tangent.w) * m.y)) + (_1095 * m.z));\n    vec3 _1144;\n    if (i.front_facing)\n    {\n        _1144 = _1141;\n    }\n    else\n    {\n        _1144 = -_1141;\n    }\n    return _1144;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _11303 = dFdx(i.uv);\n    vec2 _11307 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _11303;\n        vec2 param_3 = _11307;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _11303;\n        vec2 param_9 = _11307;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _11347 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _11303;\n        vec2 param_13 = _11307;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _11358 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _11347.xy, _11347.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _11358.xy, _11358.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _11417 = fa_tex_fix(param_21, param_22);\n    vec4 _17527 = base_t;\n    _17527.x = _11417.x;\n    _17527.y = _11417.y;\n    _17527.z = _11417.z;\n    base_t = _17527;\n    vec4 _11431 = (_17527 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _17158 = i.world_normal;\n    vec2 _17181 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _11451 = dFdx(i.uv);\n        vec2 _11455 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _11451;\n            vec2 param_26 = _11455;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _11451;\n            vec2 param_32 = _11455;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _11494 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _11451;\n            vec2 param_36 = _11455;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _11505 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _11494.xy, _11494.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _11505.xy, _11505.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _11564 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_11564 * 2.0) - vec3(1.0);\n        bool _11571 = fa_mesh_fs_params[58].w > 0.5;\n        bool _11578;\n        if (_11571)\n        {\n            _11578 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _11578 = _11571;\n        }\n        if (_11578)\n        {\n            _17181 = m.xy;\n        }\n        else\n        {\n            vec3 _11587 = m;\n            vec2 _11589 = _11587.xy * fa_mesh_fs_params[6].x;\n            vec3 _17536 = _11587;\n            _17536.x = _11589.x;\n            _17536.y = _11589.y;\n            m = _17536;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _17536;\n            _17158 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _11603 = dFdx(i.uv);\n    vec2 _11607 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _11603;\n        vec2 param_51 = _11607;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _11603;\n        vec2 param_57 = _11607;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _11646 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _11603;\n        vec2 param_61 = _11607;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _11657 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _11646.xy, _11646.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _11657.xy, _11657.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _11715 = fa_tex_fix(param_69, param_70);\n    vec4 _17540 = mrt;\n    _17540.x = _11715.x;\n    _17540.y = _11715.y;\n    _17540.z = _11715.z;\n    mrt = _17540;\n    vec2 _11739 = dFdx(i.uv);\n    vec2 _11743 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _11739;\n        vec2 param_74 = _11743;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _11739;\n        vec2 param_80 = _11743;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _11782 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _11739;\n        vec2 param_84 = _11743;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _11793 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _11782.xy, _11782.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _11793.xy, _11793.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _11852 = fa_tex_fix(param_92, param_93);\n    vec2 _11864 = dFdx(i.uv);\n    vec2 _11868 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _11864;\n        vec2 param_97 = _11868;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _11864;\n        vec2 param_103 = _11868;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _11907 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _11864;\n        vec2 param_107 = _11868;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _11918 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _11907.xy, _11907.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _11918.xy, _11918.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _11988 = fa_tex_fix(param_115, param_116);\n    float _17163 = fa_mesh_fs_params[20].x;\n    float _17164 = fa_mesh_fs_params[20].y;\n    float _17167 = fa_mesh_fs_params[20].z;\n    float _17166 = fa_mesh_fs_params[21].w;\n    float _17169 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _17163 *= _11852.y;\n            _17164 *= _11852.z;\n            _17166 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _17167 *= mrt.x;\n            _17169 *= mrt.w;\n        }\n    }\n    return Surface(_11431.xyz, _11431.w, _17158, clamp(fa_mesh_fs_params[5].x * _11715.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _11715.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_11852.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _11988), _17163, _17164, fa_mesh_fs_params[21].xyz, _17166, _17167, fa_mesh_fs_params[20].w, _17169, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _17181);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    vec4 _14881 = fa_light_texel(param);\n    vec2 _14886;\n    if ((level & 1) == 0)\n    {\n        _14886 = _14881.xy;\n    }\n    else\n    {\n        _14886 = _14881.zw;\n    }\n    vec2 _14904 = max(floor(g0.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _14918 = min(floor((uv * _14904) * vec2(0.0078125)), ceil(_14904 * vec2(0.0078125)) - vec2(1.0));\n    int _14934 = (int(_14886.x) + (int(_14918.y) * int(_14886.y))) + int(_14918.x);\n    int param_1 = (base_levels + 8) + (_14934 >> 2);\n    vec4 _14942 = fa_light_texel(param_1);\n    int _14945 = _14934 & 3;\n    float _14949;\n    if (_14945 == 0)\n    {\n        _14949 = _14942.x;\n    }\n    else\n    {\n        float _14957;\n        if (_14945 == 1)\n        {\n            _14957 = _14942.y;\n        }\n        else\n        {\n            float _14965;\n            if (_14945 == 2)\n            {\n                _14965 = _14942.z;\n            }\n            else\n            {\n                _14965 = _14942.w;\n            }\n            _14957 = _14965;\n        }\n        _14949 = _14957;\n    }\n    float _14979 = max(_14949 - 1.0, 0.0);\n    float _14983 = floor(_14979 * 0.000244140625);\n    float _14988 = _14979 - (_14983 * 4096.0);\n    float _14992 = floor(_14988 * 0.015625);\n    vec2 _15008 = max(floor(g0.yz * exp2(-_14983)), vec2(1.0));\n    return vec4(((vec2(_14988 - (_14992 * 64.0), _14992) * 136.0) + vec2(4.0)) + clamp((uv * _15008) - (min(floor(_14918 * exp2(float(level) - _14983)), ceil(_15008 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.0), vec2(131.0)), _15008);\n}\n\nvoid fa_ground_blend(vec3 world, inout Surface s)\n{\n    int _15055 = int(fa_mesh_fs_params[56].w + 0.5);\n    int param = _15055 - 1;\n    vec4 _15060 = fa_light_texel(param);\n    int param_1 = _15055;\n    vec4 _15065 = fa_light_texel(param_1);\n    int param_2 = _15055 + 1;\n    vec4 _15070 = fa_light_texel(param_2);\n    int param_3 = _15055 + 2;\n    vec4 _15075 = fa_light_texel(param_3);\n    int param_4 = _15055 + 3;\n    vec4 _15080 = fa_light_texel(param_4);\n    int param_5 = _15055 + 4;\n    vec4 _15085 = fa_light_texel(param_5);\n    vec4 _15091 = vec4(world, 1.0);\n    float _15098 = dot(_15065, _15091);\n    vec3 _15105 = dFdx(world);\n    vec3 _15108 = dFdy(world);\n    vec2 _15113 = _15080.xy;\n    vec2 _15116 = (vec3(dot(_15060, _15091), _15098, dot(_15070, _15091)).xz * _15113) + vec2(0.5);\n    bool _15120 = any(lessThan(_15116, vec2(0.0)));\n    bool _15127;\n    if (!_15120)\n    {\n        _15127 = any(greaterThan(_15116, vec2(1.0)));\n    }\n    else\n    {\n        _15127 = _15120;\n    }\n    if (_15127)\n    {\n        return;\n    }\n    vec3 _15133 = _15060.xyz;\n    vec3 _15137 = _15070.xyz;\n    vec2 _15145 = _15075.yz;\n    vec2 _15146 = (vec2(dot(_15133, _15105), dot(_15137, _15105)) * _15113) * _15145;\n    vec2 _15162 = (vec2(dot(_15133, _15108), dot(_15137, _15108)) * _15113) * _15145;\n    float _15166 = dot(_15146, _15146);\n    float _15170 = dot(_15162, _15162);\n    vec4 param_6 = _15075;\n    int param_7 = int(_15075.x + 0.5);\n    vec2 param_8 = _15116;\n    int param_9 = int(clamp((0.5 * log2(max(max(min(_15166, _15170), max(_15166, _15170) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _15080.z - 1.0));\n    vec4 _15203 = fa_ground_page(param_6, param_7, param_8, param_9);\n    vec2 _15208 = _15203.xy - vec2(0.5);\n    vec2 _15211 = floor(_15208);\n    ivec2 _15212 = ivec2(_15211);\n    vec2 _15223 = _15208 - _15211;\n    vec4 _15230 = texelFetch(fa_emissive_tex_fa_smp, _15212, 0);\n    vec4 _15238 = texelFetch(fa_emissive_tex_fa_smp, _15212 + ivec2(1, 0), 0);\n    vec4 _15246 = texelFetch(fa_emissive_tex_fa_smp, _15212 + ivec2(0, 1), 0);\n    vec4 _15254 = texelFetch(fa_emissive_tex_fa_smp, _15212 + ivec2(1), 0);\n    ivec2 _15261 = _15212 + ivec2(int(_15075.w + 0.5), 0);\n    vec4 _15263 = texelFetch(fa_emissive_tex_fa_smp, _15261, 0);\n    vec4 _15273 = texelFetch(fa_emissive_tex_fa_smp, _15261 + ivec2(1, 0), 0);\n    vec4 _15283 = texelFetch(fa_emissive_tex_fa_smp, _15261 + ivec2(0, 1), 0);\n    vec4 _15293 = texelFetch(fa_emissive_tex_fa_smp, _15261 + ivec2(1), 0);\n    float _15304 = ((_15230.w * 65280.0) + (_15263.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15313 = ((_15238.w * 65280.0) + (_15273.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15322 = ((_15246.w * 65280.0) + (_15283.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15331 = ((_15254.w * 65280.0) + (_15293.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15338 = _15223.x;\n    float _15346 = _15223.y;\n    float _15349 = _15085.y;\n    float _15364 = 1.0 - smoothstep(0.0, fa_mesh_fs_params[60].w, (_15098 - (_15085.x + (mix(mix(_15304, _15313, _15338), mix(_15322, _15331, _15338), _15346) * _15349))) * _15085.z);\n    if (_15364 <= 0.0)\n    {\n        return;\n    }\n    vec4 _15375 = vec4(_15338);\n    vec4 _15385 = vec4(_15346);\n    vec4 _15386 = mix(mix(_15230, _15238, _15375), mix(_15246, _15254, _15375), _15385);\n    vec4 _15403 = mix(mix(_15263, _15273, _15375), mix(_15283, _15293, _15375), _15385);\n    vec2 _15413 = vec2(1.0) / max(_15113 * _15203.zw, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _15451 = (_15403.xy * 2.0) - vec2(1.0);\n    vec3 _15471 = (normalize(vec3(-((mix(_15313 - _15304, _15331 - _15322, _15346) * _15349) / _15413.x), 1.0, -((mix(_15322 - _15304, _15331 - _15313, _15338) * _15349) / _15413.y))) * sqrt(max(1.0 - dot(_15451, _15451), 0.0))) + vec3(_15451.x, 0.0, _15451.y);\n    vec3 _15496;\n    if (_15080.w > 0.5)\n    {\n        vec3 param_10 = _15386.xyz;\n        float param_11 = 1.0;\n        vec3 _15503 = fa_tex_fix(param_10, param_11);\n        _15496 = _15503;\n    }\n    else\n    {\n        _15496 = _15386.xyz;\n    }\n    vec3 _15509 = vec3(_15364);\n    s.albedo = mix(s.albedo, _15496, _15509);\n    s.normal = normalize(mix(s.normal, normalize(((_15133 * _15471.x) + (_15065.xyz * _15471.y)) + (_15137 * _15471.z)), _15509));\n    s.roughness = mix(s.roughness, _15403.z, _15364);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2587 = rect.zw - rect.xy;\n    vec2 _2591 = _2587 * atlas;\n    vec2 _2595 = ddx * _2591;\n    vec2 _2599 = ddy * _2591;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2587), clamp(0.5 * log2(max(max(dot(_2595, _2595), dot(_2599, _2599)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2632 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2639;\n    if (!_2632)\n    {\n        _2639 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2639 = _2632;\n    }\n    if (_2639)\n    {\n        return;\n    }\n    vec3 _2645 = dFdx(world_pos);\n    vec3 _2648 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2652 = fa_cluster_texel(param);\n    int _2656 = int(_2652.w);\n    if (_2656 < 1)\n    {\n        return;\n    }\n    int _2666 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2666;\n    vec4 _2670 = fa_light_texel(param_1);\n    vec2 _2673 = _2670.yz;\n    int _2677 = int(_2670.w);\n    int param_2 = _2666 + 1;\n    vec4 _2682 = fa_light_texel(param_2);\n    float _2683 = _2682.x;\n    int _2689 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2693 = int(_2652.z);\n    vec3 _2958;\n    for (int k = 0; k < _2656; k++)\n    {\n        int _2706 = _2693 + k;\n        int param_3 = _2677 + (_2706 >> 2);\n        int _2723 = (_2666 + 2) + (int(fa_light_texel(param_3)[_2706 & 3]) * 7);\n        int param_4 = _2723 + 6;\n        vec4 _2728 = fa_light_texel(param_4);\n        if (((int(_2728.w + 0.5) >> _2689) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2723;\n        vec4 _2743 = fa_light_texel(param_5);\n        int param_6 = _2723 + 1;\n        vec4 _2748 = fa_light_texel(param_6);\n        int param_7 = _2723 + 2;\n        vec4 _2753 = fa_light_texel(param_7);\n        vec3 _2756 = _2743.xyz;\n        float _2761 = dot(_2756, world_pos) + _2743.w;\n        vec3 _2763 = _2748.xyz;\n        float _2768 = dot(_2763, world_pos) + _2748.w;\n        vec3 _2770 = _2753.xyz;\n        float _2775 = dot(_2770, world_pos) + _2753.w;\n        bool _2780 = abs(_2761) > 0.5;\n        bool _2788;\n        if (!_2780)\n        {\n            _2788 = abs(_2768) > 0.5;\n        }\n        else\n        {\n            _2788 = _2780;\n        }\n        bool _2796;\n        if (!_2788)\n        {\n            _2796 = abs(_2775) > 0.5;\n        }\n        else\n        {\n            _2796 = _2788;\n        }\n        if (_2796)\n        {\n            continue;\n        }\n        float _2811 = clamp(dot(geo_normal, normalize(_2770)) * _2728.z, 0.0, 1.0);\n        if (_2811 <= 0.0)\n        {\n            continue;\n        }\n        float _2831 = (clamp((0.5 - abs(_2775)) * 10.0, 0.0, 1.0) * _2811) * _2728.x;\n        vec2 _2839 = vec2(_2761 + 0.5, 0.5 - _2768);\n        vec2 _2849 = vec2(dot(_2756, _2645), dot(_2763, _2645));\n        vec2 _2859 = vec2(dot(_2756, _2648), dot(_2763, _2648));\n        int param_8 = _2723 + 5;\n        vec4 _2864 = fa_light_texel(param_8);\n        int param_9 = _2723 + 3;\n        vec4 _2869 = fa_light_texel(param_9);\n        int param_10 = _2723 + 4;\n        vec4 _2874 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2864.xyz;\n        bool _2884 = _2869.z > _2869.x;\n        if (_2884)\n        {\n            vec4 param_11 = _2869;\n            vec2 param_12 = _2839;\n            vec2 param_13 = _2673;\n            vec2 param_14 = _2849;\n            vec2 param_15 = _2859;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2683 > 0.5) && (_2683 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2910 = fa_dc_to_linear(param_16);\n                vec4 _17277 = tx;\n                _17277.x = _2910.x;\n                _17277.y = _2910.y;\n                _17277.z = _2910.z;\n                tx = _17277;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2831 * tex_a) * _2864.w, 0.0, 1.0)));\n        if (_2874.z > _2874.x)\n        {\n            vec4 param_17 = _2874;\n            vec2 param_18 = _2839;\n            vec2 param_19 = _2673;\n            vec2 param_20 = _2849;\n            vec2 param_21 = _2859;\n            vec4 _2954 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2683 > 1.5)\n            {\n                vec3 param_22 = _2954.xyz;\n                vec3 _2964 = fa_dc_to_srgb(param_22);\n                _2958 = _2964;\n            }\n            else\n            {\n                _2958 = _2954.xyz;\n            }\n            vec3 _2973 = (_2958 * 2.0) - vec3(1.0);\n            vec2 _2978 = _2973.xy * _2728.y;\n            vec3 _3000 = (normalize(_2756) * _2978.x) + (normalize(_2763) * _2978.y);\n            vec3 _3003 = normalize(normal);\n            normal = normalize(mix(_3003, normalize((_3003 * max(_2973.z, 0.0500000007450580596923828125)) + (_3000 - (_3003 * dot(_3003, _3000)))), vec3(clamp(_2831 * (_2884 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _12317 = ix < org.x;\n    bool _12326;\n    if (!_12317)\n    {\n        _12326 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _12326 = _12317;\n    }\n    bool _12334;\n    if (!_12326)\n    {\n        _12334 = iz < org.y;\n    }\n    else\n    {\n        _12334 = _12326;\n    }\n    bool _12343;\n    if (!_12334)\n    {\n        _12343 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _12343 = _12334;\n    }\n    if (_12343)\n    {\n        return 0.0;\n    }\n    int _12353 = ((ix & 31) * 32) + (iz & 31);\n    int _12358 = base + (_12353 >> 2);\n    vec4 _12369 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_12358 & 1023, _12358 >> 10), 0);\n    int _12372 = _12353 & 3;\n    float _12376;\n    if (_12372 == 0)\n    {\n        _12376 = _12369.x;\n    }\n    else\n    {\n        float _12384;\n        if (_12372 == 1)\n        {\n            _12384 = _12369.y;\n        }\n        else\n        {\n            float _12392;\n            if (_12372 == 2)\n            {\n                _12392 = _12369.z;\n            }\n            else\n            {\n                _12392 = _12369.w;\n            }\n            _12384 = _12392;\n        }\n        _12376 = _12384;\n    }\n    return float(y < (_12376 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _12422 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _12427 = _12422.xz - vec2(0.5);\n    vec2 _12430 = floor(_12427);\n    vec2 _12434 = _12427 - _12430;\n    int _12438 = int(_12430.x);\n    int _12442 = int(_12430.y);\n    int _12446 = int(fa_mesh_fs_params[68].x);\n    ivec2 _12454 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _12438;\n    int param_1 = _12442;\n    float _12462 = _12422.y;\n    float param_2 = _12462;\n    int param_3 = _12446;\n    ivec2 param_4 = _12454;\n    int _12470 = _12438 + 1;\n    int param_5 = _12470;\n    int param_6 = _12442;\n    float param_7 = _12462;\n    int param_8 = _12446;\n    ivec2 param_9 = _12454;\n    int _12484 = _12442 + 1;\n    int param_10 = _12438;\n    int param_11 = _12484;\n    float param_12 = _12462;\n    int param_13 = _12446;\n    ivec2 param_14 = _12454;\n    int param_15 = _12470;\n    int param_16 = _12484;\n    float param_17 = _12462;\n    int param_18 = _12446;\n    ivec2 param_19 = _12454;\n    float _12514 = _12434.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _12514), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _12514), _12434.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _12104 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _12114 = _12104 + vec3(dot(_12104, _12104.yzx + vec3(33.3300018310546875)));\n    return fract((_12114.x + _12114.y) * _12114.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _12128 = floor(p);\n    vec2 _12131 = fract(p);\n    vec2 _12139 = (_12131 * _12131) * (vec2(3.0) - (_12131 * 2.0));\n    vec2 _12144 = mod(_12128, vec2(period));\n    vec2 _12151 = mod(_12128 + vec2(1.0), vec2(period));\n    vec2 param = _12144;\n    vec2 param_1 = vec2(_12151.x, _12144.y);\n    float _12163 = _12139.x;\n    vec2 param_2 = vec2(_12144.x, _12151.y);\n    vec2 param_3 = _12151;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _12163), mix(fa_hash21(param_2), fa_hash21(param_3), _12163), _12139.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _12206 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_12206 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _12214 = xz * 3.0;\n    vec2 _12220 = mod(floor(_12214), vec2(3840.0));\n    vec2 param = _12220 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _12238 = fract(_12214) - vec2(0.5);\n    vec2 param_1 = _12220 + vec2(3.0);\n    vec2 param_2 = _12220 + vec2(29.0);\n    vec2 _12256 = _12238 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _12220 + vec2(17.0);\n    float _12268 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _12271 = length(_12256);\n    float _12276 = _12271 - (_12268 * 0.3499999940395355224609375);\n    return (_12256 / vec2(max(_12271, 9.9999997473787516355514526367188e-05))) * ((sin(_12276 * 70.0) * (((1.0 - _12268) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_12276)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_12238.x), abs(_12238.y))))) * _12206);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _12530 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _12530;\n    float _12534 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _12534;\n    float _12538 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _12538;\n    if (((_12530 <= 0.0) && (_12534 <= 0.0)) && (_12538 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _12556 = 1.0 - fa_shelter(param);\n    float _12558 = wet;\n    float _12559 = _12558 * _12556;\n    wet = _12559;\n    float _12561 = snow;\n    float _12562 = _12561 * _12556;\n    snow = _12562;\n    float _12564 = pud;\n    float _12565 = _12564 * _12556;\n    pud = _12565;\n    if (((_12559 <= 0.0) && (_12562 <= 0.0)) && (_12565 <= 0.0))\n    {\n        return;\n    }\n    vec3 _12580 = s.normal;\n    float _12584 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_12580).y);\n    float _12587 = s.metallic;\n    float _12589 = 1.0 - clamp(_12587, 0.0, 1.0);\n    float _12593 = 1.0 - _12584;\n    float _12594 = wet * _12593;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _12594) * _12589));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _12594);\n    float _12617 = (0.300000011920928955078125 * _12594) * _12589;\n    if (_12617 > s.clearcoat)\n    {\n        s.clearcoat = _12617;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _12630;\n    if (pud > 0.0)\n    {\n        _12630 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _12630 = 0.0;\n    }\n    if (_12630 > 0.0)\n    {\n        vec2 _12648 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _12648 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_12648 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _12680 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _12630) * _12593;\n        if (_12680 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_12680));\n            float _12695 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_12695 > 0.0)\n            {\n                vec2 param_5 = _12648;\n                float param_6 = _12695;\n                float param_7 = fa_footprint;\n                vec2 _12707 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_12707.x, 0.0, _12707.y) * _12680);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _12680));\n            s.metallic *= (1.0 - _12680);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _12680);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _12680);\n            s.clearcoat = max(s.clearcoat, _12680);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_12584 * 0.949999988079071044921875));\n    s.metallic *= _12593;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _12584);\n    s.clearcoat *= _12593;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _13409 = float(3 << rootLevel);\n    float span = _13409;\n    vec3 _13415 = floor(rel / vec3(_13409));\n    bool _13418 = any(lessThan(_13415, vec3(0.0)));\n    bool _13426;\n    if (!_13418)\n    {\n        _13426 = any(greaterThanEqual(_13415, dims));\n    }\n    else\n    {\n        _13426 = _13418;\n    }\n    if (_13426)\n    {\n        return 0;\n    }\n    int _13446 = int((_13415.x + (dims.x * (_13415.y + (dims.y * _13415.z)))) + 0.5);\n    int param = base + (_13446 / 4);\n    int code = int(fa_light_texel(param)[_13446 & 3]);\n    vec3 org = _13415 * span;\n    int _13464 = rootLevel + 2;\n    for (int k = 0; (k < _13464) && (code > 0); k++)\n    {\n        float _13477 = span;\n        float _13478 = _13477 * 0.5;\n        span = _13478;\n        vec3 _13480 = org;\n        vec3 _13485 = step(_13480 + vec3(_13478), rel);\n        org = _13480 + (_13485 * _13478);\n        int _13503 = int(((_13485.x + (2.0 * _13485.y)) + (4.0 * _13485.z)) + 0.5);\n        int param_1 = (base + code) + (_13503 / 4);\n        code = int(fa_light_texel(param_1)[_13503 & 3]);\n    }\n    int _13520;\n    if (code < 0)\n    {\n        _13520 = -code;\n    }\n    else\n    {\n        _13520 = 0;\n    }\n    return _13520;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _6596 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6599 = _6596.x;\n    float _6601 = _6596.z;\n    vec2 e = vec2(_6599, _6601);\n    if (_6596.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_6601)) * ((_6599 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6599)) * ((_6601 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _13535 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _13543 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _13551 = fa_light_texel(param_2);\n    float _13555 = max(_13535.w, 9.9999997473787516355514526367188e-05);\n    vec3 _13563 = (fa_world_pos - _13535.xyz) / vec3(_13555);\n    int _13570 = region + int(_13551.x + 0.5);\n    int param_3 = _13570;\n    vec3 param_4 = _13563;\n    vec3 param_5 = _13543.xyz;\n    int param_6 = int(_13543.w + 0.5);\n    int _13584 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_13584 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _13598 = _13563 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _13602 = _13570 + _13584;\n    int param_7 = _13602;\n    vec4 _13604 = fa_light_texel(param_7);\n    bool _13608 = _13604.x < 0.0;\n    int _13611;\n    if (_13608)\n    {\n        _13611 = min(int(_13604.y + 0.5), 8);\n    }\n    else\n    {\n        _13611 = 1;\n    }\n    float _13625 = 0.3257350027561187744140625 * n.y;\n    float _13629 = 0.3257350027561187744140625 * n.z;\n    float _13633 = 0.3257350027561187744140625 * n.x;\n    float _13640 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _13647 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _13656 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _13663 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _13676 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _13686 = 8 + int(_13551.w);\n    int _13698;\n    float _13854;\n    float _13867;\n    float _13881;\n    for (int i = 0; i < _13611; i++)\n    {\n        if (_13608)\n        {\n            int param_8 = (_13602 + 1) + (i / 4);\n            _13698 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _13698 = _13584;\n        }\n        vec4 brick = _13604;\n        if (_13608)\n        {\n            int param_9 = _13570 + _13698;\n            brick = fa_light_texel(param_9);\n        }\n        int _13731 = int(brick.x + 0.5);\n        int _13734 = _13731 & 15;\n        float _13738 = float(1 << _13734);\n        bool _13741 = !_13608;\n        bool _13747;\n        if (_13741)\n        {\n            _13747 = (_13731 & 16) != 0;\n        }\n        else\n        {\n            _13747 = _13741;\n        }\n        bool _13751 = (_13731 & 32) != 0;\n        vec3 spot = _13563;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_13608)\n        {\n            vec3 _13760 = spot;\n            vec3 _13769 = clamp(_13760, brick.yzw, brick.yzw + vec3(3.0 * _13738));\n            float _13776 = 1.0 - (length(_13760 - _13769) / _13738);\n            within = _13776;\n            spot = _13769;\n            if (!(_13776 > 0.0))\n            {\n                continue;\n            }\n            float _13786 = 1.0 - within;\n            pull = within / max(_13786 * _13786, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _13555 * _13738;\n            info.x = float(_13734);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _13813 = (spot - brick.yzw) / vec3(_13738);\n        vec3 _13816 = floor(_13813);\n        vec3 _13817 = clamp(_13816, vec3(0.0), vec3(2.0));\n        vec3 _13822 = clamp(_13813 - _13817, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _13686; k++)\n        {\n            float _13840 = float(k & 1);\n            float _13844 = float((k >> 1) & 1);\n            float _13848 = float((k >> 2) & 1);\n            if (_13840 > 0.5)\n            {\n                _13854 = _13822.x;\n            }\n            else\n            {\n                _13854 = 1.0 - _13822.x;\n            }\n            if (_13844 > 0.5)\n            {\n                _13867 = _13822.y;\n            }\n            else\n            {\n                _13867 = 1.0 - _13822.y;\n            }\n            if (_13848 > 0.5)\n            {\n                _13881 = _13822.z;\n            }\n            else\n            {\n                _13881 = 1.0 - _13822.z;\n            }\n            float w = (_13854 * _13867) * _13881;\n            vec3 _13895 = _13817 + vec3(_13840, _13844, _13848);\n            int _13908 = int(((_13895.x + (4.0 * _13895.y)) + (16.0 * _13895.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13570 + _13698) + 1) + (_13908 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _13928 = int(blocks[_13908 & 3]);\n            if (_13928 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_13928 < 0))\n            {\n                continue;\n            }\n            vec2 _13955 = vec2(float(_13928 % 102) * 10.0, 1024.0 + (float(_13928 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_13751)\n            {\n                vec2 param_11 = _13955 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _13978 = ((_13598 - (brick.yzw + (_13895 * _13738))) * _13555) - moved;\n            float _13981 = length(_13978);\n            if (_13981 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _13990 = _13978 / vec3(_13981);\n                float _13997 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_13990, n)) * 0.5);\n                w *= (_13997 * _13997);\n                if (!_13747)\n                {\n                    vec3 param_12 = _13990;\n                    vec2 param_13 = (_13955 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _14018 = fa_gi_fetch(param_13);\n                    float _14025 = min(_13981 / _13551.y, 1.0);\n                    float _14028 = _14018.x;\n                    if (_14025 > _14028)\n                    {\n                        float _14041 = max(_14018.y - (_14028 * _14028), 0.0);\n                        float _14046 = _14025 - _14028;\n                        float _14055 = _14041 / max(_14041 + (_14046 * _14046), 9.9999999600419720025001879548654e-13);\n                        w *= ((_14055 * _14055) * _14055);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _13955 + vec2(0.5, 10.5);\n            vec4 _14075 = fa_gi_fetch(param_14);\n            vec2 param_15 = _13955 + vec2(1.5, 10.5);\n            vec4 _14080 = fa_gi_fetch(param_15);\n            vec2 param_16 = _13955 + vec2(2.5, 10.5);\n            vec4 _14085 = fa_gi_fetch(param_16);\n            vec2 param_17 = _13955 + vec2(3.5, 10.5);\n            vec4 _14090 = fa_gi_fetch(param_17);\n            vec2 param_18 = _13955 + vec2(4.5, 10.5);\n            vec4 _14095 = fa_gi_fetch(param_18);\n            vec2 param_19 = _13955 + vec2(5.5, 10.5);\n            vec4 _14100 = fa_gi_fetch(param_19);\n            vec2 param_20 = _13955 + vec2(6.5, 10.5);\n            here += ((((((((((_14075.xyz * 0.2820948064327239990234375) + (vec3(_14075.w, _14080.xy) * _13625)) + (vec3(_14080.zw, _14085.x) * _13629)) + (_14085.yzw * _13633)) + (_14090.xyz * _13640)) + (vec3(_14090.w, _14095.xy) * _13647)) + (vec3(_14095.zw, _14100.x) * _13656)) + (_14100.yzw * _13663)) + (fa_gi_fetch(param_20).xyz * _13676)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _14191 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_14191 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_14191 / total));\n        weights += _14191;\n        if (_13741 || (_14191 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13816, vec3(1.0)), 2.0);\n        }\n        if (_13608 && (_14191 > strongest))\n        {\n            strongest = _14191;\n            spacing = _13555 * _13738;\n            info.x = float(_13734);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _13551.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _14265 = !moving;\n    bool _14272;\n    if (_14265)\n    {\n        _14272 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _14272 = _14265;\n    }\n    if (_14272)\n    {\n        return;\n    }\n    vec4 _14277 = slot;\n    float _14279 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _14277;\n    spacing = _14279;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _14288 = left * layer.w;\n    bool _14291 = !(left > 0.001000000047497451305389404296875);\n    bool _14298;\n    if (!_14291)\n    {\n        _14298 = !(_14288 > 0.0);\n    }\n    else\n    {\n        _14298 = _14291;\n    }\n    if (_14298)\n    {\n        return;\n    }\n    acc += (layer.xyz * _14288);\n    left -= _14288;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _14316 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _14321 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _14321) && (i < 8); i++)\n    {\n        int param = _14316;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _14363 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _14363;\n        if (!(_14363.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_14321 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _7416 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _7424 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _7427 = int(_7416);\n    int _7430 = int(_7424);\n    float _7440 = _7424 - float(_7430);\n    int _7494 = (_7427 * 9) + _7430;\n    int _7514 = ((_7427 + 1) * 9) + _7430;\n    return mix(mix(_7490[_7494], _7490[_7494 + 1], _7440), mix(_7490[_7514], _7490[_7514 + 1], _7440), _7416 - float(_7427));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _17067 = false;\n    float _17068 = 1.0;\n    float _17069 = 1.0;\n    float _17070 = 1.0;\n    float _17071 = 0.0;\n    float _17072 = 0.0;\n    float _17073 = 0.0;\n    float _17074 = 0.0;\n    float _17076 = 1.0;\n    bool _17077 = false;\n    vec3 _17078 = vec3(0.0);\n    float _17079 = 1.0;\n    float _17080 = 1.0;\n    float _17081 = 1.0;\n    float _17082 = 0.0;\n    float _17083 = 0.0;\n    vec3 _17084 = vec3(1.0, 0.0, 0.0);\n    vec3 _17085 = vec3(0.0, 0.0, 1.0);\n    float _17086 = 1.0;\n    float _17087 = 1.0;\n    bool _17088 = false;\n    float _17089 = 0.0;\n    vec3 _17090 = vec3(1.0, 0.0, 0.0);\n    float _17091 = 0.0;\n    float _17092 = 0.0;\n    vec3 _17093 = vec3(1.0);\n    float _17094 = 0.0;\n    float _7573 = clamp(s.specular, 0.0, 1.0);\n    float _7577 = clamp(s.ior, 1.0, 3.0);\n    bool _7582 = (_7573 != 1.0) || (_7577 != 1.5);\n    bool _7590;\n    if (!_7582)\n    {\n        _7590 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _7590 = _7582;\n    }\n    if (_7590)\n    {\n        float _7598 = (_7577 - 1.0) / (_7577 + 1.0);\n        f0 = mix(min(vec3(_7598 * _7598) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _7573, s.albedo, vec3(metallic));\n        _17068 = mix(_7573, 1.0, metallic);\n        _17067 = true;\n    }\n    float _7625 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_7625 > 0.0)\n    {\n        float _7633 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _17071 = _7625;\n        _17072 = _7633;\n        float _7640 = _7633 * _7633;\n        _17073 = _7640;\n        _17074 = _7640 * _7640;\n        float _7652 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _17076 = _7652;\n        _17069 = 1.0 - (_7625 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _7652, 0.0, 1.0), 5.0))));\n        _17067 = true;\n    }\n    vec3 _7671 = max(s.sheen_color, vec3(0.0));\n    float _7680 = max(_7671.x, max(_7671.y, _7671.z));\n    if (_7680 > 0.0)\n    {\n        float _7688 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _17077 = true;\n        _17078 = _7671;\n        _17079 = _7688;\n        _17080 = _7688 * _7688;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7688;\n        float _7705 = fa_sheen_albedo(param, param_1);\n        _17082 = _7705;\n        _17081 = 1.0 - min(_7680 * _7705, 1.0);\n        _17067 = true;\n    }\n    _17070 = _17069 * _17081;\n    float _7724 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_7724 != 0.0)\n    {\n        vec3 _7739 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _7739;\n        if (dot(_7739, _7739) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7751 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_7751.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7751.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7751.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7755 = t;\n        vec3 _7756 = normalize(_7755);\n        t = _7756;\n        vec3 _7781 = normalize((_7756 * cos(s.anisotropy_rotation)) + ((cross(n, _7756) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _17084 = _7781;\n        _17085 = cross(n, _7781);\n        float _7791 = roughness * roughness;\n        float _7797 = mix(_7791, 1.0, _7724 * _7724);\n        bool _7799 = _7724 > 0.0;\n        _17086 = _7799 ? _7797 : _7791;\n        _17087 = _7799 ? _7791 : _7797;\n        _17083 = _7724;\n        _17067 = true;\n    }\n    float _7816 = clamp(s.hair, 0.0, 1.0);\n    if (_7816 > 0.0)\n    {\n        vec3 _7831 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _7831;\n        if (dot(_7831, _7831) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7842 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_7842.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7842.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7842.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7846 = t_1;\n        vec3 _7847 = normalize(_7846);\n        t_1 = _7847;\n        vec3 _7856 = cross(n, _7847) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _17090 = normalize((t_1 * s.hair_flow.x) + (_7856 * s.hair_flow.y));\n        }\n        else\n        {\n            _17090 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7856 * sin(s.anisotropy_rotation)));\n        }\n        _17088 = true;\n        _17089 = _7816;\n        _17091 = clamp(s.hair_shift, -1.0, 1.0);\n        _17092 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _17093 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _17094 = clamp(s.hair_wrap, 0.0, 1.0) * _7816;\n        _17067 = true;\n    }\n    return FaLayers(_17067, _17068, _17069, _17070, _17071, _17072, _17073, _17074, i.world_normal, _17076, _17077, _17078, _17079, _17080, _17081, _17082, _17083, _17084, _17085, _17086, _17087, _17088, _17089, _17090, _17091, _17092, _17093, _17094);\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _6576 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _6576;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _7228 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _7233 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_7228 > 0.0005000000237487256526947021484375)\n    {\n        if (_7233)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _7228;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _7228;\n        }\n    }\n    bool _7283 = fa_mesh_fs_params[42].w > 0.0;\n    if (_7283)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _7314 = fa_mesh_fs_params[47].w > 0.0;\n    if (_7314)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_7233 || _7283) || _7314)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _12795 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _12800 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _12805 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _12810 = fa_light_texel(param_3);\n    bool _12813 = _12810.z < 0.5;\n    bool _12821;\n    if (!_12813)\n    {\n        _12821 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _12821 = _12813;\n    }\n    if (_12821)\n    {\n        return vec3(0.0);\n    }\n    float _12828 = max(_12795.w, 9.9999997473787516355514526367188e-05);\n    vec3 _12831 = _12800.xyz;\n    vec3 _12835 = _12795.xyz;\n    vec3 _12839 = (fa_world_pos - _12835) / vec3(_12828);\n    vec3 _12848 = min(_12839 + vec3(0.5), (_12831 - vec3(0.5)) - _12839);\n    float _12857 = min(_12848.x, min(_12848.y, _12848.z));\n    if (!(_12857 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _12872 = _12831 - vec3(1.0);\n    vec3 _12873 = clamp(_12839, vec3(0.0), _12872);\n    vec3 _12881 = min(floor(_12873), max(_12831 - vec3(2.0), vec3(0.0)));\n    vec3 _12885 = _12873 - _12881;\n    vec3 _12896 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _12828));\n    int _12901 = int(_12805.y + 0.5);\n    float _12906 = 0.3257350027561187744140625 * n.y;\n    float _12910 = 0.3257350027561187744140625 * n.z;\n    float _12914 = 0.3257350027561187744140625 * n.x;\n    float _12921 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12928 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12937 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12944 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12957 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _12964 = 8 + int(_12810.w);\n    float _12991;\n    float _13004;\n    float _13018;\n    for (int k = 0; k < _12964; k++)\n    {\n        float _12977 = float(k & 1);\n        float _12981 = float((k >> 1) & 1);\n        float _12985 = float((k >> 2) & 1);\n        if (_12977 > 0.5)\n        {\n            _12991 = _12885.x;\n        }\n        else\n        {\n            _12991 = 1.0 - _12885.x;\n        }\n        if (_12981 > 0.5)\n        {\n            _13004 = _12885.y;\n        }\n        else\n        {\n            _13004 = 1.0 - _12885.y;\n        }\n        if (_12985 > 0.5)\n        {\n            _13018 = _12885.z;\n        }\n        else\n        {\n            _13018 = 1.0 - _12885.z;\n        }\n        float _13028 = (_12991 * _13004) * _13018;\n        if (!(_13028 > 0.0))\n        {\n            continue;\n        }\n        vec3 _13041 = min(_12881 + vec3(_12977, _12981, _12985), _12872);\n        int _13061 = int(((_12805.x + _13041.x) + (_12800.x * (_13041.y + (_12800.y * _13041.z)))) + 0.5);\n        vec2 _13075 = vec2(float(_13061 % _12901) * 10.0, 1024.0 + (float(_13061 / _12901) * 11.0));\n        vec2 param_4 = _13075 + vec2(9.5, 10.5);\n        vec4 _13083 = fa_gi_fetch(param_4);\n        bool _13086 = _13083.y < 0.5;\n        bool _13095;\n        if (!_13086)\n        {\n            _13095 = _13083.x > _12810.y;\n        }\n        else\n        {\n            _13095 = _13086;\n        }\n        if (_13095)\n        {\n            continue;\n        }\n        vec3 _13107 = _12896 - (_12835 + (_13041 * _12828));\n        float _13110 = length(_13107);\n        vec3 _13116 = _13107 / vec3(max(_13110, 9.9999997473787516355514526367188e-05));\n        float _13126 = max(9.9999997473787516355514526367188e-05, (dot(-_13116, n) + 1.0) * 0.5);\n        float w = _13028 * (_13126 * _13126);\n        vec3 param_5 = _13116;\n        vec2 param_6 = (_13075 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _13145 = fa_gi_fetch(param_6);\n        float _13152 = _13110 / max(_12805.z, 9.9999997473787516355514526367188e-05);\n        float _13155 = _13145.x;\n        if (_13152 > _13155)\n        {\n            float _13168 = max(_13145.y - (_13155 * _13155), 0.0);\n            float _13173 = _13152 - _13155;\n            float _13182 = _13168 / max(_13168 + (_13173 * _13173), 9.9999999600419720025001879548654e-13);\n            w *= ((_13182 * _13182) * _13182);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _13075 + vec2(0.5, 10.5);\n        vec2 param_8 = _13075 + vec2(1.5, 10.5);\n        vec2 param_9 = _13075 + vec2(2.5, 10.5);\n        vec2 param_10 = _13075 + vec2(3.5, 10.5);\n        vec2 param_11 = _13075 + vec2(4.5, 10.5);\n        vec2 param_12 = _13075 + vec2(5.5, 10.5);\n        vec2 param_13 = _13075 + vec2(6.5, 10.5);\n        vec2 param_14 = _13075 + vec2(7.5, 10.5);\n        vec2 param_15 = _13075 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _12906)) + (fa_gi_fetch(param_9).xyz * _12910)) + (fa_gi_fetch(param_10).xyz * _12914)) + (fa_gi_fetch(param_11).xyz * _12921)) + (fa_gi_fetch(param_12).xyz * _12928)) + (fa_gi_fetch(param_13).xyz * _12937)) + (fa_gi_fetch(param_14).xyz * _12944)) + (fa_gi_fetch(param_15).xyz * _12957)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_12857 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _13306;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _13306 = _12810.x;\n    }\n    else\n    {\n        _13306 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_12805.w * _13306);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _13326 = fa_mesh_fs_params[71].x > 0.0;\n    bool _13334;\n    if (_13326)\n    {\n        _13334 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _13334 = _13326;\n    }\n    vec4 _13335;\n    if (_13334)\n    {\n        _13335 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _13335 = fa_mesh_fs_params[0];\n    }\n    vec3 _13347 = normalize(_13335.xyz - fa_world_pos);\n    int _13352 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _13357 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _13357) && (k < 8); k++)\n    {\n        int param = _13352 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _13347;\n        vec3 _13382 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _13387 = param_3 * left;\n        acc += (_13382 * _13387);\n        left -= _13387;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _14700 = 1.0 - fa_pv_cover;\n    float left = _14700;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_14700 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _14715 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _14715;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _14756 = vec4(fa_world_pos, 1.0);\n        vec2 _14775 = vec2(dot(fa_mesh_fs_params[26], _14756), dot(fa_mesh_fs_params[27], _14756)) / vec2(max(dot(fa_mesh_fs_params[28], _14756), 9.9999997473787516355514526367188e-05));\n        float _14784;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _14784 = (_14775.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _14784 = 0.5 - (_14775.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_14775.x * 0.5) + 0.5, _14784) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _9402;\n    if (fa_lm.z > 0.5)\n    {\n        _9402 = 0.0;\n    }\n    else\n    {\n        _9402 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _9418 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_9402 >= 1.0) && (!_9418))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _9433 = fa_light_texel(param_1);\n    bool _9448;\n    if (_9418)\n    {\n        _9448 = (int(_9433.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _9448 = _9418;\n    }\n    if (_9448)\n    {\n        return 0.0;\n    }\n    bool _9453 = _9402 < 1.0;\n    bool _9459;\n    if (_9453)\n    {\n        _9459 = _9433.w > 0.5;\n    }\n    else\n    {\n        _9459 = _9453;\n    }\n    return _9459 ? _9402 : 1.0;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _9721 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _9727;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _9727 = normalize(_9721);\n    }\n    else\n    {\n        _9727 = normalize(_9721 - world_pos);\n    }\n    vec3 _9742;\n    if (dot(gn, _9727) < 0.0)\n    {\n        _9742 = -gn;\n    }\n    else\n    {\n        _9742 = gn;\n    }\n    return _9742;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_cloud_shadow(vec4 e, vec2 centre, vec3 p, vec3 l)\n{\n    vec2 _1396 = ((p.xz - ((l.xz / vec2(max(l.y, 0.07999999821186065673828125))) * p.y)) * vec2(e.w, -e.w)) + vec2(0.5);\n    vec2 _1409 = abs(_1396 - ((centre * vec2(e.w, -e.w)) + vec2(0.5)));\n    float _1415 = floor(e.z * 0.000244140625);\n    vec2 param = vec2(e.z - (_1415 * 4096.0), _1415);\n    vec2 param_1 = fract(_1396);\n    return mix(mix(fa_cookie_sample(param, param_1), vec3(e.x), vec3(clamp((max(_1409.x, _1409.y) - 0.4199999868869781494140625) * 12.5, 0.0, 1.0))), vec3(1.0), vec3(clamp((p.y - e.y) * 0.0024999999441206455230712890625, 0.0, 1.0)));\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1550 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1563 = (c - (ru * hx)) - p;\n        vec3 _1569 = ru * (2.0 * hx);\n        float _1575 = max(dot(_1569, _1569), 9.9999999392252902907785028219223e-09);\n        float _1579 = dot(_1563, _1569);\n        float t = clamp((-_1579) / _1575, 0.0, 1.0);\n        if (_1550)\n        {\n            float _1594 = dot(r, _1569);\n            float _1600 = _1575 - (_1594 * _1594);\n            if (abs(_1600) > (9.9999997473787516355514526367188e-06 * _1575))\n            {\n                t = clamp(((dot(r, _1563) * _1594) - _1579) / _1600, 0.0, 1.0);\n            }\n        }\n        return (p + _1563) + (_1569 * t);\n    }\n    vec3 q = p;\n    float _1632 = dot(r, axis);\n    bool _1639;\n    if (_1550)\n    {\n        _1639 = abs(_1632) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1639 = _1550;\n    }\n    if (_1639)\n    {\n        float _1649 = dot(c - p, axis) / _1632;\n        if (_1649 > 0.0)\n        {\n            q = p + (r * _1649);\n        }\n    }\n    vec3 _1662 = q - c;\n    vec2 xy = vec2(dot(_1662, ru), dot(_1662, uu));\n    if (shape > 0.5)\n    {\n        float _1677 = length(xy);\n        if (_1677 > hx)\n        {\n            xy *= (hx / _1677);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _1156 = abs(d);\n    float _1158 = _1156.x;\n    float _1160 = _1156.y;\n    bool _1161 = _1158 >= _1160;\n    bool _1169;\n    if (_1161)\n    {\n        _1169 = _1158 >= _1156.z;\n    }\n    else\n    {\n        _1169 = _1161;\n    }\n    int _1170;\n    if (_1169)\n    {\n        _1170 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _1183;\n        if (_1160 >= _1156.z)\n        {\n            _1183 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _1183 = (d.z > 0.0) ? 4 : 5;\n        }\n        _1170 = _1183;\n    }\n    return _1170;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1470 = dot(d, right);\n    float _1474 = dot(d, up);\n    float _1485;\n    if (((_1470 * _1470) + (_1474 * _1474)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1485 = atan(_1474, _1470) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1485 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1485 - floor(_1485)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1715 = fa_light_base(param);\n    bool _1719 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1715;\n    vec4 _1723 = fa_light_texel(param_1);\n    int param_2 = _1715 + 1;\n    vec4 _1728 = fa_light_texel(param_2);\n    float _1731 = _1728.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1741 = _1719 && (_1731 > 2.5);\n    fa_light_is_area = _1741;\n    bool _1743 = _1731 < 0.5;\n    vec3 l;\n    if (_1743)\n    {\n        l = normalize(_1723.xyz);\n        if (_1719)\n        {\n            int param_3 = _1715 + 6;\n            vec4 _1757 = fa_light_texel(param_3);\n            float _1759 = _1757.z;\n            if (_1759 > 0.5)\n            {\n                int param_4 = _1715 + 4;\n                vec4 _1767 = fa_light_texel(param_4);\n                int param_5 = _1715 + 5;\n                vec4 _1772 = fa_light_texel(param_5);\n                bool _1793 = _1759 < 1.5;\n                bool _1800;\n                if (!_1793)\n                {\n                    _1800 = _1759 > 2.5;\n                }\n                else\n                {\n                    _1800 = _1793;\n                }\n                if (_1800)\n                {\n                    vec2 param_6 = _1757.xy;\n                    vec2 param_7 = fract(vec2(dot(world_pos, _1767.xyz) * _1767.w, (-dot(world_pos, _1772.xyz)) * _1772.w) + vec2(0.5));\n                    fa_light_tint = fa_cookie_sample(param_6, param_7);\n                }\n                if (_1759 > 1.5)\n                {\n                    int param_8 = _1715 + 7;\n                    int param_9 = _1715 + 2;\n                    vec4 param_10 = fa_light_texel(param_8);\n                    vec2 param_11 = vec2(_1757.w, fa_light_texel(param_9).w);\n                    vec3 param_12 = world_pos;\n                    vec3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13);\n                }\n            }\n        }\n    }\n    else\n    {\n        vec3 _1840 = _1723.xyz;\n        vec3 _1842 = _1840 - world_pos;\n        vec3 to_light = _1842;\n        float _1845 = length(_1842);\n        float reach = _1845;\n        bool front = true;\n        if (_1741)\n        {\n            int param_14 = _1715 + 7;\n            reach = max(_1845 - fa_light_texel(param_14).w, 0.0);\n            int param_15 = _1715 + 4;\n            vec4 _1868 = fa_light_texel(param_15);\n            int param_16 = _1715 + 5;\n            vec4 _1873 = fa_light_texel(param_16);\n            int param_17 = _1715 + 6;\n            vec4 _1878 = fa_light_texel(param_17);\n            float _1879 = _1878.w;\n            int param_18 = _1715 + 2;\n            vec3 _1886 = normalize(fa_light_texel(param_18).xyz);\n            bool _1888 = _1879 > 1.5;\n            bool _1896;\n            if (!_1888)\n            {\n                _1896 = dot(_1886, to_light) < 0.0;\n            }\n            else\n            {\n                _1896 = _1888;\n            }\n            front = _1896;\n            vec3 r = vec3(0.0);\n            bool _1902 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1913;\n            if (_1902)\n            {\n                _1913 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1913 = _1902;\n            }\n            vec4 _1914;\n            if (_1913)\n            {\n                _1914 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1914 = fa_mesh_fs_params[0];\n            }\n            vec3 _1927 = _1914.xyz - world_pos;\n            bool _1931 = dot(n, n) > 0.5;\n            bool _1939;\n            if (_1931)\n            {\n                _1939 = dot(_1927, _1927) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1939 = _1931;\n            }\n            if (_1939)\n            {\n                r = reflect(-normalize(_1927), normalize(n));\n            }\n            vec3 param_19 = _1840;\n            vec3 param_20 = _1886;\n            vec3 param_21 = _1868.xyz;\n            vec3 param_22 = _1873.xyz;\n            float param_23 = _1868.w;\n            float param_24 = _1873.w;\n            float param_25 = _1879;\n            vec3 param_26 = world_pos;\n            vec3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1975 = length(to_light);\n        dist = _1975;\n        l = to_light / vec3(max(_1975, 9.9999997473787516355514526367188e-05));\n        float _1989 = reach / max(_1723.w, 0.001000000047497451305389404296875);\n        float _1995 = clamp(1.0 - (_1989 * _1989), 0.0, 1.0);\n        float _1997;\n        if (front)\n        {\n            _1997 = _1995 * _1995;\n        }\n        else\n        {\n            _1997 = 0.0;\n        }\n        atten = _1997;\n        bool _2008 = _1731 < 2.5;\n        if ((_1731 > 1.5) && _2008)\n        {\n            int param_28 = _1715 + 2;\n            vec4 _2016 = fa_light_texel(param_28);\n            float _2026 = _2016.w;\n            int param_29 = _1715 + 3;\n            vec4 _2031 = fa_light_texel(param_29);\n            float _2032 = _2031.x;\n            float cos_inner = _2032;\n            if (_2032 > 1.5)\n            {\n                cos_inner = mix(_2026, 1.0, 0.25);\n            }\n            atten *= smoothstep(_2026, cos_inner, dot(-l, normalize(_2016.xyz)));\n        }\n        if (_1719 && (_1731 < 1.5))\n        {\n            int param_30 = _1715 + 6;\n            vec4 _2056 = fa_light_texel(param_30);\n            if (_2056.z > 0.5)\n            {\n                vec3 _2064 = -to_light;\n                int param_31 = _1715 + 4;\n                int param_32 = _1715 + 5;\n                vec3 _2078 = fa_light_texel(param_31).xyz;\n                vec3 _2082 = fa_light_texel(param_32).xyz;\n                vec3 _2091 = vec3(dot(_2064, _2078), dot(_2064, _2082), dot(_2064, cross(_2078, _2082)));\n                vec3 param_33 = _2091;\n                int _2095 = fa_cube_face(param_33);\n                int param_34 = _2095;\n                vec3 param_35;\n                vec3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                vec2 _2122 = vec2(dot(_2091, cross(param_35, param_36)), dot(_2091, param_36)) / vec2(max(dot(_2091, param_35), 9.9999997473787516355514526367188e-05));\n                int _2126 = _2095 / 3;\n                vec2 param_37 = _2056.xy + (vec2(float(_2095 - (_2126 * 3)), float(_2126)) * 256.0);\n                vec2 param_38 = vec2(0.5 + (0.5 * _2122.x), 0.5 - (0.5 * _2122.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38);\n            }\n            int param_39 = _1715 + 7;\n            vec4 _2156 = fa_light_texel(param_39);\n            if (_2156.z > 0.5)\n            {\n                int param_40 = _1715 + 2;\n                int param_41 = _1715 + 4;\n                int param_42 = _1715 + 5;\n                vec2 param_43 = _2156.xy;\n                vec3 param_44 = -l;\n                vec3 param_45 = normalize(fa_light_texel(param_40).xyz);\n                vec3 param_46 = fa_light_texel(param_41).xyz;\n                vec3 param_47 = fa_light_texel(param_42).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47);\n            }\n        }\n        else\n        {\n            if (_1719 && _2008)\n            {\n                int param_48 = _1715 + 6;\n                vec4 _2203 = fa_light_texel(param_48);\n                int param_49 = _1715 + 7;\n                vec4 _2208 = fa_light_texel(param_49);\n                bool _2211 = _2203.z > 0.5;\n                bool _2218;\n                if (!_2211)\n                {\n                    _2218 = _2208.z > 0.5;\n                }\n                else\n                {\n                    _2218 = _2211;\n                }\n                if (_2218)\n                {\n                    int param_50 = _1715 + 2;\n                    vec4 _2225 = fa_light_texel(param_50);\n                    vec3 _2229 = normalize(_2225.xyz);\n                    int param_51 = _1715 + 4;\n                    vec4 _2234 = fa_light_texel(param_51);\n                    int param_52 = _1715 + 5;\n                    vec4 _2239 = fa_light_texel(param_52);\n                    if (_2211)\n                    {\n                        vec3 _2247 = -to_light;\n                        float _2254 = _2225.w;\n                        float _2270 = 0.5 / max(dot(_2247, _2229) * (sqrt(max(1.0 - (_2254 * _2254), 0.0)) / max(_2254, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_53 = _2203.xy;\n                        vec2 param_54 = vec2(0.5 + (dot(_2247, _2234.xyz) * _2270), 0.5 - (dot(_2247, _2239.xyz) * _2270));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54);\n                    }\n                    if (_2208.z > 0.5)\n                    {\n                        vec2 param_55 = _2208.xy;\n                        vec3 param_56 = -l;\n                        vec3 param_57 = _2229;\n                        vec3 param_58 = _2234.xyz;\n                        vec3 param_59 = _2239.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _17055 = _1728.xyz * atten;\n    if (_1719)\n    {\n        _17055 *= fa_light_tint;\n    }\n    int _2339;\n    if (_1743)\n    {\n        _2339 = 0;\n    }\n    else\n    {\n        _2339 = ((_1731 > 1.5) && (_1731 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _17055, atten, 1.0, dist, _2339);\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _3082;\n    if (i == 0)\n    {\n        _3082 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _3100;\n        if (i == 1)\n        {\n            _3100 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _3108;\n            if (i == 2)\n            {\n                _3108 = fa_shadows[24].z;\n            }\n            else\n            {\n                _3108 = fa_shadows[24].w;\n            }\n            _3100 = _3108;\n        }\n        _3082 = _3100;\n    }\n    return _3082;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3550 = fa_vsm_texel(param);\n    int _3553 = entry & 3;\n    float _3556;\n    if (_3553 == 0)\n    {\n        _3556 = _3550.x;\n    }\n    else\n    {\n        float _3564;\n        if (_3553 == 1)\n        {\n            _3564 = _3550.y;\n        }\n        else\n        {\n            float _3572;\n            if (_3553 == 2)\n            {\n                _3572 = _3550.z;\n            }\n            else\n            {\n                _3572 = _3550.w;\n            }\n            _3564 = _3572;\n        }\n        _3556 = _3564;\n    }\n    return _3556;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3599 = 0.125 * exp2(float(level));\n    float _3605 = exp2(float(got - level));\n    float _3628 = _3599 * _3605;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3599)) + vec2(0.5))) / vec2(_3605)) * _3628), _3628, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3647 = 0.125 * exp2(float(level));\n    vec2 _3656 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3647));\n    float _3658 = _3656.x;\n    bool _3659 = _3658 < 0.0;\n    bool _3666;\n    if (!_3659)\n    {\n        _3666 = _3656.y < 0.0;\n    }\n    else\n    {\n        _3666 = _3659;\n    }\n    bool _3673;\n    if (!_3666)\n    {\n        _3673 = _3658 >= 64.0;\n    }\n    else\n    {\n        _3673 = _3666;\n    }\n    bool _3680;\n    if (!_3673)\n    {\n        _3680 = _3656.y >= 64.0;\n    }\n    else\n    {\n        _3680 = _3673;\n    }\n    if (_3680)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3696 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3656)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3696.y * 64) + _3696.x;\n    float _3708 = fa_vsm_entry(param, param_1);\n    if (_3708 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3720 = (int(_3708 + 0.5) >> 14) & 15;\n    if (_3720 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3720;\n        vec2 param_4 = _3656;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3708);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3656 * _3647), _3647, _3708);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3757 = int(found.w + 0.5);\n    int _3765 = (_3757 & 16383) - 1;\n    int _3771 = int(fa_shadows[44].w + 0.5);\n    float _3775 = found.z * 0.0078125;\n    float _3780;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3780 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3780 = found.z * 0.01171875;\n    }\n    float _3793 = _3780 * b.z;\n    int _3819 = _3765 / _3771;\n    vec2 _3830 = vec2(float(_3765 - (_3819 * _3771)), float(_3819)) * 136.0;\n    uv = ((_3830 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3793)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3830 + vec2(0.5)) / fa_shadows[46].xy, (_3830 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3864 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3869;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3869 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3869 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3793)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3869 * (1.0 + (0.5 * b.w))) / _3864), _3775, _3864, ((_3775 * min(b.w, 3.0)) * 0.5) / _3864);\n    fa_vsm_fresh = float(_3757 >> 18);\n    return (_3757 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _3397 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _3402 = clamp(dot(n, l), 0.0, 1.0);\n    float _3408 = sqrt(1.0 - (_3402 * _3402));\n    float _3416 = min(_3408 / max(_3402, 0.20000000298023223876953125), 4.0);\n    float _3421;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3421 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3421 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _3446 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_3421 * _3408)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _3446.xy;\n    z = vec4(0.0);\n    float _3454 = _3446.x;\n    bool _3457 = _3454 < rect.x;\n    bool _3466;\n    if (!_3457)\n    {\n        _3466 = _3454 > rect.z;\n    }\n    else\n    {\n        _3466 = _3457;\n    }\n    bool _3475;\n    if (!_3466)\n    {\n        _3475 = _3446.y < rect.y;\n    }\n    else\n    {\n        _3475 = _3466;\n    }\n    bool _3484;\n    if (!_3475)\n    {\n        _3484 = _3446.y > rect.w;\n    }\n    else\n    {\n        _3484 = _3475;\n    }\n    bool _3491;\n    if (!_3484)\n    {\n        _3491 = _3446.z > 1.0;\n    }\n    else\n    {\n        _3491 = _3484;\n    }\n    if (_3491)\n    {\n        return false;\n    }\n    float _3500;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3500 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3500 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_3446.z - ((_3500 * (1.0 + (0.5 * _3416))) / _3397), fa_shadows[ci * 1 + 20].x, _3397, ((fa_shadows[ci * 1 + 20].x * min(_3416, 3.0)) * 0.5) / _3397);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _3141 = fa_shadow_depth(param, param_1);\n    float _3145;\n    if (conv.x < 0.5)\n    {\n        _3145 = _3141;\n    }\n    else\n    {\n        _3145 = (conv.y * conv.z) / (conv.z - (_3141 * (conv.z - conv.y)));\n    }\n    return _3145;\n}\n\nfloat fa_shadow_noise()\n{\n    float _3043;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _3043 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _3043 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_3043, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _3191 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _3197 = vec2(cos(_3191), sin(_3191));\n    vec2 dir = _3197;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _3206;\n        if (k < 0.0)\n        {\n            _3206 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _3206 = k;\n        }\n        float _3228 = clamp((_3206 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _3246 = sqrt((float(i) + 0.5) * 0.0625) * _3228;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _3246));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _3260 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_3260 < (zr - (_3246 * plane)))\n            {\n                sum += _3260;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _3288 = sum / cnt;\n        float _3298;\n        if (k < 0.0)\n        {\n            _3298 = (-k) / max(_3288, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _3298 = k;\n        }\n        fa_shadow_want = ((max(zr - _3288, 0.0) * unit) * _3298) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _3197;\n    }\n    float lit = 0.0;\n    int _3332 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3332; i_1++)\n    {\n        float _3351 = sqrt((float(i_1) + 0.5) / float(_3332)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _3351));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_3351 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3332);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4852 = int(fa_shadows[25].x + 0.5);\n    if (_4852 < 1)\n    {\n        return 1.0;\n    }\n    bool _4861 = fa_shadows[29].y > 0.5;\n    float _4871 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4874;\n    if (_4861)\n    {\n        _4874 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4852 - 1;\n        _4874 = fa_shadow_split_at(param);\n    }\n    if (_4871 > _4874)\n    {\n        return 1.0;\n    }\n    int _4896 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4861)\n    {\n        int _4913 = int(fa_shadows[45].w + 0.5);\n        float _4928 = log2(max(((fa_shadows[45].x * _4871) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4933 = clamp(int(floor(_4928)), 0, _4913);\n        own = _4933;\n        if (((fa_shadows[25].y > 0.0) && (_4928 > 0.0)) && (_4933 < _4913))\n        {\n            t = clamp((fract(_4928) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4958 = (_4896 == 2) && (own < _4913);\n        wide = _4958;\n        int _4960;\n        if (_4958)\n        {\n            _4960 = min((own + 2), _4913);\n        }\n        else\n        {\n            _4960 = own;\n        }\n        m = _4960;\n        end = _4913 + 1;\n        tries = _4913 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4976 = _4852 > 1;\n        bool _4983;\n        if (_4976)\n        {\n            _4983 = _4871 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4983 = _4976;\n        }\n        if (_4983)\n        {\n            m = 1;\n        }\n        bool _4987 = _4852 > 2;\n        bool _4994;\n        if (_4987)\n        {\n            _4994 = _4871 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4994 = _4987;\n        }\n        if (_4994)\n        {\n            m = 2;\n        }\n        bool _4998 = _4852 > 3;\n        bool _5005;\n        if (_4998)\n        {\n            _5005 = _4871 > fa_shadows[24].z;\n        }\n        else\n        {\n            _5005 = _4998;\n        }\n        if (_5005)\n        {\n            m = 3;\n        }\n        int _5009 = min(_4852, 4);\n        end = _5009;\n        tries = _5009;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4861)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _5045 = clamp(dot(n, l), 0.0, 1.0);\n        float _5051 = sqrt(1.0 - (_5045 * _5045));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _5051, min(_5051 / max(_5045, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _5144;\n    int _5215;\n    float _5243;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4861)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _5098 = fa_vsm_page_at(param_1, param_2);\n            float _5100 = _5098.w;\n            bool _5101 = _5100 >= 0.0;\n            has = _5101;\n            none = (_5100 > (-1.5)) && (!_5101);\n            if (_5101)\n            {\n                vec4 param_3 = _5098;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _5121 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _5121;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _5137 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _5137;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _5144 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _5144 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4896;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _5144;\n            float _5186 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _5186;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _5215 = end;\n            }\n            else\n            {\n                _5215 = m + 1;\n            }\n            m = _5215;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4861)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _5243 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _5243 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _5262 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _5243, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4871 - (fa_shadow_split_at(param_29) - _5262)) / _5262, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4861)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4861)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _5311 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4871 - (fa_shadows[24].x - _5311)) / _5311, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _5332;\n        if ((found + 1) < _4852)\n        {\n            _5332 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _5332 = 1.0;\n        }\n        s = mix(s, _5332, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5522 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5528;\n    if (_5522)\n    {\n        _5528 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5528 = _5522;\n    }\n    if (_5528)\n    {\n        float _5542 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5550 = vec4(fa_world_pos, 1.0);\n        float _5556 = dot(fa_mesh_fs_params[28], _5550);\n        if (_5556 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5575 = vec2(dot(fa_mesh_fs_params[26], _5550), dot(fa_mesh_fs_params[27], _5550)) / vec2(_5556);\n            float _5580 = (_5575.x * 0.5) + 0.5;\n            float _5584;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5584 = (_5575.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5584 = 0.5 - (_5575.y * 0.5);\n            }\n            bool _5600 = _5580 >= 0.0;\n            bool _5606;\n            if (_5600)\n            {\n                _5606 = _5580 < 1.0;\n            }\n            else\n            {\n                _5606 = _5600;\n            }\n            bool _5612;\n            if (_5606)\n            {\n                _5612 = _5584 >= 0.0;\n            }\n            else\n            {\n                _5612 = _5606;\n            }\n            bool _5618;\n            if (_5612)\n            {\n                _5618 = _5584 < 1.0;\n            }\n            else\n            {\n                _5618 = _5612;\n            }\n            if (_5618)\n            {\n                ivec2 _5634 = clamp(ivec2(vec2(_5580, _5584) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _5641 = texelFetch(fa_screen_tex_fa_shadow_smp, _5634, 0);\n                bool _5644 = _5641.w > 0.5;\n                bool _5660;\n                if (_5644)\n                {\n                    _5660 = abs(_5542 - _5641.x) <= (((0.00200000009499490261077880859375 * _5542) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5660 = _5644;\n                }\n                if (_5660)\n                {\n                    rt_hit = true;\n                    rt_vis = _5641.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5680 = texelFetch(fa_screen_tex_fa_shadow_smp, _5634 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5681 = _5680.x;\n                        if (_5681 < 16777214.0)\n                        {\n                            float param = _5681;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5694 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5694)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5707 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5707;\n    }\n    if (rt_hit)\n    {\n        float _5712;\n        if (_5694)\n        {\n            _5712 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5712 = rt_vis;\n        }\n        return _5712;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5730 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5737 = texelFetch(fa_screen_tex_fa_shadow_smp, _5730, 0);\n    bool _5740 = _5737.w > 0.5;\n    bool _5750;\n    if (_5740)\n    {\n        _5750 = abs(d - _5737.x) <= tol;\n    }\n    else\n    {\n        _5750 = _5740;\n    }\n    if (_5750)\n    {\n        best = min(best, mod(floor(_5737.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5730;\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3927 = int(face.y + 0.5);\n    int _3938 = 32 >> _3927;\n    int _3941 = 32 >> ((want < _3927) ? _3927 : want);\n    int n = _3941;\n    vec2 _3953 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3965 = ivec2(clamp(floor(_3953 * float(_3941)), vec2(0.0), vec2(float(_3941 - 1))));\n    ivec2 page = _3965;\n    int _3983 = (((((_3938 * _3938) - (_3941 * _3941)) * 4) / 3) + (_3965.y * _3941)) + _3965.x;\n    int param = int(face.x + 0.5) + (_3983 >> 2);\n    vec4 _3993 = fa_light_texel(param);\n    int _3996 = _3983 & 3;\n    float _4000;\n    if (_3996 == 0)\n    {\n        _4000 = _3993.x;\n    }\n    else\n    {\n        float _4008;\n        if (_3996 == 1)\n        {\n            _4008 = _3993.y;\n        }\n        else\n        {\n            float _4016;\n            if (_3996 == 2)\n            {\n                _4016 = _3993.z;\n            }\n            else\n            {\n                _4016 = _3993.w;\n            }\n            _4008 = _4016;\n        }\n        _4000 = _4008;\n    }\n    if (_4000 < 0.5)\n    {\n        return -1;\n    }\n    int _4035 = int(_4000 + 0.5);\n    int _4039 = (_4035 >> 14) & 15;\n    int _4041 = 32 >> _4039;\n    n = _4041;\n    float _4044 = float(_4041);\n    page = ivec2(clamp(floor(_3953 * _4044), vec2(0.0), vec2(float(_4041 - 1))));\n    int _4056 = (_4035 & 16383) - 1;\n    int _4061 = int(fa_shadows[44].w + 0.5);\n    float _4072 = ((2.0 * face.z) * q.z) / (_4044 * 128.0);\n    float _4077;\n    if (biases.y > 0.0)\n    {\n        _4077 = biases.y;\n    }\n    else\n    {\n        _4077 = 1.5 * _4072;\n    }\n    vec3 _4091 = q + (dq * _4077);\n    float _4099 = _4091.z;\n    int _4119 = _4056 / _4061;\n    vec2 _4129 = vec2(float(_4056 - (_4119 * _4061)), float(_4119)) * 136.0;\n    uv = ((_4129 + vec2(4.0)) + clamp(((((_4091.xy / vec2((2.0 * face.z) * max(_4099, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_4129 + vec2(0.5)) / fa_shadows[46].xy, (_4129 + vec2(135.5)) / fa_shadows[46].xy);\n    float _4159;\n    if (biases.x > 0.0)\n    {\n        _4159 = biases.x;\n    }\n    else\n    {\n        _4159 = 1.5 * _4072;\n    }\n    z = vec4(_4099 - (_4159 * (1.0 + (0.5 * biases.z))), _4072, (_4072 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_4035 >> 18);\n    return _4039;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _4193 = fa_mesh_fs_params[5].z < 0.5;\n    bool _4200;\n    if (!_4193)\n    {\n        _4200 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _4200 = _4193;\n    }\n    if (_4200)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _4213 = fa_light_texel(param);\n    float _4214 = _4213.x;\n    if (_4214 < 0.0)\n    {\n        return 1.0;\n    }\n    int _4223 = int(_4214 + 0.5);\n    int param_1 = _4223;\n    vec4 _4227 = fa_light_texel(param_1);\n    int param_2 = _4223 + 1;\n    vec4 _4232 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _4235 = _4227.y;\n    if (_4235 > 0.0)\n    {\n        float _4252 = 1.0 - smoothstep(0.75 * _4235, _4235, length(world - fa_shadows[27].xyz));\n        fade = _4252;\n        if (_4252 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _4260 = _4227.x;\n    bool _4261 = _4260 > 2.5;\n    int face = 0;\n    bool _4265 = _4260 > 3.5;\n    bool _4277;\n    if (!_4265)\n    {\n        bool _4270 = !_4261;\n        bool _4276;\n        if (_4270)\n        {\n            _4276 = _4260 > 1.5;\n        }\n        else\n        {\n            _4276 = _4270;\n        }\n        _4277 = _4276;\n    }\n    else\n    {\n        _4277 = _4265;\n    }\n    if (_4277)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4291 = clamp(dot(n, l), 0.0, 1.0);\n    float _4297 = sqrt(1.0 - (_4291 * _4291));\n    int _4302 = int(_4227.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_4261)\n    {\n        int param_4 = _4223 + 2;\n        vec4 _4321 = fa_light_texel(param_4);\n        int param_5 = (_4223 + 3) + face;\n        vec4 _4328 = fa_light_texel(param_5);\n        if (_4328.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _4339 = world - lpos;\n        vec3 axis;\n        if (_4265)\n        {\n            int param_6 = face;\n            vec3 param_7 = _4339;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4297;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _4223 + 4;\n            vec3 _4369 = fa_light_texel(param_12).xyz;\n            int param_13 = _4223 + 5;\n            vec3 _4375 = fa_light_texel(param_13).xyz;\n            int param_14 = _4223 + 6;\n            vec3 _4381 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_4339, _4369), dot(_4339, _4375), dot(_4339, _4381));\n            vec3 _4401 = vec3(dot(n, _4369), dot(n, _4375), dot(n, _4381));\n            axis = _4401;\n            dq = _4401 * _4297;\n        }\n        planes = _4321.xy;\n        bool _4411 = q.z < _4321.x;\n        bool _4420;\n        if (!_4411)\n        {\n            _4420 = q.z > planes.y;\n        }\n        else\n        {\n            _4420 = _4411;\n        }\n        bool _4433;\n        if (!_4420)\n        {\n            _4433 = abs(q.x) > (_4321.w * q.z);\n        }\n        else\n        {\n            _4433 = _4420;\n        }\n        bool _4446;\n        if (!_4433)\n        {\n            _4446 = abs(q.y) > (_4321.w * q.z);\n        }\n        else\n        {\n            _4446 = _4433;\n        }\n        if (_4446)\n        {\n            return 1.0;\n        }\n        float _4453 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_4232.xy, min(sqrt(1.0 - (_4453 * _4453)) / max(abs(dot(n, _4339)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_4328.xy, _4321.w, 0.0);\n        int _4526 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_4321.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _4232.z)), int(_4328.z + 0.5), 5);\n        own = _4526;\n        bool _4531 = (_4302 == 2) && (_4526 < 5);\n        wide = _4531;\n        tries = _4531 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4540 = (_4223 + 2) + (face * 6);\n        int param_15 = _4540;\n        int param_16 = _4540 + 1;\n        int param_17 = _4540 + 3;\n        vec4 _4554 = fa_light_texel(param_17);\n        int param_18 = _4540 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4540 + 5;\n        vec4 _4563 = fa_light_texel(param_19);\n        float _4575 = _4563.x * max(dot(_4554, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4592 = clamp(dot(n, _4554.xyz), -1.0, 1.0);\n        float _4611 = min(sqrt(1.0 - (_4592 * _4592)) / max(abs(dot(n, world - lpos)) / max(dot(_4554, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4614 = _4232.y;\n        float _4616;\n        if (_4614 > 0.0)\n        {\n            _4616 = _4614;\n        }\n        else\n        {\n            _4616 = 1.5 * _4575;\n        }\n        vec4 _4636 = vec4(world + (n * (_4616 * _4297)), 1.0);\n        float _4640 = dot(_4554, _4636);\n        if (_4640 < _4563.y)\n        {\n            return 1.0;\n        }\n        vec2 _4657 = vec2(dot(fa_light_texel(param_15), _4636), dot(fa_light_texel(param_16), _4636)) / vec2(_4640);\n        uv = _4657;\n        bool _4662 = _4657.x < rect.x;\n        bool _4671;\n        if (!_4662)\n        {\n            _4671 = uv.x > rect.z;\n        }\n        else\n        {\n            _4671 = _4662;\n        }\n        bool _4680;\n        if (!_4671)\n        {\n            _4680 = uv.y < rect.y;\n        }\n        else\n        {\n            _4680 = _4671;\n        }\n        bool _4689;\n        if (!_4680)\n        {\n            _4689 = uv.y > rect.w;\n        }\n        else\n        {\n            _4689 = _4680;\n        }\n        if (_4689)\n        {\n            return 1.0;\n        }\n        float _4695 = _4232.x;\n        float _4697;\n        if (_4695 > 0.0)\n        {\n            _4697 = _4695;\n        }\n        else\n        {\n            _4697 = 1.5 * _4575;\n        }\n        z = vec4(_4640 - (_4697 * (1.0 + (0.5 * _4611))), _4575, (_4575 * min(_4611, 3.0)) * 0.5, 0.0);\n        planes = _4563.yz;\n    }\n    float s = -1.0;\n    int _4737;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4769;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_4261)\n        {\n            if (wide)\n            {\n                _4737 = min((own + 2), 5);\n            }\n            else\n            {\n                _4737 = own;\n            }\n            int param_20 = _4737;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4758 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4758;\n            if (_4758 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4769 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4769 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _4302;\n        float param_37 = _4227.w;\n        float param_38 = _4769;\n        float _4812 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4812 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4812;\n        if (_4261)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4832;\n    if (s < 0.0)\n    {\n        _4832 = 1.0;\n    }\n    else\n    {\n        _4832 = mix(1.0, s, fade);\n    }\n    return _4832;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _6113 = fa_mesh_fs_params[25].w > 0.5;\n    bool _6119;\n    if (_6113)\n    {\n        _6119 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _6119 = _6113;\n    }\n    bool _6125;\n    if (_6119)\n    {\n        _6125 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _6125 = _6119;\n    }\n    if (_6125)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _6137 = fa_light_texel(param);\n        float _6138 = _6137.z;\n        if (_6138 > 0.5)\n        {\n            traced = true;\n            float _6151 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _6156 = fa_rt_slope;\n            float _6157 = ((0.00200000009499490261077880859375 * _6151) + 0.00999999977648258209228515625) + _6156;\n            vec4 _6163 = vec4(world, 1.0);\n            float _6168 = dot(fa_mesh_fs_params[28], _6163);\n            if (_6168 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _6185 = vec2(dot(fa_mesh_fs_params[26], _6163), dot(fa_mesh_fs_params[27], _6163)) / vec2(_6168);\n                float _6190 = (_6185.x * 0.5) + 0.5;\n                float _6194;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _6194 = (_6185.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _6194 = 0.5 - (_6185.y * 0.5);\n                }\n                bool _6210 = _6190 >= 0.0;\n                bool _6216;\n                if (_6210)\n                {\n                    _6216 = _6190 < 1.0;\n                }\n                else\n                {\n                    _6216 = _6210;\n                }\n                bool _6222;\n                if (_6216)\n                {\n                    _6222 = _6194 >= 0.0;\n                }\n                else\n                {\n                    _6222 = _6216;\n                }\n                bool _6228;\n                if (_6222)\n                {\n                    _6228 = _6194 < 1.0;\n                }\n                else\n                {\n                    _6228 = _6222;\n                }\n                if (_6228)\n                {\n                    ivec2 _6235 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _6246 = clamp(ivec2(vec2(_6190, _6194) * fa_mesh_fs_params[24].zw), ivec2(0), _6235 - ivec2(1));\n                    bool _6249 = _6138 < 1.5;\n                    float _6250;\n                    if (_6249)\n                    {\n                        _6250 = 1.0;\n                    }\n                    else\n                    {\n                        _6250 = (_6138 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _6264 = texelFetch(fa_screen_tex_fa_shadow_smp, _6246, 0);\n                    bool _6267 = _6264.w > 0.5;\n                    bool _6277;\n                    if (_6267)\n                    {\n                        _6277 = abs(_6151 - _6264.x) <= _6157;\n                    }\n                    else\n                    {\n                        _6277 = _6267;\n                    }\n                    if (_6277)\n                    {\n                        best = mod(floor(_6264.z / _6250), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _6246;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _6246 + ivec2(-1);\n                        ivec2 param_2 = _6235;\n                        float param_3 = _6151;\n                        float param_4 = _6157;\n                        float param_5 = _6250;\n                        float param_6 = best;\n                        float _6302 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _6302;\n                        ivec2 param_7 = _6246 + ivec2(0, -1);\n                        ivec2 param_8 = _6235;\n                        float param_9 = _6151;\n                        float param_10 = _6157;\n                        float param_11 = _6250;\n                        float param_12 = _6302;\n                        float _6316 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _6316;\n                        ivec2 param_13 = _6246 + ivec2(1, -1);\n                        ivec2 param_14 = _6235;\n                        float param_15 = _6151;\n                        float param_16 = _6157;\n                        float param_17 = _6250;\n                        float param_18 = _6316;\n                        float _6330 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _6330;\n                        ivec2 param_19 = _6246 + ivec2(-1, 0);\n                        ivec2 param_20 = _6235;\n                        float param_21 = _6151;\n                        float param_22 = _6157;\n                        float param_23 = _6250;\n                        float param_24 = _6330;\n                        float _6344 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _6344;\n                        ivec2 param_25 = _6246 + ivec2(1, 0);\n                        ivec2 param_26 = _6235;\n                        float param_27 = _6151;\n                        float param_28 = _6157;\n                        float param_29 = _6250;\n                        float param_30 = _6344;\n                        float _6358 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _6358;\n                        ivec2 param_31 = _6246 + ivec2(-1, 1);\n                        ivec2 param_32 = _6235;\n                        float param_33 = _6151;\n                        float param_34 = _6157;\n                        float param_35 = _6250;\n                        float param_36 = _6358;\n                        float _6372 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _6372;\n                        ivec2 param_37 = _6246 + ivec2(0, 1);\n                        ivec2 param_38 = _6235;\n                        float param_39 = _6151;\n                        float param_40 = _6157;\n                        float param_41 = _6250;\n                        float param_42 = _6372;\n                        float _6386 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _6386;\n                        ivec2 param_43 = _6246 + ivec2(1);\n                        ivec2 param_44 = _6235;\n                        float param_45 = _6151;\n                        float param_46 = _6157;\n                        float param_47 = _6250;\n                        float param_48 = _6386;\n                        float _6400 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _6400;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _6419 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_6235.x, 0), 0);\n                        float _6423;\n                        if (_6249)\n                        {\n                            _6423 = _6419.y;\n                        }\n                        else\n                        {\n                            float _6431;\n                            if (_6138 < 2.5)\n                            {\n                                _6431 = _6419.z;\n                            }\n                            else\n                            {\n                                _6431 = _6419.w;\n                            }\n                            _6423 = _6431;\n                        }\n                        if (_6423 < 16777214.0)\n                        {\n                            float param_49 = _6423;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _6450 = !traced;\n    bool _6457;\n    if (!_6450)\n    {\n        _6457 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _6457 = _6450;\n    }\n    if (_6457)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _6470 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _6470;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _8601 = fa_mesh_fs_params[24].x < 0.5;\n    bool _8608;\n    if (!_8601)\n    {\n        _8608 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _8608 = _8601;\n    }\n    if (_8608)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _8621 = fa_light_texel(param);\n    float _8622 = _8621.y;\n    float len = _8622;\n    if (_8622 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8632 = fa_mesh_fs_params[71].x > 0.0;\n    bool _8640;\n    if (_8632)\n    {\n        _8640 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _8640 = _8632;\n    }\n    vec4 _8641;\n    if (_8640)\n    {\n        _8641 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _8641 = fa_mesh_fs_params[0];\n    }\n    float _8652 = length(world - _8641.xyz);\n    float _8661 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _8652);\n    if (_8661 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8667 = len;\n    float _8670 = min(_8667, 0.89999997615814208984375 * dist);\n    len = _8670;\n    float _8675 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8652);\n    float _8680 = _8675 + (0.5 * _8670);\n    vec3 _8686 = world + (gn * _8675);\n    float _8688 = fa_shadow_noise();\n    float occ = 0.0;\n    float _8749;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8703 = (float(k) + _8688) * 0.083333335816860198974609375;\n        vec3 _8711 = _8686 + (l * (_8703 * len));\n        vec4 _8717 = vec4(_8711, 1.0);\n        float _8722 = dot(fa_mesh_fs_params[28], _8717);\n        if (_8722 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _8740 = vec2(dot(fa_mesh_fs_params[26], _8717), dot(fa_mesh_fs_params[27], _8717)) / vec2(_8722);\n        float _8744 = _8740.x * 0.5;\n        float _8745 = _8744 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8749 = (_8740.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8749 = 0.5 - (_8740.y * 0.5);\n        }\n        bool _8765 = _8745 < 0.0;\n        bool _8772;\n        if (!_8765)\n        {\n            _8772 = _8745 >= 1.0;\n        }\n        else\n        {\n            _8772 = _8765;\n        }\n        bool _8779;\n        if (!_8772)\n        {\n            _8779 = _8749 < 0.0;\n        }\n        else\n        {\n            _8779 = _8772;\n        }\n        bool _8786;\n        if (!_8779)\n        {\n            _8786 = _8749 >= 1.0;\n        }\n        else\n        {\n            _8786 = _8779;\n        }\n        if (_8786)\n        {\n            break;\n        }\n        vec4 _8810 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_8745, _8749) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_8810.w < 0.5)\n        {\n            continue;\n        }\n        float _8828 = (dot(fa_mesh_fs_params[29].xyz, _8711) + fa_mesh_fs_params[29].w) - _8810.x;\n        if ((_8828 > _8675) && (_8828 < _8680))\n        {\n            occ = max(occ, (1.0 - (_8703 * _8703)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_8745, 0.5 - _8744), min(_8749, 1.0 - _8749))));\n        }\n    }\n    return 1.0 - (occ * _8661);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9526 = fa_baked_keep(param);\n    if (_9526 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _9552 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _17138 = _9552.color;\n    float _17139 = _9552.attenuation;\n    float _17140 = _9552.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _9556 = shadow_always || fa_light_is_area;\n    bool _9563;\n    if (!_9556)\n    {\n        _9563 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _9563 = _9556;\n    }\n    bool _9572;\n    if (!_9563)\n    {\n        _9572 = dot(seen, _9552.direction) > 0.0;\n    }\n    else\n    {\n        _9572 = _9563;\n    }\n    bool _9581;\n    if (!_9572)\n    {\n        _9581 = dot(coat, _9552.direction) > 0.0;\n    }\n    else\n    {\n        _9581 = _9572;\n    }\n    bool _9588;\n    if (_9581)\n    {\n        _9588 = _9552.type == 0;\n    }\n    else\n    {\n        _9588 = _9581;\n    }\n    if (_9588 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _9552.direction;\n        float _9599 = fa_shadow_factor(param_5, param_6);\n        _17140 = _9599;\n        _17138 = (_17138 * _9599) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9616;\n        if (_9581)\n        {\n            _9616 = _9552.type != 0;\n        }\n        else\n        {\n            _9616 = _9581;\n        }\n        bool _9622;\n        if (_9616)\n        {\n            _9622 = _17139 > 0.0;\n        }\n        else\n        {\n            _9622 = _9616;\n        }\n        if (_9622)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _9552.direction;\n            float _9641 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _17140 = _9641;\n            _17138 = (_17138 * _9641) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9660;\n    if (_9581)\n    {\n        _9660 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _9660 = _9581;\n    }\n    bool _9666;\n    if (_9660)\n    {\n        _9666 = _17139 > 0.0;\n    }\n    else\n    {\n        _9666 = _9660;\n    }\n    if (_9666)\n    {\n        float _9673;\n        if (_9552.type == 0)\n        {\n            _9673 = 1000000000.0;\n        }\n        else\n        {\n            _9673 = _9552._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _9552.direction;\n        float param_18 = _9673;\n        float _9691 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _17140 *= _9691;\n        _17138 *= _9691;\n    }\n    float _9704 = _17139;\n    float _9705 = _9704 * _9526;\n    _17139 = _9705;\n    vec3 _9709 = _17138;\n    vec3 _9710 = _9709 * _9526;\n    _17138 = _9710;\n    return LightSample(_9552.direction, _9710, _9705, _17140, _9552._distance, _9552.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _9781 = v - (n * dot(v, n));\n    vec3 t = _9781;\n    float _9785 = dot(_9781, _9781);\n    float l2 = _9785;\n    if (_9785 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _9795;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9795 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9795 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _9795;\n        l2 = dot(_9795, _9795);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _10182;\n    if ((j == 0) || (j == 7))\n    {\n        _10182 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _10192;\n        if ((j == 3) || (j == 4))\n        {\n            _10192 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _10192 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _10182 = _10192;\n    }\n    float _10213;\n    if ((j == 1) || (j == 2))\n    {\n        _10213 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _10222;\n        if ((j == 5) || (j == 6))\n        {\n            _10222 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _10222 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _10213 = _10222;\n    }\n    return (pc + (ex * _10182)) + (ey * _10213);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _9830 = dot(a, a);\n    float _9834 = dot(b, b);\n    if ((_9830 < 1.0000000195414813782625560981111e-24) || (_9834 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9848 = a * inversesqrt(_9830);\n    vec3 _9853 = b * inversesqrt(_9834);\n    float _9857 = dot(_9848, _9853);\n    float _9860 = abs(_9857);\n    float g = (((((((((((0.0416471660137176513671875 * _9860) - 0.1924748718738555908203125) * _9860) + 0.4179156124591827392578125) * _9860) - 0.616057217121124267578125) * _9860) + 0.777722418308258056640625) * _9860) - 0.999542415142059326171875) * _9860) + 1.570791721343994140625;\n    if (_9857 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_9857 * _9857), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9848, _9853) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _9917 = a.z > 0.0;\n    bool _9921 = b.z > 0.0;\n    if (_9917 && _9921)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9917 != _9921)\n        {\n            vec3 _9956 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9956.z = 0.0;\n            if (_9917)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _9956;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9956;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _9956;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9956;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _10005 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _10031 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _10057 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _10083 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _10005;\n    vec3 param_1 = _10031;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _10031;\n    vec3 param_7 = _10057;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _10057;\n    vec3 param_13 = _10083;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _10083;\n    vec3 param_19 = _10005;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _10251 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _10269;\n    for (int k = 0; k < (2 * _10251); k++)\n    {\n        bool _10266 = k >= _10251;\n        if (_10266)\n        {\n            _10269 = k - _10251;\n        }\n        else\n        {\n            _10269 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_10251 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _10315 = 2 * _10269;\n            int param_4 = _10315 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _10315 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _10315 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _10352 = bvec4(_10266);\n        vec4 param_16 = vec4(_10352.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _10352.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _10352.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _10352.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _10363 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_10266)\n        {\n            vec2 _17493 = sum;\n            _17493.y = _17493.y + _10363;\n            sum = _17493;\n        }\n        else\n        {\n            vec2 _17496 = sum;\n            _17496.x = _17496.x + _10363;\n            sum = _17496;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _10387 = fa_light_base(param);\n    int param_1 = _10387;\n    int param_2 = _10387 + 1;\n    int param_3 = _10387 + 2;\n    int param_4 = _10387 + 4;\n    vec4 _10409 = fa_light_texel(param_4);\n    int param_5 = _10387 + 5;\n    vec4 _10414 = fa_light_texel(param_5);\n    int param_6 = _10387 + 6;\n    vec4 _10419 = fa_light_texel(param_6);\n    float _10420 = _10419.w;\n    vec3 _10425 = fa_light_texel(param_1).xyz - world_pos;\n    bool _10427 = _10420 < 1.5;\n    bool _10434;\n    if (_10427)\n    {\n        _10434 = dot(normalize(fa_light_texel(param_3).xyz), _10425) >= 0.0;\n    }\n    else\n    {\n        _10434 = _10427;\n    }\n    if (_10434)\n    {\n        return vec3(0.0);\n    }\n    bool _10443 = (_10420 > 0.5) && _10427;\n    float _10447 = _10443 ? 1.0539000034332275390625 : 1.0;\n    vec3 _10450 = _10409.xyz;\n    float _10452 = _10409.w;\n    vec3 _10458 = _10414.xyz;\n    float _10460 = _10414.w;\n    vec3 up = _10458 * (_10460 * _10447);\n    float _10466;\n    if (_10443)\n    {\n        _10466 = (3.1415927410125732421875 * _10452) * _10452;\n    }\n    else\n    {\n        _10466 = (4.0 * _10452) * _10460;\n    }\n    if (_10420 > 1.5)\n    {\n        vec3 _10492 = cross(_10450, -_10425);\n        vec3 perp = _10492;\n        float _10496 = dot(_10492, _10492);\n        vec3 _10499;\n        if (_10496 > 1.0000000133514319600180897396058e-10)\n        {\n            _10499 = perp * inversesqrt(_10496);\n        }\n        else\n        {\n            _10499 = _10458;\n        }\n        perp = _10499;\n        up = _10499 * _10460;\n    }\n    float _10520 = max(_10466, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _10530 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _10530;\n    vec3 param_10 = n;\n    vec3 param_11 = _10425;\n    vec3 param_12 = _10530;\n    vec3 param_13 = n;\n    vec3 param_14 = _10450 * (_10452 * _10447);\n    vec3 param_15 = _10530;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _10561 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _10561;\n    vec2 param_21 = _10561 + vec2(64.0, 0.0);\n    vec4 _10571 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _10420;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _10583 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10583.x) + (((f0 * _10571.x) + ((vec3(f90) - f0) * _10571.y)) * _10583.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_10425, _10425)) + _10520) / _10520) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _8212 = 1.0 / alpha;\n    return ((2.0 + _8212) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _8212)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _8247 = max(dot(L.nc, l), 0.0);\n    float _8253 = max(dot(L.nc, h), 0.0);\n    float _8262 = ((_8253 * _8253) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _8262) * _8262)) * (0.5 / max(mix((2.0 * _8247) * L.coat_ndv, _8247 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _8247)) * _8247;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _10620;\n    if (L.sheen_on)\n    {\n        _10620 = L.sheen_scale;\n    }\n    else\n    {\n        _10620 = 1.0;\n    }\n    vec3 result = base * (L.keep * _10620);\n    vec3 _10633 = normalize(l + v);\n    int param = li;\n    vec3 _10644 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10653 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10633), 0.0);\n        float param_3 = _10653;\n        float param_4 = ndv;\n        result += ((L.sheen * _10644) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10653)) * _10653) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _10633;\n        float param_8 = max(dot(v, _10633), 0.0);\n        result += (_10644 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _8115 = tdh / at;\n    float _8119 = bdh / ab;\n    float _8131 = ((_8115 * _8115) + (_8119 * _8119)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _8131) * _8131);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _8315 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _8319 = max(_8315 * 0.25, 1.0);\n    float _8341 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _8345 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _8341) * pow(sqrt(max(1.0 - (_8341 * _8341), 0.0)), _8315)) * (_8315 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _8345) * pow(sqrt(max(1.0 - (_8345 * _8345), 0.0)), _8319)) * (_8319 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _8392 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _8405 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8471 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _8471) * _8471);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_8405 * ((d_ggx * vis) * 3.1415927410125732421875)) * _8392);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _8405;\n        float param_17 = a2;\n        base = diffuse_color + mix((_8405 * ((d_ggx * vis) * 3.1415927410125732421875)) * _8392, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _8392));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(ivec2 p, ivec2 size, float d)\n{\n    ivec2 _5771 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5778 = texelFetch(fa_screen_tex_fa_shadow_smp, _5771, 0);\n    float _5784 = abs(d - _5778.x);\n    if ((_5778.w > 0.5) && (_5784 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5784;\n        fa_rt_many_px = _5771;\n    }\n}\n\nvec3 fa_rt_many(vec3 world, vec3 diffuse_color, vec3 spec_color)\n{\n    vec4 _5801 = vec4(world, 1.0);\n    vec2 _5820 = vec2(dot(fa_mesh_fs_params[26], _5801), dot(fa_mesh_fs_params[27], _5801)) / vec2(max(dot(fa_mesh_fs_params[28], _5801), 9.9999997473787516355514526367188e-05));\n    float _5829;\n    if (fa_mesh_fs_params[24].y > 0.5)\n    {\n        _5829 = (_5820.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5829 = 0.5 - (_5820.y * 0.5);\n    }\n    ivec2 _5847 = ivec2(fa_mesh_fs_params[24].zw);\n    ivec2 _5858 = clamp(ivec2(vec2((_5820.x * 0.5) + 0.5, _5829) * fa_mesh_fs_params[24].zw), ivec2(0), _5847 - ivec2(1));\n    float _5867 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    ivec2 param = _5858;\n    ivec2 param_1 = _5847;\n    float param_2 = _5867;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5867)))\n    {\n        ivec2 param_3 = _5858 + ivec2(-1, 0);\n        ivec2 param_4 = _5847;\n        float param_5 = _5867;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        ivec2 param_6 = _5858 + ivec2(1, 0);\n        ivec2 param_7 = _5847;\n        float param_8 = _5867;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        ivec2 param_9 = _5858 + ivec2(0, -1);\n        ivec2 param_10 = _5847;\n        float param_11 = _5867;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        ivec2 param_12 = _5858 + ivec2(0, 1);\n        ivec2 param_13 = _5847;\n        float param_14 = _5867;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        ivec2 param_15 = _5858 + ivec2(-1);\n        ivec2 param_16 = _5847;\n        float param_17 = _5867;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        ivec2 param_18 = _5858 + ivec2(1, -1);\n        ivec2 param_19 = _5847;\n        float param_20 = _5867;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        ivec2 param_21 = _5858 + ivec2(-1, 1);\n        ivec2 param_22 = _5847;\n        float param_23 = _5867;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        ivec2 param_24 = _5858 + ivec2(1);\n        ivec2 param_25 = _5847;\n        float param_26 = _5867;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        ivec2 param_27 = _5858 + ivec2(-2, 0);\n        ivec2 param_28 = _5847;\n        float param_29 = _5867;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        ivec2 param_30 = _5858 + ivec2(2, 0);\n        ivec2 param_31 = _5847;\n        float param_32 = _5867;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        ivec2 param_33 = _5858 + ivec2(0, -2);\n        ivec2 param_34 = _5847;\n        float param_35 = _5867;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        ivec2 param_36 = _5858 + ivec2(0, 2);\n        ivec2 param_37 = _5847;\n        float param_38 = _5867;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        ivec2 param_39 = _5858 + ivec2(-2);\n        ivec2 param_40 = _5847;\n        float param_41 = _5867;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        ivec2 param_42 = _5858 + ivec2(2, -2);\n        ivec2 param_43 = _5847;\n        float param_44 = _5867;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        ivec2 param_45 = _5858 + ivec2(-2, 2);\n        ivec2 param_46 = _5847;\n        float param_47 = _5867;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        ivec2 param_48 = _5858 + ivec2(2);\n        ivec2 param_49 = _5847;\n        float param_50 = _5867;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        ivec2 param_51 = _5858 + ivec2(-3, 0);\n        ivec2 param_52 = _5847;\n        float param_53 = _5867;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        ivec2 param_54 = _5858 + ivec2(3, 0);\n        ivec2 param_55 = _5847;\n        float param_56 = _5867;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        ivec2 param_57 = _5858 + ivec2(0, -3);\n        ivec2 param_58 = _5847;\n        float param_59 = _5867;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        ivec2 param_60 = _5858 + ivec2(0, 3);\n        ivec2 param_61 = _5847;\n        float param_62 = _5867;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return vec3(0.0);\n    }\n    int _6081 = _5847.x;\n    return (diffuse_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(2 * _6081, 0), 0).xyz) + (spec_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(_6081, 0), 0).yzw);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _7380 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _7383 = _7380.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_7383 * _7383, exp2((-9.27999973297119140625) * ndv)) * _7383) + _7380.y)) + _7380.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6815 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6822 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6829 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6835 = dot(bx.xyz, d);\n    float _6839 = dot(by.xyz, d);\n    float _6843 = dot(bz.xyz, d);\n    float _6849;\n    if (_6835 > 9.9999999747524270787835121154785e-07)\n    {\n        _6849 = (1.0 - _6815) / _6835;\n    }\n    else\n    {\n        float _6863;\n        if (_6835 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6863 = ((-1.0) - _6815) / _6835;\n        }\n        else\n        {\n            _6863 = 1000000015047466219876688855040.0;\n        }\n        _6849 = _6863;\n    }\n    float tx = _6849;\n    float _6880;\n    if (_6839 > 9.9999999747524270787835121154785e-07)\n    {\n        _6880 = (1.0 - _6822) / _6839;\n    }\n    else\n    {\n        float _6893;\n        if (_6839 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6893 = ((-1.0) - _6822) / _6839;\n        }\n        else\n        {\n            _6893 = 1000000015047466219876688855040.0;\n        }\n        _6880 = _6893;\n    }\n    float ty = _6880;\n    float _6909;\n    if (_6843 > 9.9999999747524270787835121154785e-07)\n    {\n        _6909 = (1.0 - _6829) / _6843;\n    }\n    else\n    {\n        float _6922;\n        if (_6843 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6922 = ((-1.0) - _6829) / _6843;\n        }\n        else\n        {\n            _6922 = 1000000015047466219876688855040.0;\n        }\n        _6909 = _6922;\n    }\n    float _6934 = tx;\n    float _6937 = (_6934 > 0.0) ? _6934 : 1000000015047466219876688855040.0;\n    tx = _6937;\n    float _6938 = ty;\n    float _6941 = (_6938 > 0.0) ? _6938 : 1000000015047466219876688855040.0;\n    ty = _6941;\n    float _6951 = min(_6937, min(_6941, (_6909 > 0.0) ? _6909 : 1000000015047466219876688855040.0));\n    if (_6951 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6967 = (fa_world_pos + (d * _6951)) - posw.xyz;\n    vec3 _6972;\n    if (dot(_6967, _6967) > 1.0000000133514319600180897396058e-10)\n    {\n        _6972 = normalize(_6967);\n    }\n    else\n    {\n        _6972 = d;\n    }\n    return _6972;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _6648;\n    if (lv == 0)\n    {\n        _6648 = 0.0;\n    }\n    else\n    {\n        _6648 = res + 2.0;\n    }\n    float _6658;\n    if (lv == 0)\n    {\n        _6658 = 0.0;\n    }\n    else\n    {\n        _6658 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_6648, _6658)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _6704;\n    if (res > 64.5)\n    {\n        _6704 = 5.0;\n    }\n    else\n    {\n        _6704 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6719 = clamp(rough, 0.0, 1.0) * (_6704 - 1.0);\n    int _6726 = int(min(floor(_6719), _6704 - 2.0));\n    float _6731 = _6719 - float(_6726);\n    vec3 param = d;\n    vec2 _6735 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6726;\n    vec2 param_4 = _6735;\n    vec3 _6745 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6731 < 0.00200000009499490261077880859375)\n    {\n        return _6745;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6726 + 1;\n    vec2 param_8 = _6735;\n    return mix(_6745, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_6731));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6998 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _7002 = _6998 > 0.0005000000237487256526947021484375;\n    bool _7008;\n    if (_7002)\n    {\n        _7008 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _7008 = _7002;\n    }\n    if (_7008)\n    {\n        float _7014 = rough * rough;\n        float _7043 = 0.60000002384185791015625 * _7014;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _7014)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _7043, 0.0500000007450580596923828125 + _7043, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_7014 * 0.60000002384185791015625)) * _6998;\n    }\n    vec4 _7107;\n    vec4 _7128;\n    vec4 _7142;\n    vec4 _7156;\n    vec4 _7170;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6998;\n        bool _7097;\n        if (_7002)\n        {\n            _7097 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _7097 = _7002;\n        }\n        bool run = _7097;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _7107 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _7107 = fa_mesh_fs_params[47];\n            }\n            origin = _7107.xy;\n            res = _7107.z;\n            wgt = _7107.w;\n            run = _7107.w > 0.0;\n            if (t == 1)\n            {\n                _7128 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _7128 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _7142 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _7142 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _7156 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _7156 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _7170 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _7170 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _7128;\n                vec4 param_2 = _7142;\n                vec4 param_3 = _7156;\n                vec4 param_4 = _7170;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _7935 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7935, _7935) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_7935), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7963;\n            if (L.aniso >= 0.0)\n            {\n                _7963 = L.b;\n            }\n            else\n            {\n                _7963 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7963, v), _7963), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7994 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7994.x) + (vec3(L.f90) * _7994.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _8064 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _8064.x) + _8064.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(vec3 n, float roughness)\n{\n    float _14597 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_14597 > 0.0))\n    {\n        return 1.0;\n    }\n    vec3 param = n;\n    return mix(1.0, clamp((dot(fa_pv_light, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / max(dot(fa_ambient_light(param), vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _14597);\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _8931 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _8935 = fa_xm_origin(param_1);\n    vec2 _8941 = (uv * _8931) - vec2(0.5);\n    vec2 _8944 = fract(_8941);\n    vec2 _8947 = floor(_8941);\n    vec2 param_2 = _8931;\n    vec2 param_3 = _8935;\n    vec2 param_4 = _8947;\n    vec2 param_5 = _8931;\n    vec2 param_6 = _8935;\n    vec2 param_7 = _8947 + vec2(1.0, 0.0);\n    vec2 param_8 = _8931;\n    vec2 param_9 = _8935;\n    vec2 param_10 = _8947 + vec2(0.0, 1.0);\n    vec2 param_11 = _8931;\n    vec2 param_12 = _8935;\n    vec2 param_13 = _8947 + vec2(1.0);\n    vec3 _8989 = vec3(_8944.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8989), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8989), vec3(_8944.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _9008 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _9012 = clamp(lod, 0.0, _9008);\n    int _9016 = int(floor(_9012));\n    int param = _9016;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _9026 = float(_9016);\n    float _9027 = _9012 - _9026;\n    bool _9029 = _9027 > 0.001000000047497451305389404296875;\n    bool _9036;\n    if (_9029)\n    {\n        _9036 = _9026 < _9008;\n    }\n    else\n    {\n        _9036 = _9029;\n    }\n    if (_9036)\n    {\n        int param_2 = _9016 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_9027));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _9062 = fa_env_brdf(param, param_1);\n    vec3 _9086 = ((vec3(1.0) - clamp((f0 * _9062.x) + (vec3(f90) * _9062.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _9086;\n    float _9092 = max(s.thickness, 0.0);\n    bool _9097 = _9092 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _9097)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _9092);\n    }\n    bool _9122 = fa_mesh_fs_params[30].w > 1.5;\n    bool _9128;\n    if (_9122)\n    {\n        _9128 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _9128 = _9122;\n    }\n    bool _9135;\n    if (!_9128)\n    {\n        _9135 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _9135 = _9128;\n    }\n    if (_9135)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _9150 = vec4(fa_world_pos, 1.0);\n    float _9155 = dot(fa_mesh_fs_params[28], _9150);\n    vec2 uv0 = vec2(0.5);\n    if (_9155 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _9173 = vec2(dot(fa_mesh_fs_params[26], _9150), dot(fa_mesh_fs_params[27], _9150)) / vec2(_9155);\n        float _9181;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9181 = (_9173.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9181 = 0.5 - (_9173.y * 0.5);\n        }\n        uv0 = vec2((_9173.x * 0.5) + 0.5, _9181);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _9202 = fa_xm_size(param_2);\n        vec2 _9210 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _9202);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_9210), 0).w > 0.5)\n        {\n            int _9230 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _9252 = abs(dx) > _9230;\n                    bool _9260;\n                    if (!_9252)\n                    {\n                        _9260 = abs(dy) > _9230;\n                    }\n                    else\n                    {\n                        _9260 = _9252;\n                    }\n                    if (_9260)\n                    {\n                        continue;\n                    }\n                    vec4 _9281 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_9210 + vec2(float(dx), float(dy)), vec2(0.0), _9202 - vec2(1.0))), 0);\n                    if (_9281.w > 0.5)\n                    {\n                        acc += _9281.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _9086 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_9097)\n    {\n        vec4 _9329 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _9092), 1.0);\n        float _9334 = dot(fa_mesh_fs_params[28], _9329);\n        uv = vec2(0.5);\n        if (_9334 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _9351 = vec2(dot(fa_mesh_fs_params[26], _9329), dot(fa_mesh_fs_params[27], _9329)) / vec2(_9334);\n            float _9359;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _9359 = (_9351.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _9359 = 0.5 - (_9351.y * 0.5);\n            }\n            uv = vec2((_9351.x * 0.5) + 0.5, _9359);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _5376 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _5379;\n            if (_5376 == 0)\n            {\n                _5379 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _5387;\n                if (_5376 == 1)\n                {\n                    _5387 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _5395;\n                    if (_5376 == 2)\n                    {\n                        _5395 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _5403;\n                        if (_5376 == 3)\n                        {\n                            _5403 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _5413 = bvec3(_5376 == 4);\n                            _5403 = vec3(_5413.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _5413.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _5413.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _5395 = _5403;\n                    }\n                    _5387 = _5395;\n                }\n                _5379 = _5387;\n            }\n            paint = mix(_5379, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _5435 = int(fa_shadows[25].x + 0.5);\n    float _5445 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint_1 = vec3(0.3499999940395355224609375);\n    bool _5448 = _5435 > 0;\n    bool _5457;\n    if (_5448)\n    {\n        int param = _5435 - 1;\n        _5457 = _5445 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5457 = _5448;\n    }\n    if (_5457)\n    {\n        tint_1 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5461 = _5435 > 1;\n        bool _5468;\n        if (_5461)\n        {\n            _5468 = _5445 > fa_shadows[24].x;\n        }\n        else\n        {\n            _5468 = _5461;\n        }\n        if (_5468)\n        {\n            tint_1 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5472 = _5435 > 2;\n        bool _5479;\n        if (_5472)\n        {\n            _5479 = _5445 > fa_shadows[24].y;\n        }\n        else\n        {\n            _5479 = _5472;\n        }\n        if (_5479)\n        {\n            tint_1 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5483 = _5435 > 3;\n        bool _5490;\n        if (_5483)\n        {\n            _5490 = _5445 > fa_shadows[24].z;\n        }\n        else\n        {\n            _5490 = _5483;\n        }\n        if (_5490)\n        {\n            tint_1 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint_1, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _14649 = int(fa_pv_info.x + 0.5);\n    vec3 _14653;\n    if (_14649 == 0)\n    {\n        _14653 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _14660;\n        if (_14649 == 1)\n        {\n            _14660 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _14670 = bvec3(_14649 == 2);\n            _14660 = vec3(_14670.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _14670.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _14670.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _14653 = _14660;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _14653 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nvec4 fa_fog_slice(vec4 g0, vec4 g1, int k, vec2 s)\n{\n    int _806 = int(g0.w);\n    vec2 _820 = clamp((s * g0.xy) - vec2(0.5), vec2(0.0), g0.xy - vec2(1.0));\n    ivec2 _823 = ivec2(_820);\n    ivec2 _834 = min((_823 + ivec2(1)), (ivec2(g0.xy) - ivec2(1)));\n    vec2 _839 = _820 - vec2(_823);\n    ivec2 _865 = ivec2((k - ((k / _806) * _806)) * int(g0.x), ((k / _806) * int(g0.y)) + int(g1.w));\n    vec4 _896 = vec4(_839.x);\n    return mix(mix(texelFetch(fa_screen_tex_fa_shadow_smp, _865 + _823, 0), texelFetch(fa_screen_tex_fa_shadow_smp, _865 + ivec2(_834.x, _823.y), 0), _896), mix(texelFetch(fa_screen_tex_fa_shadow_smp, _865 + ivec2(_823.x, _834.y), 0), texelFetch(fa_screen_tex_fa_shadow_smp, _865 + _834, 0), _896), vec4(_839.y));\n}\n\nvec4 fa_fog_read(vec4 g0, vec4 g1, vec2 s, float r)\n{\n    float _942 = clamp(r, 0.0, g1.y);\n    float _947;\n    if (_942 < g1.x)\n    {\n        _947 = _942 / g1.x;\n    }\n    else\n    {\n        _947 = 1.0 + (((g0.z - 1.0) * log(_942 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _972 = g0.z - 1.0;\n    int _974 = int(clamp(floor(_947), 0.0, _972));\n    float _978;\n    if (_974 == 0)\n    {\n        _978 = 0.0;\n    }\n    else\n    {\n        _978 = g1.x * exp((g1.z * float(_974 - 1)) / _972);\n    }\n    float _1016 = clamp((_942 - _978) / max((g1.x * exp((g1.z * float(_974)) / _972)) - _978, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    vec4 lo = vec4(0.0);\n    if (_974 > 0)\n    {\n        vec4 param = g0;\n        vec4 param_1 = g1;\n        int param_2 = _974 - 1;\n        vec2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    vec4 param_4 = g0;\n    vec4 param_5 = g1;\n    int param_6 = _974;\n    vec2 param_7 = s;\n    vec4 _1042 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _1045 = _1042.w;\n    float _1049 = max(_1045 - lo.w, 0.0);\n    float _1053;\n    if (_1049 > 9.9999997473787516355514526367188e-05)\n    {\n        float _1057 = -_1049;\n        _1053 = (1.0 - exp(_1057 * _1016)) / (1.0 - exp(_1057));\n    }\n    else\n    {\n        _1053 = _1016;\n    }\n    return vec4(mix(lo.xyz, _1042.xyz, vec3(_1053)), exp(-mix(lo.w, _1045, _1016)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _11190 = ivec2(frag) & ivec2(3);\n    int _11193 = _11190.x;\n    int _11196 = _11190.y;\n    int _11197 = _11196 & 1;\n    int _11210 = _11196 >> 1;\n    return (float((4 * ((2 * ((_11193 & 1) ^ _11197)) + _11197)) + ((2 * ((_11193 >> 1) ^ _11210)) + _11210)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _11233 = fa_mesh_fs_params[55].z > 0.5;\n    if (_11233)\n    {\n        vec3 param = c;\n        vec3 _11238 = fa_linear_to_srgb(param);\n        c = _11238;\n    }\n    float _11243 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _11248;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _11258;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _11258 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _11258 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_11258, 0.0);\n        _11248 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _11248 = 0.5;\n    }\n    c = floor((c * _11243) + vec3(_11248)) / vec3(_11243);\n    if (_11233)\n    {\n        vec3 param_2 = c;\n        vec3 _11288 = fa_srgb_to_linear(param_2);\n        c = _11288;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_fog_behind = vec3(0.0);\n    fa_fog_behind_k = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _16606 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _16606 = -_16606;\n    }\n    vec2 param = fa_uv;\n    vec2 _15556 = fa_retro_uv(param);\n    bool _15563 = fa_mesh_fs_params[71].x > 0.0;\n    bool _15571;\n    if (_15563)\n    {\n        _15571 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _15571 = _15563;\n    }\n    vec4 _15572;\n    if (_15571)\n    {\n        _15572 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _15572 = fa_mesh_fs_params[0];\n    }\n    vec3 _15584 = normalize(_15572.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _16606, fa_world_tangent, _15556, fa_vertex_color, _15584, gl_FrontFacing);\n    Surface _15592 = fa_standard_surface(param_2);\n    vec3 _16637 = _15592.albedo;\n    float _16638 = _15592.alpha;\n    vec3 _16639 = _15592.normal;\n    float _16640 = _15592.metallic;\n    float _16641 = _15592.roughness;\n    float _16642 = _15592.occlusion;\n    vec3 _16643 = _15592.emission;\n    float _16644 = _15592.clearcoat;\n    float _16645 = _15592.clearcoat_roughness;\n    vec3 _16646 = _15592.sheen_color;\n    float _16647 = _15592.sheen_roughness;\n    float _16648 = _15592.anisotropy;\n    float _16649 = _15592.anisotropy_rotation;\n    float _16650 = _15592.specular;\n    float _16651 = _15592.ior;\n    vec3 _16652 = _15592.specular_color;\n    float _16653 = _15592.transmission;\n    float _16654 = _15592.thickness;\n    vec3 _16655 = _15592.attenuation_color;\n    float _16656 = _15592.attenuation_distance;\n    float _16657 = _15592.hair;\n    float _16658 = _15592.hair_shift;\n    float _16659 = _15592.hair_secondary_shift;\n    vec3 _16660 = _15592.hair_secondary_color;\n    float _16661 = _15592.hair_wrap;\n    vec2 _16662 = _15592.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _16606, fa_world_tangent, _15556, fa_vertex_color, _15584, gl_FrontFacing);\n    Surface param_4 = _15592;\n    surface(param_3, param_4);\n    _16637 = param_4.albedo;\n    _16638 = param_4.alpha;\n    _16639 = param_4.normal;\n    _16640 = param_4.metallic;\n    _16641 = param_4.roughness;\n    _16642 = param_4.occlusion;\n    _16643 = param_4.emission;\n    _16644 = param_4.clearcoat;\n    _16645 = param_4.clearcoat_roughness;\n    _16646 = param_4.sheen_color;\n    _16647 = param_4.sheen_roughness;\n    _16648 = param_4.anisotropy;\n    _16649 = param_4.anisotropy_rotation;\n    _16650 = param_4.specular;\n    _16651 = param_4.ior;\n    _16652 = param_4.specular_color;\n    _16653 = param_4.transmission;\n    _16654 = param_4.thickness;\n    _16655 = param_4.attenuation_color;\n    _16656 = param_4.attenuation_distance;\n    _16657 = param_4.hair;\n    _16658 = param_4.hair_shift;\n    _16659 = param_4.hair_secondary_shift;\n    _16660 = param_4.hair_secondary_color;\n    _16661 = param_4.hair_wrap;\n    _16662 = param_4.hair_flow;\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        vec3 param_5 = fa_world_pos;\n        Surface param_6 = Surface(_16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647, _16648, _16649, _16650, _16651, _16652, _16653, _16654, _16655, _16656, _16657, _16658, _16659, _16660, _16661, _16662);\n        fa_ground_blend(param_5, param_6);\n        _16637 = param_6.albedo;\n        _16638 = param_6.alpha;\n        _16639 = param_6.normal;\n        _16640 = param_6.metallic;\n        _16641 = param_6.roughness;\n        _16642 = param_6.occlusion;\n        _16643 = param_6.emission;\n        _16644 = param_6.clearcoat;\n        _16645 = param_6.clearcoat_roughness;\n        _16646 = param_6.sheen_color;\n        _16647 = param_6.sheen_roughness;\n        _16648 = param_6.anisotropy;\n        _16649 = param_6.anisotropy_rotation;\n        _16650 = param_6.specular;\n        _16651 = param_6.ior;\n        _16652 = param_6.specular_color;\n        _16653 = param_6.transmission;\n        _16654 = param_6.thickness;\n        _16655 = param_6.attenuation_color;\n        _16656 = param_6.attenuation_distance;\n        _16657 = param_6.hair;\n        _16658 = param_6.hair_shift;\n        _16659 = param_6.hair_secondary_shift;\n        _16660 = param_6.hair_secondary_color;\n        _16661 = param_6.hair_wrap;\n        _16662 = param_6.hair_flow;\n    }\n    vec3 param_7 = fa_world_pos;\n    vec3 param_8 = _16606;\n    vec3 param_9 = _16637;\n    vec3 param_10 = _16639;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _16637 = param_9;\n    _16639 = param_10;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_11 = Surface(_16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647, _16648, _16649, _16650, _16651, _16652, _16653, _16654, _16655, _16656, _16657, _16658, _16659, _16660, _16661, _16662);\n        vec3 param_12 = _16606;\n        fa_apply_weather(param_11, param_12);\n        _16637 = param_11.albedo;\n        _16638 = param_11.alpha;\n        _16639 = param_11.normal;\n        _16640 = param_11.metallic;\n        _16641 = param_11.roughness;\n        _16642 = param_11.occlusion;\n        _16643 = param_11.emission;\n        _16644 = param_11.clearcoat;\n        _16645 = param_11.clearcoat_roughness;\n        _16646 = param_11.sheen_color;\n        _16647 = param_11.sheen_roughness;\n        _16648 = param_11.anisotropy;\n        _16649 = param_11.anisotropy_rotation;\n        _16650 = param_11.specular;\n        _16651 = param_11.ior;\n        _16652 = param_11.specular_color;\n        _16653 = param_11.transmission;\n        _16654 = param_11.thickness;\n        _16655 = param_11.attenuation_color;\n        _16656 = param_11.attenuation_distance;\n        _16657 = param_11.hair;\n        _16658 = param_11.hair_shift;\n        _16659 = param_11.hair_secondary_shift;\n        _16660 = param_11.hair_secondary_color;\n        _16661 = param_11.hair_wrap;\n        _16662 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _16637;\n    }\n    else\n    {\n        vec3 _15656 = normalize(_16639);\n        bool _15662 = fa_mesh_fs_params[54].y > 0.5;\n        bool _15668;\n        if (_15662)\n        {\n            _15668 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _15668 = _15662;\n        }\n        if (_15668)\n        {\n            vec3 param_13 = _15656;\n            vec3 param_14 = _15584;\n            fa_pv_apply(param_13, param_14);\n        }\n        float _15679 = clamp(_16640, 0.0, 1.0);\n        float _15683 = clamp(_16641, 0.0500000007450580596923828125, 1.0);\n        float _15687 = _15683 * _15683;\n        float _15691 = _15687 * _15687;\n        float _15696 = max(dot(_15656, _15584), 9.9999997473787516355514526367188e-05);\n        float _15702 = 1.0 - _15679;\n        float _15703 = clamp(_16653, 0.0, 1.0) * _15702;\n        vec3 _15712 = (_16637 * _15702) * (1.0 - _15703);\n        vec3 _15719 = mix(vec3(0.039999999105930328369140625), _16637, vec3(_15679));\n        vec3 f0 = _15719;\n        SurfaceInput param_15 = SurfaceInput(fa_world_pos, _16606, fa_world_tangent, _15556, fa_vertex_color, _15584, gl_FrontFacing);\n        Surface param_16 = Surface(_16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647, _16648, _16649, _16650, _16651, _16652, _16653, _16654, _16655, _16656, _16657, _16658, _16659, _16660, _16661, _16662);\n        vec3 param_17 = _15656;\n        vec3 param_18 = _15584;\n        float param_19 = _15679;\n        float param_20 = _15683;\n        vec3 param_21 = _15719;\n        FaLayers _15735 = fa_layers_setup(param_15, param_16, param_17, param_18, param_19, param_20, param_21);\n        f0 = param_21;\n        vec3 param_22 = _15656;\n        vec3 lit = (fa_indirect_diffuse(param_22) * _15712) * _16642;\n        if (_15735.on)\n        {\n            lit *= _15735.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (fa_mesh_fs_params[53].z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        vec3 _15833;\n        float _15904;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_23 = ln;\n            int _15776 = fa_cl_light(param_23);\n            int param_24 = _15776;\n            if (fa_baked_keep(param_24) <= 0.0)\n            {\n                continue;\n            }\n            bool _15790 = (fa_mesh_fs_params[53].z > 0.5) && (ln >= fa_cl_ndir);\n            bool _15797;\n            if (_15790)\n            {\n                int param_25 = _15776;\n                _15797 = !fa_light_looped(param_25);\n            }\n            else\n            {\n                _15797 = _15790;\n            }\n            if (_15797)\n            {\n                continue;\n            }\n            vec3 sgn = _16606;\n            bool _15806 = fa_mesh_fs_params[59].x > 0.0;\n            bool _15813;\n            if (_15806)\n            {\n                int param_26 = _15776;\n                _15813 = fa_light_type(param_26) < 2.5;\n            }\n            else\n            {\n                _15813 = _15806;\n            }\n            if (_15813)\n            {\n                int param_27 = _15776;\n                vec3 param_28 = fa_world_pos;\n                vec3 param_29 = _16606;\n                sgn = fa_leaf_shadow_normal(param_27, param_28, param_29);\n            }\n            bool _15832;\n            if (_15735.on)\n            {\n                _15832 = _15735.coat > 0.0;\n            }\n            else\n            {\n                _15832 = _15735.on;\n            }\n            if (_15832)\n            {\n                _15833 = _15735.nc;\n            }\n            else\n            {\n                _15833 = _15656;\n            }\n            bool _15853;\n            if (!_15806)\n            {\n                _15853 = _15735.on && _15735.hair_on;\n            }\n            else\n            {\n                _15853 = _15806;\n            }\n            int param_30 = _15776;\n            vec3 param_31 = fa_world_pos;\n            vec3 param_32 = sgn;\n            vec3 param_33 = _15656;\n            vec3 param_34 = _15833;\n            bool param_35 = _15853;\n            LightSample _15868 = fa_light_shadowed(param_30, param_31, param_32, param_33, param_34, param_35);\n            float _15875 = dot(_15656, _15868.direction);\n            float _15876 = max(_15875, 0.0);\n            float _15882 = _15868.attenuation * _15868.shadow;\n            vec3 _15887 = normalize(_15868.direction + _15584);\n            float _15892 = max(dot(_15656, _15887), 0.0);\n            float _15897 = max(dot(_15584, _15887), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_15735.on)\n                {\n                    _15904 = _15735.f90;\n                }\n                else\n                {\n                    _15904 = 1.0;\n                }\n                int param_36 = _15776;\n                vec3 param_37 = fa_world_pos;\n                vec3 param_38 = _15656;\n                vec3 param_39 = _15584;\n                vec3 param_40 = _15712;\n                vec3 param_41 = f0;\n                float param_42 = _15904;\n                float param_43 = _15683;\n                float param_44 = _15696;\n                float param_45 = _15882;\n                vec3 area = fa_area_shade(param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                if (_15735.on)\n                {\n                    FaLayers param_46 = _15735;\n                    vec3 param_47 = area;\n                    int param_48 = _15776;\n                    vec3 param_49 = _15656;\n                    vec3 param_50 = _15584;\n                    vec3 param_51 = _15868.direction;\n                    float param_52 = _15696;\n                    float param_53 = _15882;\n                    area = fa_area_layers(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_15735.on)\n                {\n                    FaLayers param_54 = _15735;\n                    vec3 param_55 = _15712;\n                    vec3 param_56 = f0;\n                    vec3 param_57 = _15656;\n                    vec3 param_58 = _15584;\n                    vec3 param_59 = _15868.direction;\n                    vec3 param_60 = _15887;\n                    float param_61 = _15876;\n                    float param_62 = _15696;\n                    float param_63 = _15892;\n                    float param_64 = _15897;\n                    float param_65 = _15687;\n                    float param_66 = _15691;\n                    int param_67 = _15776;\n                    lit += (fa_layers_light(param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66) * ((fa_light_rgb(param_67) * fa_light_tint) * _15882));\n                }\n                else\n                {\n                    float _16008 = ((_15892 * _15892) * (_15691 - 1.0)) + 1.0;\n                    int param_68 = _15776;\n                    lit += (((_15712 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _15897, 5.0))) * (((_15691 / ((3.1415927410125732421875 * _16008) * _16008)) * (0.5 / max(mix((2.0 * _15876) * _15696, _15876 + _15696, _15687), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _15876))) * (fa_light_rgb(param_68) * fa_light_tint)) * (_15876 * _15882));\n                }\n            }\n            if (_15806 && (!fa_light_is_area))\n            {\n                float _16076 = clamp(-_15875, 0.0, 1.0);\n                if (_16076 > 0.0)\n                {\n                    int param_69 = _15776;\n                    lit += (((_15712 * fa_mesh_fs_params[60].xyz) * (fa_light_rgb(param_69) * fa_light_tint)) * (((_15882 * _16076) * pow(clamp(dot(_15584, -_15868.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[59].y)) * fa_mesh_fs_params[59].x));\n                }\n            }\n        }\n        if (fa_mesh_fs_params[53].z > 0.5)\n        {\n            vec3 param_70 = fa_world_pos;\n            vec3 param_71 = _15712;\n            vec3 param_72 = max(f0, vec3(0.039999999105930328369140625));\n            vec3 _16127 = fa_rt_many(param_70, param_71, param_72);\n            lit += _16127;\n        }\n        FaLayers param_73 = _15735;\n        vec3 param_74 = _15656;\n        vec3 param_75 = _15584;\n        vec3 param_76 = f0;\n        float param_77 = _15683;\n        float param_78 = _16642;\n        vec3 param_79 = _15656;\n        float param_80 = _15683;\n        lit += (fa_layers_ibl(param_73, param_74, param_75, param_76, param_77, param_78) * fa_pv_reflect(param_79, param_80));\n        if (_15703 > 0.0)\n        {\n            float _16159;\n            if (_15735.on)\n            {\n                _16159 = _15735.f90;\n            }\n            else\n            {\n                _16159 = 1.0;\n            }\n            float _16167;\n            if (_15735.on)\n            {\n                _16167 = _15735.base_scale;\n            }\n            else\n            {\n                _16167 = 1.0;\n            }\n            Surface param_81 = Surface(_16637, _16638, _16639, _16640, _16641, _16642, _16643, _16644, _16645, _16646, _16647, _16648, _16649, _16650, _16651, _16652, _16653, _16654, _16655, _16656, _16657, _16658, _16659, _16660, _16661, _16662);\n            vec3 param_82 = _15656;\n            vec3 param_83 = _15584;\n            float param_84 = _15683;\n            vec3 param_85 = f0;\n            float param_86 = _16159;\n            float param_87 = _16167;\n            float param_88 = _15703;\n            float param_89 = fa_tr_blend;\n            vec3 _16191 = fa_transmitted(param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89);\n            fa_tr_blend = param_89;\n            lit += _16191;\n            fa_fog_behind += _16191;\n            fa_fog_behind_k = _15703 * dot(clamp(_16637, vec3(0.0), vec3(1.0)), vec3(0.3333333432674407958984375));\n        }\n        result = lit;\n    }\n    vec3 _16208 = result;\n    vec3 _16209 = _16208 + _16643;\n    result = _16209;\n    vec3 param_90 = _16209;\n    vec3 param_91 = fa_world_pos;\n    vec3 _16215 = fa_shadow_debug(param_90, param_91);\n    result = _16215;\n    vec3 param_92 = _16215;\n    result = fa_pv_debug(param_92);\n    bool _16221 = fa_mesh_fs_params[7].w > 0.0;\n    bool _16228;\n    if (!_16221)\n    {\n        _16228 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _16228 = _16221;\n    }\n    if (_16228)\n    {\n        bool _16244;\n        if (_15563)\n        {\n            _16244 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _16244 = _15563;\n        }\n        vec4 _16245;\n        if (_16244)\n        {\n            _16245 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _16245 = fa_mesh_fs_params[0];\n        }\n        vec3 _16255 = fa_world_pos - _16245.xyz;\n        float _16261 = dot(_16255, fa_mesh_fs_params[9].xyz);\n        bool _16265 = fa_mesh_fs_params[9].w > 0.5;\n        float _16266;\n        if (_16265)\n        {\n            _16266 = _16261;\n        }\n        else\n        {\n            _16266 = length(_16255);\n        }\n        float _16278 = _16266 - fa_mesh_fs_params[8].x;\n        if (_16278 > 0.0)\n        {\n            float _16287 = fa_mesh_fs_params[7].w * _16278;\n            float tau = _16287 * _16287;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _16303;\n                if (_16265)\n                {\n                    _16303 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _16261);\n                }\n                else\n                {\n                    bool _16323;\n                    if (_15563)\n                    {\n                        _16323 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _16323 = _15563;\n                    }\n                    vec4 _16324;\n                    if (_16323)\n                    {\n                        _16324 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _16324 = fa_mesh_fs_params[0];\n                    }\n                    _16303 = _16324.y;\n                }\n                float _16343 = mix(_16303, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _16266, 0.0, 1.0));\n                float _16347 = fa_world_pos.y - _16343;\n                float _16352 = _16343 - fa_mesh_fs_params[8].z;\n                float _16357 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _16360 = _16352 <= 0.0;\n                bool _16361 = !_16360;\n                bool _16367;\n                if (_16361)\n                {\n                    _16367 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16367 = _16360;\n                }\n                float _16368;\n                if (_16367)\n                {\n                    _16368 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _16368 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _16352, 80.0));\n                }\n                bool _16395;\n                if (_16361)\n                {\n                    _16395 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16395 = _16360;\n                }\n                float _16396;\n                if (_16395)\n                {\n                    _16396 = fa_mesh_fs_params[8].y * _16352;\n                }\n                else\n                {\n                    _16396 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _16352, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _16421 = _16357 <= 0.0;\n                bool _16428;\n                if (!_16421)\n                {\n                    _16428 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16428 = _16421;\n                }\n                float _16429;\n                if (_16428)\n                {\n                    _16429 = fa_mesh_fs_params[8].y * _16357;\n                }\n                else\n                {\n                    _16429 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _16357, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _16456;\n                if (abs(_16347) < 0.001000000047497451305389404296875)\n                {\n                    _16456 = _16368;\n                }\n                else\n                {\n                    _16456 = (_16429 - _16396) / _16347;\n                }\n                tau += (_16278 * max(_16456, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_16266 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _16509 = 1.0 - fa_tr_blend;\n        result /= vec3(_16509);\n        _16638 *= _16509;\n    }\n    if (fa_mesh_fs_params[72].x > 0.0)\n    {\n        bool _16550;\n        if (_15563)\n        {\n            _16550 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _16550 = _15563;\n        }\n        vec4 _16551;\n        if (_16550)\n        {\n            _16551 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _16551 = fa_mesh_fs_params[0];\n        }\n        vec4 param_93 = fa_mesh_fs_params[72];\n        vec4 param_94 = fa_mesh_fs_params[73];\n        vec2 param_95 = (gl_FragCoord.xy - fa_mesh_fs_params[74].xy) * fa_mesh_fs_params[74].zw;\n        float param_96 = length(fa_world_pos - _16551.xyz);\n        vec4 _16571 = fa_fog_read(param_93, param_94, param_95, param_96);\n        result = (((result - fa_fog_behind) * _16571.w) + (_16571.xyz * clamp(1.0 - fa_fog_behind_k, 0.0, 1.0))) + fa_fog_behind;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_97 = result;\n        vec3 _16594 = fa_retro_depth(param_97);\n        result = _16594;\n    }\n    fa_frag_color = vec4(result, _16638);\n}\n\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1283",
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
            "inst_name": "_3094",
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
            "inst_name": "_10721",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 7) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _368;\n    if (h <= (-3))\n    {\n        _368 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _368 = h;\n    }\n    return _368;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _391 = fa_morph_header();\n    if (_391 < 0)\n    {\n        return;\n    }\n    int param = _391;\n    vec4 _400 = fa_pal_texel(param);\n    int _406 = min(int(_400.x), 64);\n    int _410 = int(_400.y);\n    int _415 = max(int(_400.z), 1);\n    int _419 = int(_400.w);\n    int _422 = _419 & 1;\n    int _423 = 1 + _422;\n    int _427 = _423 + ((_419 >> 1) & 1);\n    if (gl_VertexID >= _410)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _467;\n    for (int i = 0; i < _406; i++)\n    {\n        int param_1 = (_391 + 1) + (i >> 1);\n        vec4 _462 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _467 = _462.xy;\n        }\n        else\n        {\n            _467 = _462.zw;\n        }\n        int _485 = ((int(_467.x) * _410) + gl_VertexID) * _427;\n        int param_2 = _485;\n        int param_3 = _415;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _467.y);\n        if (shading)\n        {\n            if (_422 != 0)\n            {\n                int param_4 = _485 + 1;\n                int param_5 = _415;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _467.y);\n            }\n            if ((_419 & 2) != 0)\n            {\n                int param_6 = _485 + _423;\n                int param_7 = _415;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _467.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _544 = tangent;\n    vec3 _546 = _544.xyz + dt;\n    tangent.x = _546.x;\n    tangent.y = _546.y;\n    tangent.z = _546.z;\n    bool _560;\n    if (shading)\n    {\n        _560 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _560 = shading;\n    }\n    if (_560)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_419 & 2) != 0)\n        {\n            vec4 _576 = tangent;\n            vec4 _578 = tangent;\n            vec4 _583 = tangent;\n            vec3 _585 = _583.xyz * inversesqrt(max(dot(_576.xyz, _578.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _585.x;\n            tangent.y = _585.y;\n            tangent.z = _585.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _245 = cross(model[1].xyz, model[2].xyz);\n    float _249 = (dot(model[0].xyz, _245) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_245 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _249, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _249), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _112 = fa_mesh_vs_params[11].x > 0.0;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        vec2 _133 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        vec2 _149 = (floor(((_134.xy / vec2(_137)) * _133) + vec2(0.5)) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _161;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _617 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _793 = _617.uv;\n    VertexData param_6 = _617;\n    vertex(param_6);\n    _793 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _648 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _648;\n    vec4 param_7 = _648;\n    vec4 _651 = fa_retro_snap(param_7);\n    clip = _651;\n    vec2 param_8 = _793;\n    vec4 param_9 = _651;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_104",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1283",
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
            "inst_name": "_3094",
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
            "inst_name": "_10721",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1283",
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
            "inst_name": "_3094",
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
            "inst_name": "_10721",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 7) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _199 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_199 >> 16) & 255), float((_199 >> 8) & 255), float(_199 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _630;\n    if (h <= (-3))\n    {\n        _630 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _630 = h;\n    }\n    return _630;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _650 = fa_morph_header();\n    if (_650 < 0)\n    {\n        return;\n    }\n    int param = _650;\n    vec4 _659 = fa_pal_texel(param);\n    int _665 = min(int(_659.x), 64);\n    int _669 = int(_659.y);\n    int _674 = max(int(_659.z), 1);\n    int _678 = int(_659.w);\n    int _681 = _678 & 1;\n    int _682 = 1 + _681;\n    int _686 = _682 + ((_678 >> 1) & 1);\n    if (gl_VertexID >= _669)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _726;\n    for (int i = 0; i < _665; i++)\n    {\n        int param_1 = (_650 + 1) + (i >> 1);\n        vec4 _721 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _726 = _721.xy;\n        }\n        else\n        {\n            _726 = _721.zw;\n        }\n        int _744 = ((int(_726.x) * _669) + gl_VertexID) * _686;\n        int param_2 = _744;\n        int param_3 = _674;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _726.y);\n        if (shading)\n        {\n            if (_681 != 0)\n            {\n                int param_4 = _744 + 1;\n                int param_5 = _674;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _726.y);\n            }\n            if ((_678 & 2) != 0)\n            {\n                int param_6 = _744 + _682;\n                int param_7 = _674;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _726.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _803 = tangent;\n    vec3 _805 = _803.xyz + dt;\n    tangent.x = _805.x;\n    tangent.y = _805.y;\n    tangent.z = _805.z;\n    bool _819;\n    if (shading)\n    {\n        _819 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _819 = shading;\n    }\n    if (_819)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_678 & 2) != 0)\n        {\n            vec4 _835 = tangent;\n            vec4 _837 = tangent;\n            vec4 _842 = tangent;\n            vec3 _844 = _842.xyz * inversesqrt(max(dot(_835.xyz, _837.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _844.x;\n            tangent.y = _844.y;\n            tangent.z = _844.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _364 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _364) & 65535u);\n    return float((weights[i >> 1] >> _364) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _411 = int(fa_skin[1].x);\n    if (_411 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _428 = uintBitsToFloat(weights[i]);\n            int _441 = base + ((int(joints[i]) + ((_428 < 0.0) ? 256 : 0)) * 3);\n            float _444 = abs(_428);\n            int param = _441;\n            r0 += (fa_pal_texel(param) * _444);\n            int param_1 = _441 + 1;\n            r1 += (fa_pal_texel(param_1) * _444);\n            int param_2 = _441 + 2;\n            r2 += (fa_pal_texel(param_2) * _444);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _411)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _495 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_495 == 0.0)\n            {\n                break;\n            }\n            int _506 = base + (param_6 * 3);\n            total += _495;\n            int param_7 = _506;\n            r0 += (fa_pal_texel(param_7) * _495);\n            int param_8 = _506 + 1;\n            r1 += (fa_pal_texel(param_8) * _495);\n            int param_9 = _506 + 2;\n            r2 += (fa_pal_texel(param_9) * _495);\n        }\n        if ((_411 < 8) && (total > 0.0))\n        {\n            vec4 _544 = vec4(total);\n            r0 /= _544;\n            r1 /= _544;\n            r2 /= _544;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _260 = cross(model[1].xyz, model[2].xyz);\n    float _264 = (dot(model[0].xyz, _260) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_260 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _264, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _264), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _127 = fa_mesh_vs_params[11].x > 0.0;\n    bool _134;\n    if (_127)\n    {\n        _134 = p.w > 0.0;\n    }\n    else\n    {\n        _134 = _127;\n    }\n    if (_134)\n    {\n        vec2 _148 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _149 = p;\n        float _152 = p.w;\n        float _163 = p.w;\n        vec2 _164 = (floor(((_149.xy / vec2(_152)) * _148) + vec2(0.5)) / _148) * _163;\n        p.x = _164.x;\n        p.y = _164.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _176;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _176 = uv * p.w;\n    }\n    else\n    {\n        _176 = uv;\n    }\n    return _176;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _876 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1064 = _876.uv;\n    VertexData param_6 = _876;\n    vertex(param_6);\n    _1064 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _907 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _907;\n    vec4 param_7 = _907;\n    vec4 _910 = fa_retro_snap(param_7);\n    clip = _910;\n    vec2 param_8 = _1064;\n    vec4 param_9 = _910;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _947 = int(fa_inst_m0.w);\n    fa_anim_header = _947;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = _947;\n    mat4 _1027 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1027;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_120",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1283",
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
            "inst_name": "_3094",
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
            "inst_name": "_10721",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _167 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_167 >> 16) & 255), float((_167 >> 8) & 255), float(_167 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _233 = cross(model[1].xyz, model[2].xyz);\n    float _237 = (dot(model[0].xyz, _233) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_233 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _237, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _237), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _94 = fa_mesh_vs_params[11].x > 0.0;\n    bool _101;\n    if (_94)\n    {\n        _101 = p.w > 0.0;\n    }\n    else\n    {\n        _101 = _94;\n    }\n    if (_101)\n    {\n        vec2 _115 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _116 = p;\n        float _119 = p.w;\n        float _130 = p.w;\n        vec2 _131 = (floor(((_116.xy / vec2(_119)) * _115) + vec2(0.5)) / _115) * _130;\n        p.x = _131.x;\n        p.y = _131.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _143;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _143 = uv * p.w;\n    }\n    else\n    {\n        _143 = uv;\n    }\n    return _143;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _368;\n    if (has_prev)\n    {\n        _368 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _368 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _383 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _654 = _383.uv;\n    VertexData param_6 = _383;\n    vertex(param_6);\n    _654 = param_6.uv;\n    mat4 _391 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _398 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _417 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _398;\n    vec4 clip = _417;\n    vec4 param_7 = _417;\n    vec4 _423 = fa_retro_snap(param_7);\n    clip = _423;\n    vec2 param_8 = _654;\n    vec4 param_9 = _423;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_391 * _398).z;\n    fa_pre_r0 = vec3(_391[0].x, _391[1].x, _391[2].x);\n    fa_pre_r1 = vec3(_391[0].y, _391[1].y, _391[2].y);\n    fa_pre_r2 = vec3(_391[0].z, _391[1].z, _391[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_368)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _398).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_material[1];\nuniform vec4 fa_mesh_fs_params[75];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 8) in vec3 fa_pre_r0;\nlayout(location = 9) in vec3 fa_pre_r1;\nlayout(location = 10) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 7) in float fa_pre_depth;\nlayout(location = 11) in vec3 fa_vel_cur;\nlayout(location = 12) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_fog_behind;\nfloat fa_fog_behind_k;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _698;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _698 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _698 = uv;\n    }\n    return _698;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _230;\n    if (info.x < 0.0)\n    {\n        _230 = (-1.0) - info.x;\n    }\n    else\n    {\n        _230 = info.x;\n    }\n    int _242 = int(_230);\n    int param = _242 + (level >> 1);\n    vec4 _249 = fa_vt_texel(param);\n    vec2 _254;\n    if ((level & 1) == 0)\n    {\n        _254 = _249.xy;\n    }\n    else\n    {\n        _254 = _249.zw;\n    }\n    vec2 _273 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _276 = fract(uv);\n    vec2 _291 = min(floor((_276 * _273) * vec2(0.0078125)), ceil(_273 * vec2(0.0078125)) - vec2(1.0));\n    int _307 = (int(_254.x) + (int(_291.y) * int(_254.y))) + int(_291.x);\n    int param_1 = (_242 + 8) + (_307 >> 2);\n    vec4 _316 = fa_vt_texel(param_1);\n    int _320 = _307 & 3;\n    float _324;\n    if (_320 == 0)\n    {\n        _324 = _316.x;\n    }\n    else\n    {\n        float _332;\n        if (_320 == 1)\n        {\n            _332 = _316.y;\n        }\n        else\n        {\n            float _340;\n            if (_320 == 2)\n            {\n                _340 = _316.z;\n            }\n            else\n            {\n                _340 = _316.w;\n            }\n            _332 = _340;\n        }\n        _324 = _332;\n    }\n    float _354 = max(_324 - 1.0, 0.0);\n    float _359 = floor(_354 * 0.000244140625);\n    float _364 = _354 - (_359 * 4096.0);\n    float _369 = floor(_364 * 0.015625);\n    vec2 _385 = max(floor(info.yz * exp2(-_359)), vec2(1.0));\n    return vec4((((vec2(_364 - (_369 * 64.0), _369) * 136.0) + vec2(4.0)) + clamp((_276 * _385) - (min(floor(_291 * exp2(float(level) - _359)), ceil(_385 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _385 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _442 = dx * info.yz;\n    vec2 _447 = dy * info.yz;\n    float _451 = dot(_442, _442);\n    float _455 = dot(_447, _447);\n    float _477 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _488 = clamp((0.5 * log2(max(max(min(_451, _455), max(_451, _455) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _477);\n    float _491 = floor(_488);\n    weight = _488 - _491;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_491);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_491 + 1.0, _477));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _518 = dx * tap.zw;\n    vec2 _523 = dy * tap.zw;\n    float _531 = max(length(_518), length(_523)) * side;\n    float _535;\n    if (_531 > 4.0)\n    {\n        _535 = 4.0 / _531;\n    }\n    else\n    {\n        _535 = 1.0;\n    }\n    return vec4(_518 * _535, _523 * _535);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _577 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _583 = min(_577, vec2(128.0) - _577);\n    vec3 _598 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _608 = bvec3(min(_583.x, _583.y) < 2.0);\n    return vec4(vec3(_608.x ? vec3(0.0).x : _598.x, _608.y ? vec3(0.0).y : _598.y, _608.z ? vec3(0.0).z : _598.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _675 = fa_linear_to_srgb(param);\n        c = _675;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _683 = fa_srgb_to_linear(param_1);\n            c = _683;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _116;\n    if (i.front_facing)\n    {\n        _116 = i.world_normal;\n    }\n    else\n    {\n        _116 = -i.world_normal;\n    }\n    vec3 _140 = normalize(i.world_tangent.xyz - (_116 * dot(_116, i.world_tangent.xyz)));\n    vec3 _168 = normalize(((_140 * m.x) + ((cross(_116, _140) * i.world_tangent.w) * m.y)) + (_116 * m.z));\n    vec3 _171;\n    if (i.front_facing)\n    {\n        _171 = _168;\n    }\n    else\n    {\n        _171 = -_168;\n    }\n    return _171;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _724 = dFdx(i.uv);\n    vec2 _728 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _724;\n        vec2 param_3 = _728;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _724;\n        vec2 param_9 = _728;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _770 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _724;\n        vec2 param_13 = _728;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _781 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _770.xy, _770.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _781.xy, _781.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _840 = fa_tex_fix(param_21, param_22);\n    vec4 _1948 = base_t;\n    _1948.x = _840.x;\n    _1948.y = _840.y;\n    _1948.z = _840.z;\n    base_t = _1948;\n    vec4 _855 = (_1948 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1880 = i.world_normal;\n    vec2 _1903 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _877 = dFdx(i.uv);\n        vec2 _881 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _877;\n            vec2 param_26 = _881;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _877;\n            vec2 param_32 = _881;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _920 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _877;\n            vec2 param_36 = _881;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _931 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _920.xy, _920.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _931.xy, _931.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _990 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_990 * 2.0) - vec3(1.0);\n        bool _997 = fa_mesh_fs_params[58].w > 0.5;\n        bool _1004;\n        if (_997)\n        {\n            _1004 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _1004 = _997;\n        }\n        if (_1004)\n        {\n            _1903 = m.xy;\n        }\n        else\n        {\n            vec3 _1013 = m;\n            vec2 _1015 = _1013.xy * fa_mesh_fs_params[6].x;\n            vec3 _1957 = _1013;\n            _1957.x = _1015.x;\n            _1957.y = _1015.y;\n            m = _1957;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1957;\n            _1880 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _1029 = dFdx(i.uv);\n    vec2 _1033 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _1029;\n        vec2 param_51 = _1033;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _1029;\n        vec2 param_57 = _1033;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1072 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _1029;\n        vec2 param_61 = _1033;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1083 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1072.xy, _1072.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1083.xy, _1083.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1141 = fa_tex_fix(param_69, param_70);\n    vec4 _1961 = mrt;\n    _1961.x = _1141.x;\n    _1961.y = _1141.y;\n    _1961.z = _1141.z;\n    mrt = _1961;\n    vec2 _1167 = dFdx(i.uv);\n    vec2 _1171 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1167;\n        vec2 param_74 = _1171;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1167;\n        vec2 param_80 = _1171;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1210 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1167;\n        vec2 param_84 = _1171;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1221 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1210.xy, _1210.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1221.xy, _1221.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1281 = fa_tex_fix(param_92, param_93);\n    vec2 _1293 = dFdx(i.uv);\n    vec2 _1297 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1293;\n        vec2 param_97 = _1297;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1293;\n        vec2 param_103 = _1297;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1336 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1293;\n        vec2 param_107 = _1297;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1347 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1336.xy, _1336.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1347.xy, _1347.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1417 = fa_tex_fix(param_115, param_116);\n    float _1885 = fa_mesh_fs_params[20].x;\n    float _1886 = fa_mesh_fs_params[20].y;\n    float _1889 = fa_mesh_fs_params[20].z;\n    float _1888 = fa_mesh_fs_params[21].w;\n    float _1891 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1885 *= _1281.y;\n            _1886 *= _1281.z;\n            _1888 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1889 *= mrt.x;\n            _1891 *= mrt.w;\n        }\n    }\n    return Surface(_855.xyz, _855.w, _1880, clamp(fa_mesh_fs_params[5].x * _1141.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1141.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1281.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1417), _1885, _1886, fa_mesh_fs_params[21].xyz, _1888, _1889, fa_mesh_fs_params[20].w, _1891, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1903);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvoid main()\n{\n    fa_fog_behind = vec3(0.0);\n    fa_fog_behind_k = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1751 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1751 = -_1751;\n    }\n    vec2 param = fa_uv;\n    vec2 _1585 = fa_retro_uv(param);\n    bool _1593 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1601;\n    if (_1593)\n    {\n        _1601 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1601 = _1593;\n    }\n    vec4 _1602;\n    if (_1601)\n    {\n        _1602 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1602 = fa_mesh_fs_params[0];\n    }\n    vec3 _1615 = normalize(_1602.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1751, fa_world_tangent, _1585, fa_vertex_color, _1615, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1751, fa_world_tangent, _1585, fa_vertex_color, _1615, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1630 = normalize(param_3.normal);\n    vec3 _1645 = normalize(vec3(dot(fa_pre_r0, _1630), dot(fa_pre_r1, _1630), dot(fa_pre_r2, _1630)));\n    float _1657 = _1645.z;\n    vec2 e = _1645.xy / vec2((abs(_1645.x) + abs(_1645.y)) + abs(_1657));\n    if (_1657 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1700 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1707;\n    if (_1700)\n    {\n        _1707 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1707 = _1700;\n    }\n    if (_1707)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_194",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_693",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _206 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_206 >> 16) & 255), float((_206 >> 8) & 255), float(_206 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _393;\n    if (h <= (-3))\n    {\n        _393 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _393 = h;\n    }\n    return _393;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _416 = fa_morph_header();\n    if (_416 < 0)\n    {\n        return;\n    }\n    int param = _416;\n    vec4 _425 = fa_pal_texel(param);\n    int _431 = min(int(_425.x), 64);\n    int _435 = int(_425.y);\n    int _440 = max(int(_425.z), 1);\n    int _444 = int(_425.w);\n    int _447 = _444 & 1;\n    int _448 = 1 + _447;\n    int _452 = _448 + ((_444 >> 1) & 1);\n    if (gl_VertexID >= _435)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _492;\n    for (int i = 0; i < _431; i++)\n    {\n        int param_1 = (_416 + 1) + (i >> 1);\n        vec4 _487 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _492 = _487.xy;\n        }\n        else\n        {\n            _492 = _487.zw;\n        }\n        int _510 = ((int(_492.x) * _435) + gl_VertexID) * _452;\n        int param_2 = _510;\n        int param_3 = _440;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _492.y);\n        if (shading)\n        {\n            if (_447 != 0)\n            {\n                int param_4 = _510 + 1;\n                int param_5 = _440;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _492.y);\n            }\n            if ((_444 & 2) != 0)\n            {\n                int param_6 = _510 + _448;\n                int param_7 = _440;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _492.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _569 = tangent;\n    vec3 _571 = _569.xyz + dt;\n    tangent.x = _571.x;\n    tangent.y = _571.y;\n    tangent.z = _571.z;\n    bool _585;\n    if (shading)\n    {\n        _585 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _585 = shading;\n    }\n    if (_585)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_444 & 2) != 0)\n        {\n            vec4 _601 = tangent;\n            vec4 _603 = tangent;\n            vec4 _608 = tangent;\n            vec3 _610 = _608.xyz * inversesqrt(max(dot(_601.xyz, _603.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _610.x;\n            tangent.y = _610.y;\n            tangent.z = _610.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _272 = cross(model[1].xyz, model[2].xyz);\n    float _276 = (dot(model[0].xyz, _272) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_272 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _276, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _276), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _134 = fa_mesh_vs_params[11].x > 0.0;\n    bool _141;\n    if (_134)\n    {\n        _141 = p.w > 0.0;\n    }\n    else\n    {\n        _141 = _134;\n    }\n    if (_141)\n    {\n        vec2 _155 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _156 = p;\n        float _159 = p.w;\n        float _170 = p.w;\n        vec2 _171 = (floor(((_156.xy / vec2(_159)) * _155) + vec2(0.5)) / _155) * _170;\n        p.x = _171.x;\n        p.y = _171.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _183;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _183 = uv * p.w;\n    }\n    else\n    {\n        _183 = uv;\n    }\n    return _183;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _637 = fa_pal_texel(param);\n    int _642 = min(int(_637.x), 64);\n    int _646 = int(_637.y);\n    int _651 = max(int(_637.z), 1);\n    int _655 = int(_637.w);\n    int _663 = (1 + (_655 & 1)) + ((_655 >> 1) & 1);\n    if (gl_VertexID >= _646)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _694;\n    for (int i = 0; i < _642; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _689 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _694 = _689.xy;\n        }\n        else\n        {\n            _694 = _689.zw;\n        }\n        int param_2 = ((int(_694.x) * _646) + gl_VertexID) * _663;\n        int param_3 = _651;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _694.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _730 = int(fa_skin[0].z);\n    int hp = _730;\n    int _733;\n    if (_730 == (-2))\n    {\n        _733 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _733 = fa_morph_at(param);\n    }\n    hp = _733;\n    if (_733 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _849;\n    if (has_prev)\n    {\n        _849 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _849 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _864 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1157 = _864.uv;\n    VertexData param_6 = _864;\n    vertex(param_6);\n    _1157 = param_6.uv;\n    mat4 _872 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _879 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _898 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _879;\n    vec4 clip = _898;\n    vec4 param_7 = _898;\n    vec4 _904 = fa_retro_snap(param_7);\n    clip = _904;\n    vec2 param_8 = _1157;\n    vec4 param_9 = _904;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_872 * _879).z;\n    fa_pre_r0 = vec3(_872[0].x, _872[1].x, _872[2].x);\n    fa_pre_r1 = vec3(_872[0].y, _872[1].y, _872[2].y);\n    fa_pre_r2 = vec3(_872[0].z, _872[1].z, _872[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_849)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _879).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_127",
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
            "inst_name": "_407",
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
            "inst_name": "_845",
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
            "inst_name": "_194",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_693",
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
            "inst_name": "_194",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_693",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 13) in vec4 fa_prev_r0;\nlayout(location = 14) in vec4 fa_prev_r1;\nlayout(location = 15) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _229 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_229 >> 16) & 255), float((_229 >> 8) & 255), float(_229 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _879;\n    if (h <= (-3))\n    {\n        _879 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _879 = h;\n    }\n    return _879;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _899 = fa_morph_header();\n    if (_899 < 0)\n    {\n        return;\n    }\n    int param = _899;\n    vec4 _908 = fa_pal_texel(param);\n    int _914 = min(int(_908.x), 64);\n    int _918 = int(_908.y);\n    int _923 = max(int(_908.z), 1);\n    int _927 = int(_908.w);\n    int _930 = _927 & 1;\n    int _931 = 1 + _930;\n    int _935 = _931 + ((_927 >> 1) & 1);\n    if (gl_VertexID >= _918)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _975;\n    for (int i = 0; i < _914; i++)\n    {\n        int param_1 = (_899 + 1) + (i >> 1);\n        vec4 _970 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _975 = _970.xy;\n        }\n        else\n        {\n            _975 = _970.zw;\n        }\n        int _993 = ((int(_975.x) * _918) + gl_VertexID) * _935;\n        int param_2 = _993;\n        int param_3 = _923;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _975.y);\n        if (shading)\n        {\n            if (_930 != 0)\n            {\n                int param_4 = _993 + 1;\n                int param_5 = _923;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _975.y);\n            }\n            if ((_927 & 2) != 0)\n            {\n                int param_6 = _993 + _931;\n                int param_7 = _923;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _975.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1052 = tangent;\n    vec3 _1054 = _1052.xyz + dt;\n    tangent.x = _1054.x;\n    tangent.y = _1054.y;\n    tangent.z = _1054.z;\n    bool _1068;\n    if (shading)\n    {\n        _1068 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1068 = shading;\n    }\n    if (_1068)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_927 & 2) != 0)\n        {\n            vec4 _1084 = tangent;\n            vec4 _1086 = tangent;\n            vec4 _1091 = tangent;\n            vec3 _1093 = _1091.xyz * inversesqrt(max(dot(_1084.xyz, _1086.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1093.x;\n            tangent.y = _1093.y;\n            tangent.z = _1093.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _397 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _397) & 65535u);\n    return float((weights[i >> 1] >> _397) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _443 = int(fa_skin[1].x);\n    if (_443 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _460 = uintBitsToFloat(weights[i]);\n            int _473 = base + ((int(joints[i]) + ((_460 < 0.0) ? 256 : 0)) * 3);\n            float _476 = abs(_460);\n            int param = _473;\n            r0 += (fa_pal_texel(param) * _476);\n            int param_1 = _473 + 1;\n            r1 += (fa_pal_texel(param_1) * _476);\n            int param_2 = _473 + 2;\n            r2 += (fa_pal_texel(param_2) * _476);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _443)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _527 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_527 == 0.0)\n            {\n                break;\n            }\n            int _538 = base + (param_6 * 3);\n            total += _527;\n            int param_7 = _538;\n            r0 += (fa_pal_texel(param_7) * _527);\n            int param_8 = _538 + 1;\n            r1 += (fa_pal_texel(param_8) * _527);\n            int param_9 = _538 + 2;\n            r2 += (fa_pal_texel(param_9) * _527);\n        }\n        if ((_443 < 8) && (total > 0.0))\n        {\n            vec4 _576 = vec4(total);\n            r0 /= _576;\n            r1 /= _576;\n            r2 /= _576;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _295 = cross(model[1].xyz, model[2].xyz);\n    float _299 = (dot(model[0].xyz, _295) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_295 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _299, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _299), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _157 = fa_mesh_vs_params[11].x > 0.0;\n    bool _164;\n    if (_157)\n    {\n        _164 = p.w > 0.0;\n    }\n    else\n    {\n        _164 = _157;\n    }\n    if (_164)\n    {\n        vec2 _178 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _179 = p;\n        float _182 = p.w;\n        float _193 = p.w;\n        vec2 _194 = (floor(((_179.xy / vec2(_182)) * _178) + vec2(0.5)) / _178) * _193;\n        p.x = _194.x;\n        p.y = _194.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _206;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _206 = uv * p.w;\n    }\n    else\n    {\n        _206 = uv;\n    }\n    return _206;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _661 = int(fa_skin[1].x);\n    if (_661 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _678 = uintBitsToFloat(weights[i]);\n            int _690 = base + ((int(joints[i]) + ((_678 < 0.0) ? 256 : 0)) * 3);\n            float _693 = abs(_678);\n            int param = _690;\n            r0 += (fa_prev_pal_texel(param) * _693);\n            int param_1 = _690 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _693);\n            int param_2 = _690 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _693);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _661)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _744 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_744 == 0.0)\n            {\n                break;\n            }\n            int _755 = base + (param_6 * 3);\n            total += _744;\n            int param_7 = _755;\n            r0 += (fa_prev_pal_texel(param_7) * _744);\n            int param_8 = _755 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _744);\n            int param_9 = _755 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _744);\n        }\n        if ((_661 < 8) && (total > 0.0))\n        {\n            vec4 _793 = vec4(total);\n            r0 /= _793;\n            r1 /= _793;\n            r2 /= _793;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1120 = fa_pal_texel(param);\n    int _1125 = min(int(_1120.x), 64);\n    int _1129 = int(_1120.y);\n    int _1134 = max(int(_1120.z), 1);\n    int _1138 = int(_1120.w);\n    int _1146 = (1 + (_1138 & 1)) + ((_1138 >> 1) & 1);\n    if (gl_VertexID >= _1129)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1177;\n    for (int i = 0; i < _1125; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1172 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1177 = _1172.xy;\n        }\n        else\n        {\n            _1177 = _1172.zw;\n        }\n        int param_2 = ((int(_1177.x) * _1129) + gl_VertexID) * _1146;\n        int param_3 = _1134;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1177.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1213 = int(fa_skin[0].z);\n    int hp = _1213;\n    int _1216;\n    if (_1213 == (-2))\n    {\n        _1216 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1216 = fa_morph_at(param);\n    }\n    hp = _1216;\n    if (_1216 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1533 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1533) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1327;\n    if (has_prev)\n    {\n        _1327 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1327 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1342 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1659 = _1342.uv;\n    VertexData param_6 = _1342;\n    vertex(param_6);\n    _1659 = param_6.uv;\n    mat4 _1350 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1357 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _1376 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1357;\n    vec4 clip = _1376;\n    vec4 param_7 = _1376;\n    vec4 _1382 = fa_retro_snap(param_7);\n    clip = _1382;\n    vec2 param_8 = _1659;\n    vec4 param_9 = _1382;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_1350 * _1357).z;\n    fa_pre_r0 = vec3(_1350[0].x, _1350[1].x, _1350[2].x);\n    fa_pre_r1 = vec3(_1350[0].y, _1350[1].y, _1350[2].y);\n    fa_pre_r2 = vec3(_1350[0].z, _1350[1].z, _1350[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1327)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1357).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1542 = int(fa_inst_m0.w);\n    fa_anim_header = _1542;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = _1542;\n    mat4 _1618 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1618;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_151",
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
            "inst_name": "_431",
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
            "inst_name": "_1323",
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
            "inst_name": "_194",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_693",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _96 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_96 >> 16) & 255), float((_96 >> 8) & 255), float(_96 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _290;\n    if (h <= (-3))\n    {\n        _290 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _290 = h;\n    }\n    return _290;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _314 = fa_morph_header();\n    if (_314 < 0)\n    {\n        return;\n    }\n    int param = _314;\n    vec4 _323 = fa_pal_texel(param);\n    int _329 = min(int(_323.x), 64);\n    int _333 = int(_323.y);\n    int _338 = max(int(_323.z), 1);\n    int _342 = int(_323.w);\n    int _345 = _342 & 1;\n    int _346 = 1 + _345;\n    int _350 = _346 + ((_342 >> 1) & 1);\n    if (gl_VertexID >= _333)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _390;\n    for (int i = 0; i < _329; i++)\n    {\n        int param_1 = (_314 + 1) + (i >> 1);\n        vec4 _385 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _390 = _385.xy;\n        }\n        else\n        {\n            _390 = _385.zw;\n        }\n        int _408 = ((int(_390.x) * _333) + gl_VertexID) * _350;\n        int param_2 = _408;\n        int param_3 = _338;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _390.y);\n        if (shading)\n        {\n            if (_345 != 0)\n            {\n                int param_4 = _408 + 1;\n                int param_5 = _338;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _390.y);\n            }\n            if ((_342 & 2) != 0)\n            {\n                int param_6 = _408 + _346;\n                int param_7 = _338;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _390.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _467 = tangent;\n    vec3 _469 = _467.xyz + dt;\n    tangent.x = _469.x;\n    tangent.y = _469.y;\n    tangent.z = _469.z;\n    bool _483;\n    if (shading)\n    {\n        _483 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _483 = shading;\n    }\n    if (_483)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_342 & 2) != 0)\n        {\n            vec4 _499 = tangent;\n            vec4 _501 = tangent;\n            vec4 _506 = tangent;\n            vec3 _508 = _506.xyz * inversesqrt(max(dot(_499.xyz, _501.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _508.x;\n            tangent.y = _508.y;\n            tangent.z = _508.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _160 = cross(model[1].xyz, model[2].xyz);\n    float _165 = (dot(model[0].xyz, _160) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_160 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _165, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _165), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "inst_name": "_218",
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
            "inst_name": "_304",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nfloat raise;\nvec4 tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _286 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _286) & 65535u);\n    return float((weights[i >> 1] >> _286) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _334 = int(fa_skin[1].x);\n    if (_334 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _351 = uintBitsToFloat(weights[i]);\n            int _364 = base + ((int(joints[i]) + ((_351 < 0.0) ? 256 : 0)) * 3);\n            float _367 = abs(_351);\n            int param = _364;\n            r0 += (fa_pal_texel(param) * _367);\n            int param_1 = _364 + 1;\n            r1 += (fa_pal_texel(param_1) * _367);\n            int param_2 = _364 + 2;\n            r2 += (fa_pal_texel(param_2) * _367);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _334)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _418 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_418 == 0.0)\n            {\n                break;\n            }\n            int _429 = base + (param_6 * 3);\n            total += _418;\n            int param_7 = _429;\n            r0 += (fa_pal_texel(param_7) * _418);\n            int param_8 = _429 + 1;\n            r1 += (fa_pal_texel(param_8) * _418);\n            int param_9 = _429 + 2;\n            r2 += (fa_pal_texel(param_9) * _418);\n        }\n        if ((_334 < 8) && (total > 0.0))\n        {\n            vec4 _467 = vec4(total);\n            r0 /= _467;\n            r1 /= _467;\n            r2 /= _467;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _112 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_112 >> 16) & 255), float((_112 >> 8) & 255), float(_112 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _553;\n    if (h <= (-3))\n    {\n        _553 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _553 = h;\n    }\n    return _553;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _573 = fa_morph_header();\n    if (_573 < 0)\n    {\n        return;\n    }\n    int param = _573;\n    vec4 _582 = fa_pal_texel(param);\n    int _588 = min(int(_582.x), 64);\n    int _592 = int(_582.y);\n    int _597 = max(int(_582.z), 1);\n    int _601 = int(_582.w);\n    int _604 = _601 & 1;\n    int _605 = 1 + _604;\n    int _609 = _605 + ((_601 >> 1) & 1);\n    if (gl_VertexID >= _592)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _649;\n    for (int i = 0; i < _588; i++)\n    {\n        int param_1 = (_573 + 1) + (i >> 1);\n        vec4 _644 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _649 = _644.xy;\n        }\n        else\n        {\n            _649 = _644.zw;\n        }\n        int _667 = ((int(_649.x) * _592) + gl_VertexID) * _609;\n        int param_2 = _667;\n        int param_3 = _597;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _649.y);\n        if (shading)\n        {\n            if (_604 != 0)\n            {\n                int param_4 = _667 + 1;\n                int param_5 = _597;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _649.y);\n            }\n            if ((_601 & 2) != 0)\n            {\n                int param_6 = _667 + _605;\n                int param_7 = _597;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _649.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _726 = tangent;\n    vec3 _728 = _726.xyz + dt;\n    tangent.x = _728.x;\n    tangent.y = _728.y;\n    tangent.z = _728.z;\n    bool _742;\n    if (shading)\n    {\n        _742 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _742 = shading;\n    }\n    if (_742)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_601 & 2) != 0)\n        {\n            vec4 _758 = tangent;\n            vec4 _760 = tangent;\n            vec4 _765 = tangent;\n            vec3 _767 = _765.xyz * inversesqrt(max(dot(_758.xyz, _760.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _767.x;\n            tangent.y = _767.y;\n            tangent.z = _767.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _175 = cross(model[1].xyz, model[2].xyz);\n    float _180 = (dot(model[0].xyz, _175) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_175 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _180, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _180), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _804 = int(fa_inst_m0.w);\n    fa_anim_header = _804;\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = _804;\n    mat4 _864 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _864;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_12.world_pos, 1.0);\n}\n\n",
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
            "inst_name": "_233",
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
            "inst_name": "_320",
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
