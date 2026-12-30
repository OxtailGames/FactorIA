{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "74b704ddbeb63853ac3224e75c0ab9a9389d4f8bed5f45ef2fbf21789120c303",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _7070[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 7) in vec3 fa_lm;\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _10755;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _10755 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10755 = uv;\n    }\n    return _10755;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1934 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1941;\n    if (!_1934)\n    {\n        _1941 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1941 = _1934;\n    }\n    bool _1949;\n    if (!_1941)\n    {\n        _1949 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1949 = _1941;\n    }\n    bool _1956;\n    if (!_1949)\n    {\n        _1956 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1956 = _1949;\n    }\n    bool _1963;\n    if (!_1956)\n    {\n        _1963 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1963 = _1956;\n    }\n    if (_1963)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1973 = vec4(world_pos, 1.0);\n    float _1979 = dot(fa_mesh_fs_params[16], _1973);\n    if (!(_1979 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _2001 = vec2(dot(fa_mesh_fs_params[14], _1973), dot(fa_mesh_fs_params[15], _1973)) / vec2(_1979);\n    int _2005 = int(fa_mesh_fs_params[18].x);\n    int _2009 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _2009) + clamp(int(floor(((_2001.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _2009 - 1)) * _2005)) + clamp(int(floor(((_2001.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _2005 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2085 = fa_cluster_texel(param);\n    return ivec2(int(_2085.x), int(_2085.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _9052 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _9055 = fwidth(_9052);\n    bool _9058 = fa_mesh_fs_params[25].y > 0.5;\n    bool _9065;\n    if (!_9058)\n    {\n        _9065 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _9065 = _9058;\n    }\n    if (_9065)\n    {\n        fa_rt_slope = min(1.5 * _9055, 0.100000001490116119384765625 * _9052);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _9080 = fa_cluster_lookup(param);\n    fa_cl_slot = _9080.x;\n    fa_cl_local = _9080.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _10325;\n    if (info.x < 0.0)\n    {\n        _10325 = (-1.0) - info.x;\n    }\n    else\n    {\n        _10325 = info.x;\n    }\n    int _10336 = int(_10325);\n    int param = _10336 + (level >> 1);\n    vec4 _10343 = fa_vt_texel(param);\n    vec2 _10348;\n    if ((level & 1) == 0)\n    {\n        _10348 = _10343.xy;\n    }\n    else\n    {\n        _10348 = _10343.zw;\n    }\n    vec2 _10366 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _10369 = fract(uv);\n    vec2 _10383 = min(floor((_10369 * _10366) * vec2(0.0078125)), ceil(_10366 * vec2(0.0078125)) - vec2(1.0));\n    int _10399 = (int(_10348.x) + (int(_10383.y) * int(_10348.y))) + int(_10383.x);\n    int param_1 = (_10336 + 8) + (_10399 >> 2);\n    vec4 _10407 = fa_vt_texel(param_1);\n    int _10410 = _10399 & 3;\n    float _10414;\n    if (_10410 == 0)\n    {\n        _10414 = _10407.x;\n    }\n    else\n    {\n        float _10422;\n        if (_10410 == 1)\n        {\n            _10422 = _10407.y;\n        }\n        else\n        {\n            float _10430;\n            if (_10410 == 2)\n            {\n                _10430 = _10407.z;\n            }\n            else\n            {\n                _10430 = _10407.w;\n            }\n            _10422 = _10430;\n        }\n        _10414 = _10422;\n    }\n    float _10444 = max(_10414 - 1.0, 0.0);\n    float _10449 = floor(_10444 * 0.000244140625);\n    float _10454 = _10444 - (_10449 * 4096.0);\n    float _10458 = floor(_10454 * 0.015625);\n    vec2 _10474 = max(floor(info.yz * exp2(-_10449)), vec2(1.0));\n    return vec4((((vec2(_10454 - (_10458 * 64.0), _10458) * 136.0) + vec2(4.0)) + clamp((_10369 * _10474) - (min(floor(_10383 * exp2(float(level) - _10449)), ceil(_10474 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _10474 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _10527 = dx * info.yz;\n    vec2 _10532 = dy * info.yz;\n    float _10536 = dot(_10527, _10527);\n    float _10540 = dot(_10532, _10532);\n    float _10561 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10570 = clamp((0.5 * log2(max(max(min(_10536, _10540), max(_10536, _10540) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _10561);\n    float _10573 = floor(_10570);\n    weight = _10570 - _10573;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_10573);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_10573 + 1.0, _10561));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _10600 = dx * tap.zw;\n    vec2 _10605 = dy * tap.zw;\n    float _10613 = max(length(_10600), length(_10605)) * side;\n    float _10617;\n    if (_10613 > 4.0)\n    {\n        _10617 = 4.0 / _10613;\n    }\n    else\n    {\n        _10617 = 1.0;\n    }\n    return vec4(_10600 * _10617, _10605 * _10617);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _10659 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _10665 = min(_10659, vec2(128.0) - _10659);\n    vec3 _10678 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _10686 = bvec3(min(_10665.x, _10665.y) < 2.0);\n    return vec4(vec3(_10686.x ? vec3(0.0).x : _10678.x, _10686.y ? vec3(0.0).y : _10678.y, _10686.z ? vec3(0.0).z : _10678.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _10739 = fa_linear_to_srgb(param);\n        c = _10739;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _10747 = fa_srgb_to_linear(param_1);\n            c = _10747;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _783;\n    if (i.front_facing)\n    {\n        _783 = i.world_normal;\n    }\n    else\n    {\n        _783 = -i.world_normal;\n    }\n    vec3 _807 = normalize(i.world_tangent.xyz - (_783 * dot(_783, i.world_tangent.xyz)));\n    vec3 _834 = normalize(((_807 * m.x) + ((cross(_783, _807) * i.world_tangent.w) * m.y)) + (_783 * m.z));\n    vec3 _837;\n    if (i.front_facing)\n    {\n        _837 = _834;\n    }\n    else\n    {\n        _837 = -_834;\n    }\n    return _837;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _10884 = dFdx(i.uv);\n    vec2 _10888 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _10884;\n        vec2 param_3 = _10888;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _10884;\n        vec2 param_9 = _10888;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _10928 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _10884;\n        vec2 param_13 = _10888;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _10939 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _10928.xy, _10928.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _10939.xy, _10939.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _10998 = fa_tex_fix(param_21, param_22);\n    vec4 _17012 = base_t;\n    _17012.x = _10998.x;\n    _17012.y = _10998.y;\n    _17012.z = _10998.z;\n    base_t = _17012;\n    vec4 _11012 = (_17012 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _16661 = i.world_normal;\n    vec2 _16684 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _11032 = dFdx(i.uv);\n        vec2 _11036 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _11032;\n            vec2 param_26 = _11036;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _11032;\n            vec2 param_32 = _11036;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _11075 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _11032;\n            vec2 param_36 = _11036;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _11086 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _11075.xy, _11075.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _11086.xy, _11086.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _11145 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_11145 * 2.0) - vec3(1.0);\n        bool _11152 = fa_mesh_fs_params[58].w > 0.5;\n        bool _11159;\n        if (_11152)\n        {\n            _11159 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _11159 = _11152;\n        }\n        if (_11159)\n        {\n            _16684 = m.xy;\n        }\n        else\n        {\n            vec3 _11168 = m;\n            vec2 _11170 = _11168.xy * fa_mesh_fs_params[6].x;\n            vec3 _17021 = _11168;\n            _17021.x = _11170.x;\n            _17021.y = _11170.y;\n            m = _17021;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _17021;\n            _16661 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _11184 = dFdx(i.uv);\n    vec2 _11188 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _11184;\n        vec2 param_51 = _11188;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _11184;\n        vec2 param_57 = _11188;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _11227 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _11184;\n        vec2 param_61 = _11188;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _11238 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _11227.xy, _11227.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _11238.xy, _11238.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _11296 = fa_tex_fix(param_69, param_70);\n    vec4 _17025 = mrt;\n    _17025.x = _11296.x;\n    _17025.y = _11296.y;\n    _17025.z = _11296.z;\n    mrt = _17025;\n    vec2 _11320 = dFdx(i.uv);\n    vec2 _11324 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _11320;\n        vec2 param_74 = _11324;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _11320;\n        vec2 param_80 = _11324;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _11363 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _11320;\n        vec2 param_84 = _11324;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _11374 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _11363.xy, _11363.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _11374.xy, _11374.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _11433 = fa_tex_fix(param_92, param_93);\n    vec2 _11445 = dFdx(i.uv);\n    vec2 _11449 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _11445;\n        vec2 param_97 = _11449;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _11445;\n        vec2 param_103 = _11449;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _11488 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _11445;\n        vec2 param_107 = _11449;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _11499 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _11488.xy, _11488.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _11499.xy, _11499.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _11569 = fa_tex_fix(param_115, param_116);\n    float _16666 = fa_mesh_fs_params[20].x;\n    float _16667 = fa_mesh_fs_params[20].y;\n    float _16670 = fa_mesh_fs_params[20].z;\n    float _16669 = fa_mesh_fs_params[21].w;\n    float _16672 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _16666 *= _11433.y;\n            _16667 *= _11433.z;\n            _16669 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _16670 *= mrt.x;\n            _16672 *= mrt.w;\n        }\n    }\n    return Surface(_11012.xyz, _11012.w, _16661, clamp(fa_mesh_fs_params[5].x * _11296.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _11296.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_11433.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _11569), _16666, _16667, fa_mesh_fs_params[21].xyz, _16669, _16670, fa_mesh_fs_params[20].w, _16672, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _16684);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    vec4 _14463 = fa_light_texel(param);\n    vec2 _14468;\n    if ((level & 1) == 0)\n    {\n        _14468 = _14463.xy;\n    }\n    else\n    {\n        _14468 = _14463.zw;\n    }\n    vec2 _14486 = max(floor(g0.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _14500 = min(floor((uv * _14486) * vec2(0.0078125)), ceil(_14486 * vec2(0.0078125)) - vec2(1.0));\n    int _14516 = (int(_14468.x) + (int(_14500.y) * int(_14468.y))) + int(_14500.x);\n    int param_1 = (base_levels + 8) + (_14516 >> 2);\n    vec4 _14524 = fa_light_texel(param_1);\n    int _14527 = _14516 & 3;\n    float _14531;\n    if (_14527 == 0)\n    {\n        _14531 = _14524.x;\n    }\n    else\n    {\n        float _14539;\n        if (_14527 == 1)\n        {\n            _14539 = _14524.y;\n        }\n        else\n        {\n            float _14547;\n            if (_14527 == 2)\n            {\n                _14547 = _14524.z;\n            }\n            else\n            {\n                _14547 = _14524.w;\n            }\n            _14539 = _14547;\n        }\n        _14531 = _14539;\n    }\n    float _14561 = max(_14531 - 1.0, 0.0);\n    float _14565 = floor(_14561 * 0.000244140625);\n    float _14570 = _14561 - (_14565 * 4096.0);\n    float _14574 = floor(_14570 * 0.015625);\n    vec2 _14590 = max(floor(g0.yz * exp2(-_14565)), vec2(1.0));\n    return vec4(((vec2(_14570 - (_14574 * 64.0), _14574) * 136.0) + vec2(4.0)) + clamp((uv * _14590) - (min(floor(_14500 * exp2(float(level) - _14565)), ceil(_14590 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.0), vec2(131.0)), _14590);\n}\n\nvoid fa_ground_blend(vec3 world, inout Surface s)\n{\n    int _14637 = int(fa_mesh_fs_params[56].w + 0.5);\n    int param = _14637 - 1;\n    vec4 _14642 = fa_light_texel(param);\n    int param_1 = _14637;\n    vec4 _14647 = fa_light_texel(param_1);\n    int param_2 = _14637 + 1;\n    vec4 _14652 = fa_light_texel(param_2);\n    int param_3 = _14637 + 2;\n    vec4 _14657 = fa_light_texel(param_3);\n    int param_4 = _14637 + 3;\n    vec4 _14662 = fa_light_texel(param_4);\n    int param_5 = _14637 + 4;\n    vec4 _14667 = fa_light_texel(param_5);\n    vec4 _14673 = vec4(world, 1.0);\n    float _14680 = dot(_14647, _14673);\n    vec3 _14687 = dFdx(world);\n    vec3 _14690 = dFdy(world);\n    vec2 _14695 = _14662.xy;\n    vec2 _14698 = (vec3(dot(_14642, _14673), _14680, dot(_14652, _14673)).xz * _14695) + vec2(0.5);\n    bool _14702 = any(lessThan(_14698, vec2(0.0)));\n    bool _14709;\n    if (!_14702)\n    {\n        _14709 = any(greaterThan(_14698, vec2(1.0)));\n    }\n    else\n    {\n        _14709 = _14702;\n    }\n    if (_14709)\n    {\n        return;\n    }\n    vec3 _14715 = _14642.xyz;\n    vec3 _14719 = _14652.xyz;\n    vec2 _14727 = _14657.yz;\n    vec2 _14728 = (vec2(dot(_14715, _14687), dot(_14719, _14687)) * _14695) * _14727;\n    vec2 _14744 = (vec2(dot(_14715, _14690), dot(_14719, _14690)) * _14695) * _14727;\n    float _14748 = dot(_14728, _14728);\n    float _14752 = dot(_14744, _14744);\n    vec4 param_6 = _14657;\n    int param_7 = int(_14657.x + 0.5);\n    vec2 param_8 = _14698;\n    int param_9 = int(clamp((0.5 * log2(max(max(min(_14748, _14752), max(_14748, _14752) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _14662.z - 1.0));\n    vec4 _14785 = fa_ground_page(param_6, param_7, param_8, param_9);\n    vec2 _14790 = _14785.xy - vec2(0.5);\n    vec2 _14793 = floor(_14790);\n    ivec2 _14794 = ivec2(_14793);\n    vec2 _14805 = _14790 - _14793;\n    vec4 _14812 = texelFetch(fa_emissive_tex_fa_smp, _14794, 0);\n    vec4 _14820 = texelFetch(fa_emissive_tex_fa_smp, _14794 + ivec2(1, 0), 0);\n    vec4 _14828 = texelFetch(fa_emissive_tex_fa_smp, _14794 + ivec2(0, 1), 0);\n    vec4 _14836 = texelFetch(fa_emissive_tex_fa_smp, _14794 + ivec2(1), 0);\n    ivec2 _14843 = _14794 + ivec2(int(_14657.w + 0.5), 0);\n    vec4 _14845 = texelFetch(fa_emissive_tex_fa_smp, _14843, 0);\n    vec4 _14855 = texelFetch(fa_emissive_tex_fa_smp, _14843 + ivec2(1, 0), 0);\n    vec4 _14865 = texelFetch(fa_emissive_tex_fa_smp, _14843 + ivec2(0, 1), 0);\n    vec4 _14875 = texelFetch(fa_emissive_tex_fa_smp, _14843 + ivec2(1), 0);\n    float _14886 = ((_14812.w * 65280.0) + (_14845.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _14895 = ((_14820.w * 65280.0) + (_14855.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _14904 = ((_14828.w * 65280.0) + (_14865.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _14913 = ((_14836.w * 65280.0) + (_14875.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _14920 = _14805.x;\n    float _14928 = _14805.y;\n    float _14931 = _14667.y;\n    float _14946 = 1.0 - smoothstep(0.0, fa_mesh_fs_params[60].w, (_14680 - (_14667.x + (mix(mix(_14886, _14895, _14920), mix(_14904, _14913, _14920), _14928) * _14931))) * _14667.z);\n    if (_14946 <= 0.0)\n    {\n        return;\n    }\n    vec4 _14957 = vec4(_14920);\n    vec4 _14967 = vec4(_14928);\n    vec4 _14968 = mix(mix(_14812, _14820, _14957), mix(_14828, _14836, _14957), _14967);\n    vec4 _14985 = mix(mix(_14845, _14855, _14957), mix(_14865, _14875, _14957), _14967);\n    vec2 _14995 = vec2(1.0) / max(_14695 * _14785.zw, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _15033 = (_14985.xy * 2.0) - vec2(1.0);\n    vec3 _15053 = (normalize(vec3(-((mix(_14895 - _14886, _14913 - _14904, _14928) * _14931) / _14995.x), 1.0, -((mix(_14904 - _14886, _14913 - _14895, _14920) * _14931) / _14995.y))) * sqrt(max(1.0 - dot(_15033, _15033), 0.0))) + vec3(_15033.x, 0.0, _15033.y);\n    vec3 _15078;\n    if (_14662.w > 0.5)\n    {\n        vec3 param_10 = _14968.xyz;\n        float param_11 = 1.0;\n        vec3 _15085 = fa_tex_fix(param_10, param_11);\n        _15078 = _15085;\n    }\n    else\n    {\n        _15078 = _14968.xyz;\n    }\n    vec3 _15091 = vec3(_14946);\n    s.albedo = mix(s.albedo, _15078, _15091);\n    s.normal = normalize(mix(s.normal, normalize(((_14715 * _15053.x) + (_14647.xyz * _15053.y)) + (_14719 * _15053.z)), _15091));\n    s.roughness = mix(s.roughness, _14985.z, _14946);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2165 = rect.zw - rect.xy;\n    vec2 _2169 = _2165 * atlas;\n    vec2 _2173 = ddx * _2169;\n    vec2 _2177 = ddy * _2169;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2165), clamp(0.5 * log2(max(max(dot(_2173, _2173), dot(_2177, _2177)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2210 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2217;\n    if (!_2210)\n    {\n        _2217 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2217 = _2210;\n    }\n    if (_2217)\n    {\n        return;\n    }\n    vec3 _2223 = dFdx(world_pos);\n    vec3 _2226 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2230 = fa_cluster_texel(param);\n    int _2234 = int(_2230.w);\n    if (_2234 < 1)\n    {\n        return;\n    }\n    int _2244 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2244;\n    vec4 _2248 = fa_light_texel(param_1);\n    vec2 _2251 = _2248.yz;\n    int _2255 = int(_2248.w);\n    int param_2 = _2244 + 1;\n    vec4 _2260 = fa_light_texel(param_2);\n    float _2261 = _2260.x;\n    int _2267 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2271 = int(_2230.z);\n    vec3 _2536;\n    for (int k = 0; k < _2234; k++)\n    {\n        int _2284 = _2271 + k;\n        int param_3 = _2255 + (_2284 >> 2);\n        int _2301 = (_2244 + 2) + (int(fa_light_texel(param_3)[_2284 & 3]) * 7);\n        int param_4 = _2301 + 6;\n        vec4 _2306 = fa_light_texel(param_4);\n        if (((int(_2306.w + 0.5) >> _2267) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2301;\n        vec4 _2321 = fa_light_texel(param_5);\n        int param_6 = _2301 + 1;\n        vec4 _2326 = fa_light_texel(param_6);\n        int param_7 = _2301 + 2;\n        vec4 _2331 = fa_light_texel(param_7);\n        vec3 _2334 = _2321.xyz;\n        float _2339 = dot(_2334, world_pos) + _2321.w;\n        vec3 _2341 = _2326.xyz;\n        float _2346 = dot(_2341, world_pos) + _2326.w;\n        vec3 _2348 = _2331.xyz;\n        float _2353 = dot(_2348, world_pos) + _2331.w;\n        bool _2358 = abs(_2339) > 0.5;\n        bool _2366;\n        if (!_2358)\n        {\n            _2366 = abs(_2346) > 0.5;\n        }\n        else\n        {\n            _2366 = _2358;\n        }\n        bool _2374;\n        if (!_2366)\n        {\n            _2374 = abs(_2353) > 0.5;\n        }\n        else\n        {\n            _2374 = _2366;\n        }\n        if (_2374)\n        {\n            continue;\n        }\n        float _2389 = clamp(dot(geo_normal, normalize(_2348)) * _2306.z, 0.0, 1.0);\n        if (_2389 <= 0.0)\n        {\n            continue;\n        }\n        float _2409 = (clamp((0.5 - abs(_2353)) * 10.0, 0.0, 1.0) * _2389) * _2306.x;\n        vec2 _2417 = vec2(_2339 + 0.5, 0.5 - _2346);\n        vec2 _2427 = vec2(dot(_2334, _2223), dot(_2341, _2223));\n        vec2 _2437 = vec2(dot(_2334, _2226), dot(_2341, _2226));\n        int param_8 = _2301 + 5;\n        vec4 _2442 = fa_light_texel(param_8);\n        int param_9 = _2301 + 3;\n        vec4 _2447 = fa_light_texel(param_9);\n        int param_10 = _2301 + 4;\n        vec4 _2452 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2442.xyz;\n        bool _2462 = _2447.z > _2447.x;\n        if (_2462)\n        {\n            vec4 param_11 = _2447;\n            vec2 param_12 = _2417;\n            vec2 param_13 = _2251;\n            vec2 param_14 = _2427;\n            vec2 param_15 = _2437;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2261 > 0.5) && (_2261 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2488 = fa_dc_to_linear(param_16);\n                vec4 _16762 = tx;\n                _16762.x = _2488.x;\n                _16762.y = _2488.y;\n                _16762.z = _2488.z;\n                tx = _16762;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2409 * tex_a) * _2442.w, 0.0, 1.0)));\n        if (_2452.z > _2452.x)\n        {\n            vec4 param_17 = _2452;\n            vec2 param_18 = _2417;\n            vec2 param_19 = _2251;\n            vec2 param_20 = _2427;\n            vec2 param_21 = _2437;\n            vec4 _2532 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2261 > 1.5)\n            {\n                vec3 param_22 = _2532.xyz;\n                vec3 _2542 = fa_dc_to_srgb(param_22);\n                _2536 = _2542;\n            }\n            else\n            {\n                _2536 = _2532.xyz;\n            }\n            vec3 _2551 = (_2536 * 2.0) - vec3(1.0);\n            vec2 _2556 = _2551.xy * _2306.y;\n            vec3 _2578 = (normalize(_2334) * _2556.x) + (normalize(_2341) * _2556.y);\n            vec3 _2581 = normalize(normal);\n            normal = normalize(mix(_2581, normalize((_2581 * max(_2551.z, 0.0500000007450580596923828125)) + (_2578 - (_2581 * dot(_2581, _2578)))), vec3(clamp(_2409 * (_2462 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _11898 = ix < org.x;\n    bool _11907;\n    if (!_11898)\n    {\n        _11907 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11907 = _11898;\n    }\n    bool _11915;\n    if (!_11907)\n    {\n        _11915 = iz < org.y;\n    }\n    else\n    {\n        _11915 = _11907;\n    }\n    bool _11924;\n    if (!_11915)\n    {\n        _11924 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11924 = _11915;\n    }\n    if (_11924)\n    {\n        return 0.0;\n    }\n    int _11934 = ((ix & 31) * 32) + (iz & 31);\n    int _11939 = base + (_11934 >> 2);\n    vec4 _11950 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_11939 & 1023, _11939 >> 10), 0);\n    int _11953 = _11934 & 3;\n    float _11957;\n    if (_11953 == 0)\n    {\n        _11957 = _11950.x;\n    }\n    else\n    {\n        float _11965;\n        if (_11953 == 1)\n        {\n            _11965 = _11950.y;\n        }\n        else\n        {\n            float _11973;\n            if (_11953 == 2)\n            {\n                _11973 = _11950.z;\n            }\n            else\n            {\n                _11973 = _11950.w;\n            }\n            _11965 = _11973;\n        }\n        _11957 = _11965;\n    }\n    return float(y < (_11957 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _12003 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _12008 = _12003.xz - vec2(0.5);\n    vec2 _12011 = floor(_12008);\n    vec2 _12015 = _12008 - _12011;\n    int _12019 = int(_12011.x);\n    int _12023 = int(_12011.y);\n    int _12027 = int(fa_mesh_fs_params[68].x);\n    ivec2 _12035 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _12019;\n    int param_1 = _12023;\n    float _12043 = _12003.y;\n    float param_2 = _12043;\n    int param_3 = _12027;\n    ivec2 param_4 = _12035;\n    int _12051 = _12019 + 1;\n    int param_5 = _12051;\n    int param_6 = _12023;\n    float param_7 = _12043;\n    int param_8 = _12027;\n    ivec2 param_9 = _12035;\n    int _12065 = _12023 + 1;\n    int param_10 = _12019;\n    int param_11 = _12065;\n    float param_12 = _12043;\n    int param_13 = _12027;\n    ivec2 param_14 = _12035;\n    int param_15 = _12051;\n    int param_16 = _12065;\n    float param_17 = _12043;\n    int param_18 = _12027;\n    ivec2 param_19 = _12035;\n    float _12095 = _12015.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _12095), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _12095), _12015.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _11685 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _11695 = _11685 + vec3(dot(_11685, _11685.yzx + vec3(33.3300018310546875)));\n    return fract((_11695.x + _11695.y) * _11695.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _11709 = floor(p);\n    vec2 _11712 = fract(p);\n    vec2 _11720 = (_11712 * _11712) * (vec2(3.0) - (_11712 * 2.0));\n    vec2 _11725 = mod(_11709, vec2(period));\n    vec2 _11732 = mod(_11709 + vec2(1.0), vec2(period));\n    vec2 param = _11725;\n    vec2 param_1 = vec2(_11732.x, _11725.y);\n    float _11744 = _11720.x;\n    vec2 param_2 = vec2(_11725.x, _11732.y);\n    vec2 param_3 = _11732;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _11744), mix(fa_hash21(param_2), fa_hash21(param_3), _11744), _11720.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _11787 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_11787 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _11795 = xz * 3.0;\n    vec2 _11801 = mod(floor(_11795), vec2(3840.0));\n    vec2 param = _11801 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _11819 = fract(_11795) - vec2(0.5);\n    vec2 param_1 = _11801 + vec2(3.0);\n    vec2 param_2 = _11801 + vec2(29.0);\n    vec2 _11837 = _11819 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _11801 + vec2(17.0);\n    float _11849 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _11852 = length(_11837);\n    float _11857 = _11852 - (_11849 * 0.3499999940395355224609375);\n    return (_11837 / vec2(max(_11852, 9.9999997473787516355514526367188e-05))) * ((sin(_11857 * 70.0) * (((1.0 - _11849) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_11857)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_11819.x), abs(_11819.y))))) * _11787);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _12111 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _12111;\n    float _12115 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _12115;\n    float _12119 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _12119;\n    if (((_12111 <= 0.0) && (_12115 <= 0.0)) && (_12119 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _12137 = 1.0 - fa_shelter(param);\n    float _12139 = wet;\n    float _12140 = _12139 * _12137;\n    wet = _12140;\n    float _12142 = snow;\n    float _12143 = _12142 * _12137;\n    snow = _12143;\n    float _12145 = pud;\n    float _12146 = _12145 * _12137;\n    pud = _12146;\n    if (((_12140 <= 0.0) && (_12143 <= 0.0)) && (_12146 <= 0.0))\n    {\n        return;\n    }\n    vec3 _12161 = s.normal;\n    float _12165 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_12161).y);\n    float _12168 = s.metallic;\n    float _12170 = 1.0 - clamp(_12168, 0.0, 1.0);\n    float _12174 = 1.0 - _12165;\n    float _12175 = wet * _12174;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _12175) * _12170));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _12175);\n    float _12198 = (0.300000011920928955078125 * _12175) * _12170;\n    if (_12198 > s.clearcoat)\n    {\n        s.clearcoat = _12198;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _12211;\n    if (pud > 0.0)\n    {\n        _12211 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _12211 = 0.0;\n    }\n    if (_12211 > 0.0)\n    {\n        vec2 _12229 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _12229 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_12229 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _12262 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _12211) * _12174;\n        if (_12262 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_12262));\n            float _12277 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_12277 > 0.0)\n            {\n                vec2 param_5 = _12229;\n                float param_6 = _12277;\n                float param_7 = fa_footprint;\n                vec2 _12289 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_12289.x, 0.0, _12289.y) * _12262);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _12262));\n            s.metallic *= (1.0 - _12262);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _12262);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _12262);\n            s.clearcoat = max(s.clearcoat, _12262);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_12165 * 0.949999988079071044921875));\n    s.metallic *= _12174;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _12165);\n    s.clearcoat *= _12174;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _12991 = float(3 << rootLevel);\n    float span = _12991;\n    vec3 _12997 = floor(rel / vec3(_12991));\n    bool _13000 = any(lessThan(_12997, vec3(0.0)));\n    bool _13008;\n    if (!_13000)\n    {\n        _13008 = any(greaterThanEqual(_12997, dims));\n    }\n    else\n    {\n        _13008 = _13000;\n    }\n    if (_13008)\n    {\n        return 0;\n    }\n    int _13028 = int((_12997.x + (dims.x * (_12997.y + (dims.y * _12997.z)))) + 0.5);\n    int param = base + (_13028 / 4);\n    int code = int(fa_light_texel(param)[_13028 & 3]);\n    vec3 org = _12997 * span;\n    int _13046 = rootLevel + 2;\n    for (int k = 0; (k < _13046) && (code > 0); k++)\n    {\n        float _13059 = span;\n        float _13060 = _13059 * 0.5;\n        span = _13060;\n        vec3 _13062 = org;\n        vec3 _13067 = step(_13062 + vec3(_13060), rel);\n        org = _13062 + (_13067 * _13060);\n        int _13085 = int(((_13067.x + (2.0 * _13067.y)) + (4.0 * _13067.z)) + 0.5);\n        int param_1 = (base + code) + (_13085 / 4);\n        code = int(fa_light_texel(param_1)[_13085 & 3]);\n    }\n    int _13102;\n    if (code < 0)\n    {\n        _13102 = -code;\n    }\n    else\n    {\n        _13102 = 0;\n    }\n    return _13102;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _6176 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6179 = _6176.x;\n    float _6181 = _6176.z;\n    vec2 e = vec2(_6179, _6181);\n    if (_6176.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_6181)) * ((_6179 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6179)) * ((_6181 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _13117 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _13125 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _13133 = fa_light_texel(param_2);\n    float _13137 = max(_13117.w, 9.9999997473787516355514526367188e-05);\n    vec3 _13145 = (fa_world_pos - _13117.xyz) / vec3(_13137);\n    int _13152 = region + int(_13133.x + 0.5);\n    int param_3 = _13152;\n    vec3 param_4 = _13145;\n    vec3 param_5 = _13125.xyz;\n    int param_6 = int(_13125.w + 0.5);\n    int _13166 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_13166 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _13180 = _13145 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _13184 = _13152 + _13166;\n    int param_7 = _13184;\n    vec4 _13186 = fa_light_texel(param_7);\n    bool _13190 = _13186.x < 0.0;\n    int _13193;\n    if (_13190)\n    {\n        _13193 = min(int(_13186.y + 0.5), 8);\n    }\n    else\n    {\n        _13193 = 1;\n    }\n    float _13207 = 0.3257350027561187744140625 * n.y;\n    float _13211 = 0.3257350027561187744140625 * n.z;\n    float _13215 = 0.3257350027561187744140625 * n.x;\n    float _13222 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _13229 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _13238 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _13245 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _13258 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _13268 = 8 + int(_13133.w);\n    int _13280;\n    float _13436;\n    float _13449;\n    float _13463;\n    for (int i = 0; i < _13193; i++)\n    {\n        if (_13190)\n        {\n            int param_8 = (_13184 + 1) + (i / 4);\n            _13280 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _13280 = _13166;\n        }\n        vec4 brick = _13186;\n        if (_13190)\n        {\n            int param_9 = _13152 + _13280;\n            brick = fa_light_texel(param_9);\n        }\n        int _13313 = int(brick.x + 0.5);\n        int _13316 = _13313 & 15;\n        float _13320 = float(1 << _13316);\n        bool _13323 = !_13190;\n        bool _13329;\n        if (_13323)\n        {\n            _13329 = (_13313 & 16) != 0;\n        }\n        else\n        {\n            _13329 = _13323;\n        }\n        bool _13333 = (_13313 & 32) != 0;\n        vec3 spot = _13145;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_13190)\n        {\n            vec3 _13342 = spot;\n            vec3 _13351 = clamp(_13342, brick.yzw, brick.yzw + vec3(3.0 * _13320));\n            float _13358 = 1.0 - (length(_13342 - _13351) / _13320);\n            within = _13358;\n            spot = _13351;\n            if (!(_13358 > 0.0))\n            {\n                continue;\n            }\n            float _13368 = 1.0 - within;\n            pull = within / max(_13368 * _13368, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _13137 * _13320;\n            info.x = float(_13316);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _13395 = (spot - brick.yzw) / vec3(_13320);\n        vec3 _13398 = floor(_13395);\n        vec3 _13399 = clamp(_13398, vec3(0.0), vec3(2.0));\n        vec3 _13404 = clamp(_13395 - _13399, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _13268; k++)\n        {\n            float _13422 = float(k & 1);\n            float _13426 = float((k >> 1) & 1);\n            float _13430 = float((k >> 2) & 1);\n            if (_13422 > 0.5)\n            {\n                _13436 = _13404.x;\n            }\n            else\n            {\n                _13436 = 1.0 - _13404.x;\n            }\n            if (_13426 > 0.5)\n            {\n                _13449 = _13404.y;\n            }\n            else\n            {\n                _13449 = 1.0 - _13404.y;\n            }\n            if (_13430 > 0.5)\n            {\n                _13463 = _13404.z;\n            }\n            else\n            {\n                _13463 = 1.0 - _13404.z;\n            }\n            float w = (_13436 * _13449) * _13463;\n            vec3 _13477 = _13399 + vec3(_13422, _13426, _13430);\n            int _13490 = int(((_13477.x + (4.0 * _13477.y)) + (16.0 * _13477.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13152 + _13280) + 1) + (_13490 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _13510 = int(blocks[_13490 & 3]);\n            if (_13510 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_13510 < 0))\n            {\n                continue;\n            }\n            vec2 _13537 = vec2(float(_13510 % 102) * 10.0, 1024.0 + (float(_13510 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_13333)\n            {\n                vec2 param_11 = _13537 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _13560 = ((_13180 - (brick.yzw + (_13477 * _13320))) * _13137) - moved;\n            float _13563 = length(_13560);\n            if (_13563 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _13572 = _13560 / vec3(_13563);\n                float _13579 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_13572, n)) * 0.5);\n                w *= (_13579 * _13579);\n                if (!_13329)\n                {\n                    vec3 param_12 = _13572;\n                    vec2 param_13 = (_13537 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _13600 = fa_gi_fetch(param_13);\n                    float _13607 = min(_13563 / _13133.y, 1.0);\n                    float _13610 = _13600.x;\n                    if (_13607 > _13610)\n                    {\n                        float _13623 = max(_13600.y - (_13610 * _13610), 0.0);\n                        float _13628 = _13607 - _13610;\n                        float _13637 = _13623 / max(_13623 + (_13628 * _13628), 9.9999999600419720025001879548654e-13);\n                        w *= ((_13637 * _13637) * _13637);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _13537 + vec2(0.5, 10.5);\n            vec4 _13657 = fa_gi_fetch(param_14);\n            vec2 param_15 = _13537 + vec2(1.5, 10.5);\n            vec4 _13662 = fa_gi_fetch(param_15);\n            vec2 param_16 = _13537 + vec2(2.5, 10.5);\n            vec4 _13667 = fa_gi_fetch(param_16);\n            vec2 param_17 = _13537 + vec2(3.5, 10.5);\n            vec4 _13672 = fa_gi_fetch(param_17);\n            vec2 param_18 = _13537 + vec2(4.5, 10.5);\n            vec4 _13677 = fa_gi_fetch(param_18);\n            vec2 param_19 = _13537 + vec2(5.5, 10.5);\n            vec4 _13682 = fa_gi_fetch(param_19);\n            vec2 param_20 = _13537 + vec2(6.5, 10.5);\n            here += ((((((((((_13657.xyz * 0.2820948064327239990234375) + (vec3(_13657.w, _13662.xy) * _13207)) + (vec3(_13662.zw, _13667.x) * _13211)) + (_13667.yzw * _13215)) + (_13672.xyz * _13222)) + (vec3(_13672.w, _13677.xy) * _13229)) + (vec3(_13677.zw, _13682.x) * _13238)) + (_13682.yzw * _13245)) + (fa_gi_fetch(param_20).xyz * _13258)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _13773 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_13773 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_13773 / total));\n        weights += _13773;\n        if (_13323 || (_13773 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13398, vec3(1.0)), 2.0);\n        }\n        if (_13190 && (_13773 > strongest))\n        {\n            strongest = _13773;\n            spacing = _13137 * _13320;\n            info.x = float(_13316);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _13133.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _13847 = !moving;\n    bool _13854;\n    if (_13847)\n    {\n        _13854 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _13854 = _13847;\n    }\n    if (_13854)\n    {\n        return;\n    }\n    vec4 _13859 = slot;\n    float _13861 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _13859;\n    spacing = _13861;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _13870 = left * layer.w;\n    bool _13873 = !(left > 0.001000000047497451305389404296875);\n    bool _13880;\n    if (!_13873)\n    {\n        _13880 = !(_13870 > 0.0);\n    }\n    else\n    {\n        _13880 = _13873;\n    }\n    if (_13880)\n    {\n        return;\n    }\n    acc += (layer.xyz * _13870);\n    left -= _13870;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _13898 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _13903 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _13903) && (i < 8); i++)\n    {\n        int param = _13898;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _13945 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _13945;\n        if (!(_13945.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_13903 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6996 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _7004 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _7007 = int(_6996);\n    int _7010 = int(_7004);\n    float _7020 = _7004 - float(_7010);\n    int _7074 = (_7007 * 9) + _7010;\n    int _7094 = ((_7007 + 1) * 9) + _7010;\n    return mix(mix(_7070[_7074], _7070[_7074 + 1], _7020), mix(_7070[_7094], _7070[_7094 + 1], _7020), _6996 - float(_7007));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _16570 = false;\n    float _16571 = 1.0;\n    float _16572 = 1.0;\n    float _16573 = 1.0;\n    float _16574 = 0.0;\n    float _16575 = 0.0;\n    float _16576 = 0.0;\n    float _16577 = 0.0;\n    float _16579 = 1.0;\n    bool _16580 = false;\n    vec3 _16581 = vec3(0.0);\n    float _16582 = 1.0;\n    float _16583 = 1.0;\n    float _16584 = 1.0;\n    float _16585 = 0.0;\n    float _16586 = 0.0;\n    vec3 _16587 = vec3(1.0, 0.0, 0.0);\n    vec3 _16588 = vec3(0.0, 0.0, 1.0);\n    float _16589 = 1.0;\n    float _16590 = 1.0;\n    bool _16591 = false;\n    float _16592 = 0.0;\n    vec3 _16593 = vec3(1.0, 0.0, 0.0);\n    float _16594 = 0.0;\n    float _16595 = 0.0;\n    vec3 _16596 = vec3(1.0);\n    float _16597 = 0.0;\n    float _7153 = clamp(s.specular, 0.0, 1.0);\n    float _7157 = clamp(s.ior, 1.0, 3.0);\n    bool _7162 = (_7153 != 1.0) || (_7157 != 1.5);\n    bool _7170;\n    if (!_7162)\n    {\n        _7170 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _7170 = _7162;\n    }\n    if (_7170)\n    {\n        float _7178 = (_7157 - 1.0) / (_7157 + 1.0);\n        f0 = mix(min(vec3(_7178 * _7178) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _7153, s.albedo, vec3(metallic));\n        _16571 = mix(_7153, 1.0, metallic);\n        _16570 = true;\n    }\n    float _7205 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_7205 > 0.0)\n    {\n        float _7213 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _16574 = _7205;\n        _16575 = _7213;\n        float _7220 = _7213 * _7213;\n        _16576 = _7220;\n        _16577 = _7220 * _7220;\n        float _7232 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _16579 = _7232;\n        _16572 = 1.0 - (_7205 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _7232, 0.0, 1.0), 5.0))));\n        _16570 = true;\n    }\n    vec3 _7251 = max(s.sheen_color, vec3(0.0));\n    float _7260 = max(_7251.x, max(_7251.y, _7251.z));\n    if (_7260 > 0.0)\n    {\n        float _7268 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _16580 = true;\n        _16581 = _7251;\n        _16582 = _7268;\n        _16583 = _7268 * _7268;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7268;\n        float _7285 = fa_sheen_albedo(param, param_1);\n        _16585 = _7285;\n        _16584 = 1.0 - min(_7260 * _7285, 1.0);\n        _16570 = true;\n    }\n    _16573 = _16572 * _16584;\n    float _7304 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_7304 != 0.0)\n    {\n        vec3 _7319 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _7319;\n        if (dot(_7319, _7319) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7331 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_7331.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7331.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7331.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7335 = t;\n        vec3 _7336 = normalize(_7335);\n        t = _7336;\n        vec3 _7361 = normalize((_7336 * cos(s.anisotropy_rotation)) + ((cross(n, _7336) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _16587 = _7361;\n        _16588 = cross(n, _7361);\n        float _7371 = roughness * roughness;\n        float _7377 = mix(_7371, 1.0, _7304 * _7304);\n        bool _7379 = _7304 > 0.0;\n        _16589 = _7379 ? _7377 : _7371;\n        _16590 = _7379 ? _7371 : _7377;\n        _16586 = _7304;\n        _16570 = true;\n    }\n    float _7396 = clamp(s.hair, 0.0, 1.0);\n    if (_7396 > 0.0)\n    {\n        vec3 _7411 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _7411;\n        if (dot(_7411, _7411) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7422 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_7422.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7422.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7422.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7426 = t_1;\n        vec3 _7427 = normalize(_7426);\n        t_1 = _7427;\n        vec3 _7436 = cross(n, _7427) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _16593 = normalize((t_1 * s.hair_flow.x) + (_7436 * s.hair_flow.y));\n        }\n        else\n        {\n            _16593 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7436 * sin(s.anisotropy_rotation)));\n        }\n        _16591 = true;\n        _16592 = _7396;\n        _16594 = clamp(s.hair_shift, -1.0, 1.0);\n        _16595 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _16596 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _16597 = clamp(s.hair_wrap, 0.0, 1.0) * _7396;\n        _16570 = true;\n    }\n    return FaLayers(_16570, _16571, _16572, _16573, _16574, _16575, _16576, _16577, i.world_normal, _16579, _16580, _16581, _16582, _16583, _16584, _16585, _16586, _16587, _16588, _16589, _16590, _16591, _16592, _16593, _16594, _16595, _16596, _16597);\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _6156 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _6156;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6808 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6813 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6808 > 0.0005000000237487256526947021484375)\n    {\n        if (_6813)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6808;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6808;\n        }\n    }\n    bool _6863 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6863)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6894 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6894)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6813 || _6863) || _6894)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _12377 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _12382 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _12387 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _12392 = fa_light_texel(param_3);\n    bool _12395 = _12392.z < 0.5;\n    bool _12403;\n    if (!_12395)\n    {\n        _12403 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _12403 = _12395;\n    }\n    if (_12403)\n    {\n        return vec3(0.0);\n    }\n    float _12410 = max(_12377.w, 9.9999997473787516355514526367188e-05);\n    vec3 _12413 = _12382.xyz;\n    vec3 _12417 = _12377.xyz;\n    vec3 _12421 = (fa_world_pos - _12417) / vec3(_12410);\n    vec3 _12430 = min(_12421 + vec3(0.5), (_12413 - vec3(0.5)) - _12421);\n    float _12439 = min(_12430.x, min(_12430.y, _12430.z));\n    if (!(_12439 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _12454 = _12413 - vec3(1.0);\n    vec3 _12455 = clamp(_12421, vec3(0.0), _12454);\n    vec3 _12463 = min(floor(_12455), max(_12413 - vec3(2.0), vec3(0.0)));\n    vec3 _12467 = _12455 - _12463;\n    vec3 _12478 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _12410));\n    int _12483 = int(_12387.y + 0.5);\n    float _12488 = 0.3257350027561187744140625 * n.y;\n    float _12492 = 0.3257350027561187744140625 * n.z;\n    float _12496 = 0.3257350027561187744140625 * n.x;\n    float _12503 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12510 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12519 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12526 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12539 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _12546 = 8 + int(_12392.w);\n    float _12573;\n    float _12586;\n    float _12600;\n    for (int k = 0; k < _12546; k++)\n    {\n        float _12559 = float(k & 1);\n        float _12563 = float((k >> 1) & 1);\n        float _12567 = float((k >> 2) & 1);\n        if (_12559 > 0.5)\n        {\n            _12573 = _12467.x;\n        }\n        else\n        {\n            _12573 = 1.0 - _12467.x;\n        }\n        if (_12563 > 0.5)\n        {\n            _12586 = _12467.y;\n        }\n        else\n        {\n            _12586 = 1.0 - _12467.y;\n        }\n        if (_12567 > 0.5)\n        {\n            _12600 = _12467.z;\n        }\n        else\n        {\n            _12600 = 1.0 - _12467.z;\n        }\n        float _12610 = (_12573 * _12586) * _12600;\n        if (!(_12610 > 0.0))\n        {\n            continue;\n        }\n        vec3 _12623 = min(_12463 + vec3(_12559, _12563, _12567), _12454);\n        int _12643 = int(((_12387.x + _12623.x) + (_12382.x * (_12623.y + (_12382.y * _12623.z)))) + 0.5);\n        vec2 _12657 = vec2(float(_12643 % _12483) * 10.0, 1024.0 + (float(_12643 / _12483) * 11.0));\n        vec2 param_4 = _12657 + vec2(9.5, 10.5);\n        vec4 _12665 = fa_gi_fetch(param_4);\n        bool _12668 = _12665.y < 0.5;\n        bool _12677;\n        if (!_12668)\n        {\n            _12677 = _12665.x > _12392.y;\n        }\n        else\n        {\n            _12677 = _12668;\n        }\n        if (_12677)\n        {\n            continue;\n        }\n        vec3 _12689 = _12478 - (_12417 + (_12623 * _12410));\n        float _12692 = length(_12689);\n        vec3 _12698 = _12689 / vec3(max(_12692, 9.9999997473787516355514526367188e-05));\n        float _12708 = max(9.9999997473787516355514526367188e-05, (dot(-_12698, n) + 1.0) * 0.5);\n        float w = _12610 * (_12708 * _12708);\n        vec3 param_5 = _12698;\n        vec2 param_6 = (_12657 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _12727 = fa_gi_fetch(param_6);\n        float _12734 = _12692 / max(_12387.z, 9.9999997473787516355514526367188e-05);\n        float _12737 = _12727.x;\n        if (_12734 > _12737)\n        {\n            float _12750 = max(_12727.y - (_12737 * _12737), 0.0);\n            float _12755 = _12734 - _12737;\n            float _12764 = _12750 / max(_12750 + (_12755 * _12755), 9.9999999600419720025001879548654e-13);\n            w *= ((_12764 * _12764) * _12764);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _12657 + vec2(0.5, 10.5);\n        vec2 param_8 = _12657 + vec2(1.5, 10.5);\n        vec2 param_9 = _12657 + vec2(2.5, 10.5);\n        vec2 param_10 = _12657 + vec2(3.5, 10.5);\n        vec2 param_11 = _12657 + vec2(4.5, 10.5);\n        vec2 param_12 = _12657 + vec2(5.5, 10.5);\n        vec2 param_13 = _12657 + vec2(6.5, 10.5);\n        vec2 param_14 = _12657 + vec2(7.5, 10.5);\n        vec2 param_15 = _12657 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _12488)) + (fa_gi_fetch(param_9).xyz * _12492)) + (fa_gi_fetch(param_10).xyz * _12496)) + (fa_gi_fetch(param_11).xyz * _12503)) + (fa_gi_fetch(param_12).xyz * _12510)) + (fa_gi_fetch(param_13).xyz * _12519)) + (fa_gi_fetch(param_14).xyz * _12526)) + (fa_gi_fetch(param_15).xyz * _12539)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_12439 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _12888;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _12888 = _12392.x;\n    }\n    else\n    {\n        _12888 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_12387.w * _12888);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _12908 = fa_mesh_fs_params[71].x > 0.0;\n    bool _12916;\n    if (_12908)\n    {\n        _12916 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _12916 = _12908;\n    }\n    vec4 _12917;\n    if (_12916)\n    {\n        _12917 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _12917 = fa_mesh_fs_params[0];\n    }\n    vec3 _12929 = normalize(_12917.xyz - fa_world_pos);\n    int _12934 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _12939 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _12939) && (k < 8); k++)\n    {\n        int param = _12934 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _12929;\n        vec3 _12964 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12969 = param_3 * left;\n        acc += (_12964 * _12969);\n        left -= _12969;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _14282 = 1.0 - fa_pv_cover;\n    float left = _14282;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_14282 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _14297 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _14297;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _14338 = vec4(fa_world_pos, 1.0);\n        vec2 _14357 = vec2(dot(fa_mesh_fs_params[26], _14338), dot(fa_mesh_fs_params[27], _14338)) / vec2(max(dot(fa_mesh_fs_params[28], _14338), 9.9999997473787516355514526367188e-05));\n        float _14366;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _14366 = (_14357.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _14366 = 0.5 - (_14357.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_14357.x * 0.5) + 0.5, _14366) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8982;\n    if (fa_lm.z > 0.5)\n    {\n        _8982 = 0.0;\n    }\n    else\n    {\n        _8982 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _8998 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_8982 >= 1.0) && (!_8998))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _9013 = fa_light_texel(param_1);\n    bool _9028;\n    if (_8998)\n    {\n        _9028 = (int(_9013.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _9028 = _8998;\n    }\n    if (_9028)\n    {\n        return 0.0;\n    }\n    bool _9033 = _8982 < 1.0;\n    bool _9039;\n    if (_9033)\n    {\n        _9039 = _9013.w > 0.5;\n    }\n    else\n    {\n        _9039 = _9033;\n    }\n    return _9039 ? _8982 : 1.0;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _9301 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _9307;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _9307 = normalize(_9301);\n    }\n    else\n    {\n        _9307 = normalize(_9301 - world_pos);\n    }\n    vec3 _9322;\n    if (dot(gn, _9307) < 0.0)\n    {\n        _9322 = -gn;\n    }\n    else\n    {\n        _9322 = gn;\n    }\n    return _9322;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1163 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1176 = (c - (ru * hx)) - p;\n        vec3 _1182 = ru * (2.0 * hx);\n        float _1188 = max(dot(_1182, _1182), 9.9999999392252902907785028219223e-09);\n        float _1192 = dot(_1176, _1182);\n        float t = clamp((-_1192) / _1188, 0.0, 1.0);\n        if (_1163)\n        {\n            float _1207 = dot(r, _1182);\n            float _1213 = _1188 - (_1207 * _1207);\n            if (abs(_1213) > (9.9999997473787516355514526367188e-06 * _1188))\n            {\n                t = clamp(((dot(r, _1176) * _1207) - _1192) / _1213, 0.0, 1.0);\n            }\n        }\n        return (p + _1176) + (_1182 * t);\n    }\n    vec3 q = p;\n    float _1245 = dot(r, axis);\n    bool _1253;\n    if (_1163)\n    {\n        _1253 = abs(_1245) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1253 = _1163;\n    }\n    if (_1253)\n    {\n        float _1263 = dot(c - p, axis) / _1245;\n        if (_1263 > 0.0)\n        {\n            q = p + (r * _1263);\n        }\n    }\n    vec3 _1276 = q - c;\n    vec2 xy = vec2(dot(_1276, ru), dot(_1276, uu));\n    if (shape > 0.5)\n    {\n        float _1291 = length(xy);\n        if (_1291 > hx)\n        {\n            xy *= (hx / _1291);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _849 = abs(d);\n    float _851 = _849.x;\n    float _853 = _849.y;\n    bool _854 = _851 >= _853;\n    bool _862;\n    if (_854)\n    {\n        _862 = _851 >= _849.z;\n    }\n    else\n    {\n        _862 = _854;\n    }\n    int _863;\n    if (_862)\n    {\n        _863 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _876;\n        if (_853 >= _849.z)\n        {\n            _876 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _876 = (d.z > 0.0) ? 4 : 5;\n        }\n        _863 = _876;\n    }\n    return _863;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1082 = dot(d, right);\n    float _1086 = dot(d, up);\n    float _1097;\n    if (((_1082 * _1082) + (_1086 * _1086)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1097 = atan(_1086, _1082) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1097 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1097 - floor(_1097)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1329 = fa_light_base(param);\n    bool _1333 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1329;\n    vec4 _1337 = fa_light_texel(param_1);\n    int param_2 = _1329 + 1;\n    vec4 _1342 = fa_light_texel(param_2);\n    float _1345 = _1342.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1355 = _1333 && (_1345 > 2.5);\n    fa_light_is_area = _1355;\n    bool _1357 = _1345 < 0.5;\n    vec3 l;\n    if (_1357)\n    {\n        l = normalize(_1337.xyz);\n        if (_1333)\n        {\n            int param_3 = _1329 + 6;\n            vec4 _1371 = fa_light_texel(param_3);\n            if (_1371.z > 0.5)\n            {\n                int param_4 = _1329 + 4;\n                vec4 _1381 = fa_light_texel(param_4);\n                int param_5 = _1329 + 5;\n                vec4 _1386 = fa_light_texel(param_5);\n                vec2 param_6 = _1371.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1381.xyz) * _1381.w, (-dot(world_pos, _1386.xyz)) * _1386.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1416 = _1337.xyz;\n        vec3 _1418 = _1416 - world_pos;\n        vec3 to_light = _1418;\n        float _1421 = length(_1418);\n        float reach = _1421;\n        bool front = true;\n        if (_1355)\n        {\n            int param_8 = _1329 + 7;\n            reach = max(_1421 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1329 + 4;\n            vec4 _1445 = fa_light_texel(param_9);\n            int param_10 = _1329 + 5;\n            vec4 _1450 = fa_light_texel(param_10);\n            int param_11 = _1329 + 6;\n            vec4 _1455 = fa_light_texel(param_11);\n            float _1456 = _1455.w;\n            int param_12 = _1329 + 2;\n            vec3 _1463 = normalize(fa_light_texel(param_12).xyz);\n            bool _1465 = _1456 > 1.5;\n            bool _1473;\n            if (!_1465)\n            {\n                _1473 = dot(_1463, to_light) < 0.0;\n            }\n            else\n            {\n                _1473 = _1465;\n            }\n            front = _1473;\n            vec3 r = vec3(0.0);\n            bool _1479 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1490;\n            if (_1479)\n            {\n                _1490 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1490 = _1479;\n            }\n            vec4 _1491;\n            if (_1490)\n            {\n                _1491 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1491 = fa_mesh_fs_params[0];\n            }\n            vec3 _1504 = _1491.xyz - world_pos;\n            bool _1508 = dot(n, n) > 0.5;\n            bool _1516;\n            if (_1508)\n            {\n                _1516 = dot(_1504, _1504) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1516 = _1508;\n            }\n            if (_1516)\n            {\n                r = reflect(-normalize(_1504), normalize(n));\n            }\n            vec3 param_13 = _1416;\n            vec3 param_14 = _1463;\n            vec3 param_15 = _1445.xyz;\n            vec3 param_16 = _1450.xyz;\n            float param_17 = _1445.w;\n            float param_18 = _1450.w;\n            float param_19 = _1456;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1552 = length(to_light);\n        dist = _1552;\n        l = to_light / vec3(max(_1552, 9.9999997473787516355514526367188e-05));\n        float _1566 = reach / max(_1337.w, 0.001000000047497451305389404296875);\n        float _1572 = clamp(1.0 - (_1566 * _1566), 0.0, 1.0);\n        float _1574;\n        if (front)\n        {\n            _1574 = _1572 * _1572;\n        }\n        else\n        {\n            _1574 = 0.0;\n        }\n        atten = _1574;\n        bool _1585 = _1345 < 2.5;\n        if ((_1345 > 1.5) && _1585)\n        {\n            int param_22 = _1329 + 2;\n            vec4 _1593 = fa_light_texel(param_22);\n            float _1603 = _1593.w;\n            int param_23 = _1329 + 3;\n            vec4 _1608 = fa_light_texel(param_23);\n            float _1609 = _1608.x;\n            float cos_inner = _1609;\n            if (_1609 > 1.5)\n            {\n                cos_inner = mix(_1603, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1603, cos_inner, dot(-l, normalize(_1593.xyz)));\n        }\n        if (_1333 && (_1345 < 1.5))\n        {\n            int param_24 = _1329 + 6;\n            vec4 _1633 = fa_light_texel(param_24);\n            if (_1633.z > 0.5)\n            {\n                vec3 _1641 = -to_light;\n                int param_25 = _1329 + 4;\n                int param_26 = _1329 + 5;\n                vec3 _1655 = fa_light_texel(param_25).xyz;\n                vec3 _1659 = fa_light_texel(param_26).xyz;\n                vec3 _1668 = vec3(dot(_1641, _1655), dot(_1641, _1659), dot(_1641, cross(_1655, _1659)));\n                vec3 param_27 = _1668;\n                int _1672 = fa_cube_face(param_27);\n                int param_28 = _1672;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1699 = vec2(dot(_1668, cross(param_29, param_30)), dot(_1668, param_30)) / vec2(max(dot(_1668, param_29), 9.9999997473787516355514526367188e-05));\n                int _1703 = _1672 / 3;\n                vec2 param_31 = _1633.xy + (vec2(float(_1672 - (_1703 * 3)), float(_1703)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1699.x), 0.5 - (0.5 * _1699.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1329 + 7;\n            vec4 _1733 = fa_light_texel(param_33);\n            if (_1733.z > 0.5)\n            {\n                int param_34 = _1329 + 2;\n                int param_35 = _1329 + 4;\n                int param_36 = _1329 + 5;\n                vec2 param_37 = _1733.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1333 && _1585)\n            {\n                int param_42 = _1329 + 6;\n                vec4 _1780 = fa_light_texel(param_42);\n                int param_43 = _1329 + 7;\n                vec4 _1785 = fa_light_texel(param_43);\n                bool _1788 = _1780.z > 0.5;\n                bool _1795;\n                if (!_1788)\n                {\n                    _1795 = _1785.z > 0.5;\n                }\n                else\n                {\n                    _1795 = _1788;\n                }\n                if (_1795)\n                {\n                    int param_44 = _1329 + 2;\n                    vec4 _1802 = fa_light_texel(param_44);\n                    vec3 _1806 = normalize(_1802.xyz);\n                    int param_45 = _1329 + 4;\n                    vec4 _1811 = fa_light_texel(param_45);\n                    int param_46 = _1329 + 5;\n                    vec4 _1816 = fa_light_texel(param_46);\n                    if (_1788)\n                    {\n                        vec3 _1824 = -to_light;\n                        float _1831 = _1802.w;\n                        float _1847 = 0.5 / max(dot(_1824, _1806) * (sqrt(max(1.0 - (_1831 * _1831), 0.0)) / max(_1831, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1780.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1824, _1811.xyz) * _1847), 0.5 - (dot(_1824, _1816.xyz) * _1847));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1785.z > 0.5)\n                    {\n                        vec2 param_49 = _1785.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1806;\n                        vec3 param_52 = _1811.xyz;\n                        vec3 param_53 = _1816.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _16558 = _1342.xyz * atten;\n    if (_1333)\n    {\n        _16558 *= fa_light_tint;\n    }\n    int _1916;\n    if (_1357)\n    {\n        _1916 = 0;\n    }\n    else\n    {\n        _1916 = ((_1345 > 1.5) && (_1345 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _16558, atten, 1.0, dist, _1916);\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2660;\n    if (i == 0)\n    {\n        _2660 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2678;\n        if (i == 1)\n        {\n            _2678 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2686;\n            if (i == 2)\n            {\n                _2686 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2686 = fa_shadows[24].w;\n            }\n            _2678 = _2686;\n        }\n        _2660 = _2678;\n    }\n    return _2660;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3128 = fa_vsm_texel(param);\n    int _3131 = entry & 3;\n    float _3134;\n    if (_3131 == 0)\n    {\n        _3134 = _3128.x;\n    }\n    else\n    {\n        float _3142;\n        if (_3131 == 1)\n        {\n            _3142 = _3128.y;\n        }\n        else\n        {\n            float _3150;\n            if (_3131 == 2)\n            {\n                _3150 = _3128.z;\n            }\n            else\n            {\n                _3150 = _3128.w;\n            }\n            _3142 = _3150;\n        }\n        _3134 = _3142;\n    }\n    return _3134;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3177 = 0.125 * exp2(float(level));\n    float _3183 = exp2(float(got - level));\n    float _3206 = _3177 * _3183;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3177)) + vec2(0.5))) / vec2(_3183)) * _3206), _3206, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3225 = 0.125 * exp2(float(level));\n    vec2 _3234 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3225));\n    float _3236 = _3234.x;\n    bool _3237 = _3236 < 0.0;\n    bool _3244;\n    if (!_3237)\n    {\n        _3244 = _3234.y < 0.0;\n    }\n    else\n    {\n        _3244 = _3237;\n    }\n    bool _3251;\n    if (!_3244)\n    {\n        _3251 = _3236 >= 64.0;\n    }\n    else\n    {\n        _3251 = _3244;\n    }\n    bool _3258;\n    if (!_3251)\n    {\n        _3258 = _3234.y >= 64.0;\n    }\n    else\n    {\n        _3258 = _3251;\n    }\n    if (_3258)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3274 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3234)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3274.y * 64) + _3274.x;\n    float _3286 = fa_vsm_entry(param, param_1);\n    if (_3286 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3298 = (int(_3286 + 0.5) >> 14) & 15;\n    if (_3298 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3298;\n        vec2 param_4 = _3234;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3286);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3234 * _3225), _3225, _3286);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3335 = int(found.w + 0.5);\n    int _3343 = (_3335 & 16383) - 1;\n    int _3349 = int(fa_shadows[44].w + 0.5);\n    float _3353 = found.z * 0.0078125;\n    float _3358;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3358 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3358 = found.z * 0.01171875;\n    }\n    float _3371 = _3358 * b.z;\n    int _3397 = _3343 / _3349;\n    vec2 _3408 = vec2(float(_3343 - (_3397 * _3349)), float(_3397)) * 136.0;\n    uv = ((_3408 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3371)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3408 + vec2(0.5)) / fa_shadows[46].xy, (_3408 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3442 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3447;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3447 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3447 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3371)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3447 * (1.0 + (0.5 * b.w))) / _3442), _3353, _3442, ((_3353 * min(b.w, 3.0)) * 0.5) / _3442);\n    fa_vsm_fresh = float(_3335 >> 18);\n    return (_3335 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2975 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2980 = clamp(dot(n, l), 0.0, 1.0);\n    float _2986 = sqrt(1.0 - (_2980 * _2980));\n    float _2994 = min(_2986 / max(_2980, 0.20000000298023223876953125), 4.0);\n    float _2999;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2999 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2999 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _3024 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2999 * _2986)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _3024.xy;\n    z = vec4(0.0);\n    float _3032 = _3024.x;\n    bool _3035 = _3032 < rect.x;\n    bool _3044;\n    if (!_3035)\n    {\n        _3044 = _3032 > rect.z;\n    }\n    else\n    {\n        _3044 = _3035;\n    }\n    bool _3053;\n    if (!_3044)\n    {\n        _3053 = _3024.y < rect.y;\n    }\n    else\n    {\n        _3053 = _3044;\n    }\n    bool _3062;\n    if (!_3053)\n    {\n        _3062 = _3024.y > rect.w;\n    }\n    else\n    {\n        _3062 = _3053;\n    }\n    bool _3069;\n    if (!_3062)\n    {\n        _3069 = _3024.z > 1.0;\n    }\n    else\n    {\n        _3069 = _3062;\n    }\n    if (_3069)\n    {\n        return false;\n    }\n    float _3078;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3078 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3078 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_3024.z - ((_3078 * (1.0 + (0.5 * _2994))) / _2975), fa_shadows[ci * 1 + 20].x, _2975, ((fa_shadows[ci * 1 + 20].x * min(_2994, 3.0)) * 0.5) / _2975);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2719 = fa_shadow_depth(param, param_1);\n    float _2723;\n    if (conv.x < 0.5)\n    {\n        _2723 = _2719;\n    }\n    else\n    {\n        _2723 = (conv.y * conv.z) / (conv.z - (_2719 * (conv.z - conv.y)));\n    }\n    return _2723;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2621;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2621 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2621 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2621, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2769 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2775 = vec2(cos(_2769), sin(_2769));\n    vec2 dir = _2775;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2784;\n        if (k < 0.0)\n        {\n            _2784 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2784 = k;\n        }\n        float _2806 = clamp((_2784 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2824 = sqrt((float(i) + 0.5) * 0.0625) * _2806;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2824));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2838 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2838 < (zr - (_2824 * plane)))\n            {\n                sum += _2838;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2866 = sum / cnt;\n        float _2876;\n        if (k < 0.0)\n        {\n            _2876 = (-k) / max(_2866, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2876 = k;\n        }\n        fa_shadow_want = ((max(zr - _2866, 0.0) * unit) * _2876) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2775;\n    }\n    float lit = 0.0;\n    int _2910 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2910; i_1++)\n    {\n        float _2929 = sqrt((float(i_1) + 0.5) / float(_2910)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2929));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2929 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2910);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4431 = int(fa_shadows[25].x + 0.5);\n    if (_4431 < 1)\n    {\n        return 1.0;\n    }\n    bool _4440 = fa_shadows[29].y > 0.5;\n    float _4450 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4453;\n    if (_4440)\n    {\n        _4453 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4431 - 1;\n        _4453 = fa_shadow_split_at(param);\n    }\n    if (_4450 > _4453)\n    {\n        return 1.0;\n    }\n    int _4475 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4440)\n    {\n        int _4492 = int(fa_shadows[45].w + 0.5);\n        float _4507 = log2(max(((fa_shadows[45].x * _4450) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4512 = clamp(int(floor(_4507)), 0, _4492);\n        own = _4512;\n        if (((fa_shadows[25].y > 0.0) && (_4507 > 0.0)) && (_4512 < _4492))\n        {\n            t = clamp((fract(_4507) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4537 = (_4475 == 2) && (own < _4492);\n        wide = _4537;\n        int _4539;\n        if (_4537)\n        {\n            _4539 = min((own + 2), _4492);\n        }\n        else\n        {\n            _4539 = own;\n        }\n        m = _4539;\n        end = _4492 + 1;\n        tries = _4492 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4555 = _4431 > 1;\n        bool _4562;\n        if (_4555)\n        {\n            _4562 = _4450 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4562 = _4555;\n        }\n        if (_4562)\n        {\n            m = 1;\n        }\n        bool _4566 = _4431 > 2;\n        bool _4573;\n        if (_4566)\n        {\n            _4573 = _4450 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4573 = _4566;\n        }\n        if (_4573)\n        {\n            m = 2;\n        }\n        bool _4577 = _4431 > 3;\n        bool _4584;\n        if (_4577)\n        {\n            _4584 = _4450 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4584 = _4577;\n        }\n        if (_4584)\n        {\n            m = 3;\n        }\n        int _4588 = min(_4431, 4);\n        end = _4588;\n        tries = _4588;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4440)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4624 = clamp(dot(n, l), 0.0, 1.0);\n        float _4630 = sqrt(1.0 - (_4624 * _4624));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4630, min(_4630 / max(_4624, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4723;\n    int _4794;\n    float _4822;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4440)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4677 = fa_vsm_page_at(param_1, param_2);\n            float _4679 = _4677.w;\n            bool _4680 = _4679 >= 0.0;\n            has = _4680;\n            none = (_4679 > (-1.5)) && (!_4680);\n            if (_4680)\n            {\n                vec4 param_3 = _4677;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4700 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4700;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4716 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4716;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4723 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4723 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4475;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4723;\n            float _4765 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4765;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4794 = end;\n            }\n            else\n            {\n                _4794 = m + 1;\n            }\n            m = _4794;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4440)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4822 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4822 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4841 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4822, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4450 - (fa_shadow_split_at(param_29) - _4841)) / _4841, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4440)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4440)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4890 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4450 - (fa_shadows[24].x - _4890)) / _4890, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4911;\n        if ((found + 1) < _4431)\n        {\n            _4911 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4911 = 1.0;\n        }\n        s = mix(s, _4911, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5101 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5107;\n    if (_5101)\n    {\n        _5107 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5107 = _5101;\n    }\n    if (_5107)\n    {\n        float _5121 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5129 = vec4(fa_world_pos, 1.0);\n        float _5135 = dot(fa_mesh_fs_params[28], _5129);\n        if (_5135 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5154 = vec2(dot(fa_mesh_fs_params[26], _5129), dot(fa_mesh_fs_params[27], _5129)) / vec2(_5135);\n            float _5159 = (_5154.x * 0.5) + 0.5;\n            float _5163;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5163 = (_5154.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5163 = 0.5 - (_5154.y * 0.5);\n            }\n            bool _5179 = _5159 >= 0.0;\n            bool _5185;\n            if (_5179)\n            {\n                _5185 = _5159 < 1.0;\n            }\n            else\n            {\n                _5185 = _5179;\n            }\n            bool _5191;\n            if (_5185)\n            {\n                _5191 = _5163 >= 0.0;\n            }\n            else\n            {\n                _5191 = _5185;\n            }\n            bool _5197;\n            if (_5191)\n            {\n                _5197 = _5163 < 1.0;\n            }\n            else\n            {\n                _5197 = _5191;\n            }\n            if (_5197)\n            {\n                ivec2 _5213 = clamp(ivec2(vec2(_5159, _5163) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _5221 = texelFetch(fa_screen_tex_fa_shadow_smp, _5213, 0);\n                bool _5224 = _5221.w > 0.5;\n                bool _5240;\n                if (_5224)\n                {\n                    _5240 = abs(_5121 - _5221.x) <= (((0.00200000009499490261077880859375 * _5121) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5240 = _5224;\n                }\n                if (_5240)\n                {\n                    rt_hit = true;\n                    rt_vis = _5221.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5260 = texelFetch(fa_screen_tex_fa_shadow_smp, _5213 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5261 = _5260.x;\n                        if (_5261 < 16777214.0)\n                        {\n                            float param = _5261;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5274 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5274)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5287 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5287;\n    }\n    if (rt_hit)\n    {\n        float _5292;\n        if (_5274)\n        {\n            _5292 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5292 = rt_vis;\n        }\n        return _5292;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5310 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5317 = texelFetch(fa_screen_tex_fa_shadow_smp, _5310, 0);\n    bool _5320 = _5317.w > 0.5;\n    bool _5330;\n    if (_5320)\n    {\n        _5330 = abs(d - _5317.x) <= tol;\n    }\n    else\n    {\n        _5330 = _5320;\n    }\n    if (_5330)\n    {\n        best = min(best, mod(floor(_5317.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5310;\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3506 = int(face.y + 0.5);\n    int _3517 = 32 >> _3506;\n    int _3520 = 32 >> ((want < _3506) ? _3506 : want);\n    int n = _3520;\n    vec2 _3532 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3544 = ivec2(clamp(floor(_3532 * float(_3520)), vec2(0.0), vec2(float(_3520 - 1))));\n    ivec2 page = _3544;\n    int _3562 = (((((_3517 * _3517) - (_3520 * _3520)) * 4) / 3) + (_3544.y * _3520)) + _3544.x;\n    int param = int(face.x + 0.5) + (_3562 >> 2);\n    vec4 _3572 = fa_light_texel(param);\n    int _3575 = _3562 & 3;\n    float _3579;\n    if (_3575 == 0)\n    {\n        _3579 = _3572.x;\n    }\n    else\n    {\n        float _3587;\n        if (_3575 == 1)\n        {\n            _3587 = _3572.y;\n        }\n        else\n        {\n            float _3595;\n            if (_3575 == 2)\n            {\n                _3595 = _3572.z;\n            }\n            else\n            {\n                _3595 = _3572.w;\n            }\n            _3587 = _3595;\n        }\n        _3579 = _3587;\n    }\n    if (_3579 < 0.5)\n    {\n        return -1;\n    }\n    int _3614 = int(_3579 + 0.5);\n    int _3618 = (_3614 >> 14) & 15;\n    int _3620 = 32 >> _3618;\n    n = _3620;\n    float _3623 = float(_3620);\n    page = ivec2(clamp(floor(_3532 * _3623), vec2(0.0), vec2(float(_3620 - 1))));\n    int _3635 = (_3614 & 16383) - 1;\n    int _3640 = int(fa_shadows[44].w + 0.5);\n    float _3651 = ((2.0 * face.z) * q.z) / (_3623 * 128.0);\n    float _3656;\n    if (biases.y > 0.0)\n    {\n        _3656 = biases.y;\n    }\n    else\n    {\n        _3656 = 1.5 * _3651;\n    }\n    vec3 _3670 = q + (dq * _3656);\n    float _3678 = _3670.z;\n    int _3698 = _3635 / _3640;\n    vec2 _3708 = vec2(float(_3635 - (_3698 * _3640)), float(_3698)) * 136.0;\n    uv = ((_3708 + vec2(4.0)) + clamp(((((_3670.xy / vec2((2.0 * face.z) * max(_3678, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3708 + vec2(0.5)) / fa_shadows[46].xy, (_3708 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3738;\n    if (biases.x > 0.0)\n    {\n        _3738 = biases.x;\n    }\n    else\n    {\n        _3738 = 1.5 * _3651;\n    }\n    z = vec4(_3678 - (_3738 * (1.0 + (0.5 * biases.z))), _3651, (_3651 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3614 >> 18);\n    return _3618;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3772 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3779;\n    if (!_3772)\n    {\n        _3779 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3779 = _3772;\n    }\n    if (_3779)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3792 = fa_light_texel(param);\n    float _3793 = _3792.x;\n    if (_3793 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3802 = int(_3793 + 0.5);\n    int param_1 = _3802;\n    vec4 _3806 = fa_light_texel(param_1);\n    int param_2 = _3802 + 1;\n    vec4 _3811 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3814 = _3806.y;\n    if (_3814 > 0.0)\n    {\n        float _3831 = 1.0 - smoothstep(0.75 * _3814, _3814, length(world - fa_shadows[27].xyz));\n        fade = _3831;\n        if (_3831 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3839 = _3806.x;\n    bool _3840 = _3839 > 2.5;\n    int face = 0;\n    bool _3844 = _3839 > 3.5;\n    bool _3856;\n    if (!_3844)\n    {\n        bool _3849 = !_3840;\n        bool _3855;\n        if (_3849)\n        {\n            _3855 = _3839 > 1.5;\n        }\n        else\n        {\n            _3855 = _3849;\n        }\n        _3856 = _3855;\n    }\n    else\n    {\n        _3856 = _3844;\n    }\n    if (_3856)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3870 = clamp(dot(n, l), 0.0, 1.0);\n    float _3876 = sqrt(1.0 - (_3870 * _3870));\n    int _3881 = int(_3806.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3840)\n    {\n        int param_4 = _3802 + 2;\n        vec4 _3900 = fa_light_texel(param_4);\n        int param_5 = (_3802 + 3) + face;\n        vec4 _3907 = fa_light_texel(param_5);\n        if (_3907.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3918 = world - lpos;\n        vec3 axis;\n        if (_3844)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3918;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3876;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3802 + 4;\n            vec3 _3948 = fa_light_texel(param_12).xyz;\n            int param_13 = _3802 + 5;\n            vec3 _3954 = fa_light_texel(param_13).xyz;\n            int param_14 = _3802 + 6;\n            vec3 _3960 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3918, _3948), dot(_3918, _3954), dot(_3918, _3960));\n            vec3 _3980 = vec3(dot(n, _3948), dot(n, _3954), dot(n, _3960));\n            axis = _3980;\n            dq = _3980 * _3876;\n        }\n        planes = _3900.xy;\n        bool _3990 = q.z < _3900.x;\n        bool _3999;\n        if (!_3990)\n        {\n            _3999 = q.z > planes.y;\n        }\n        else\n        {\n            _3999 = _3990;\n        }\n        bool _4012;\n        if (!_3999)\n        {\n            _4012 = abs(q.x) > (_3900.w * q.z);\n        }\n        else\n        {\n            _4012 = _3999;\n        }\n        bool _4025;\n        if (!_4012)\n        {\n            _4025 = abs(q.y) > (_3900.w * q.z);\n        }\n        else\n        {\n            _4025 = _4012;\n        }\n        if (_4025)\n        {\n            return 1.0;\n        }\n        float _4032 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3811.xy, min(sqrt(1.0 - (_4032 * _4032)) / max(abs(dot(n, _3918)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3907.xy, _3900.w, 0.0);\n        int _4105 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3900.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3811.z)), int(_3907.z + 0.5), 5);\n        own = _4105;\n        bool _4110 = (_3881 == 2) && (_4105 < 5);\n        wide = _4110;\n        tries = _4110 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4119 = (_3802 + 2) + (face * 6);\n        int param_15 = _4119;\n        int param_16 = _4119 + 1;\n        int param_17 = _4119 + 3;\n        vec4 _4133 = fa_light_texel(param_17);\n        int param_18 = _4119 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4119 + 5;\n        vec4 _4142 = fa_light_texel(param_19);\n        float _4154 = _4142.x * max(dot(_4133, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4171 = clamp(dot(n, _4133.xyz), -1.0, 1.0);\n        float _4190 = min(sqrt(1.0 - (_4171 * _4171)) / max(abs(dot(n, world - lpos)) / max(dot(_4133, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4193 = _3811.y;\n        float _4195;\n        if (_4193 > 0.0)\n        {\n            _4195 = _4193;\n        }\n        else\n        {\n            _4195 = 1.5 * _4154;\n        }\n        vec4 _4215 = vec4(world + (n * (_4195 * _3876)), 1.0);\n        float _4219 = dot(_4133, _4215);\n        if (_4219 < _4142.y)\n        {\n            return 1.0;\n        }\n        vec2 _4236 = vec2(dot(fa_light_texel(param_15), _4215), dot(fa_light_texel(param_16), _4215)) / vec2(_4219);\n        uv = _4236;\n        bool _4241 = _4236.x < rect.x;\n        bool _4250;\n        if (!_4241)\n        {\n            _4250 = uv.x > rect.z;\n        }\n        else\n        {\n            _4250 = _4241;\n        }\n        bool _4259;\n        if (!_4250)\n        {\n            _4259 = uv.y < rect.y;\n        }\n        else\n        {\n            _4259 = _4250;\n        }\n        bool _4268;\n        if (!_4259)\n        {\n            _4268 = uv.y > rect.w;\n        }\n        else\n        {\n            _4268 = _4259;\n        }\n        if (_4268)\n        {\n            return 1.0;\n        }\n        float _4274 = _3811.x;\n        float _4276;\n        if (_4274 > 0.0)\n        {\n            _4276 = _4274;\n        }\n        else\n        {\n            _4276 = 1.5 * _4154;\n        }\n        z = vec4(_4219 - (_4276 * (1.0 + (0.5 * _4190))), _4154, (_4154 * min(_4190, 3.0)) * 0.5, 0.0);\n        planes = _4142.yz;\n    }\n    float s = -1.0;\n    int _4316;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4348;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3840)\n        {\n            if (wide)\n            {\n                _4316 = min((own + 2), 5);\n            }\n            else\n            {\n                _4316 = own;\n            }\n            int param_20 = _4316;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4337 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4337;\n            if (_4337 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4348 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4348 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3881;\n        float param_37 = _3806.w;\n        float param_38 = _4348;\n        float _4391 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4391 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4391;\n        if (_3840)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4411;\n    if (s < 0.0)\n    {\n        _4411 = 1.0;\n    }\n    else\n    {\n        _4411 = mix(1.0, s, fade);\n    }\n    return _4411;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5693 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5699;\n    if (_5693)\n    {\n        _5699 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5699 = _5693;\n    }\n    bool _5705;\n    if (_5699)\n    {\n        _5705 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5705 = _5699;\n    }\n    if (_5705)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5717 = fa_light_texel(param);\n        float _5718 = _5717.z;\n        if (_5718 > 0.5)\n        {\n            traced = true;\n            float _5731 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5736 = fa_rt_slope;\n            float _5737 = ((0.00200000009499490261077880859375 * _5731) + 0.00999999977648258209228515625) + _5736;\n            vec4 _5743 = vec4(world, 1.0);\n            float _5748 = dot(fa_mesh_fs_params[28], _5743);\n            if (_5748 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5765 = vec2(dot(fa_mesh_fs_params[26], _5743), dot(fa_mesh_fs_params[27], _5743)) / vec2(_5748);\n                float _5770 = (_5765.x * 0.5) + 0.5;\n                float _5774;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5774 = (_5765.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5774 = 0.5 - (_5765.y * 0.5);\n                }\n                bool _5790 = _5770 >= 0.0;\n                bool _5796;\n                if (_5790)\n                {\n                    _5796 = _5770 < 1.0;\n                }\n                else\n                {\n                    _5796 = _5790;\n                }\n                bool _5802;\n                if (_5796)\n                {\n                    _5802 = _5774 >= 0.0;\n                }\n                else\n                {\n                    _5802 = _5796;\n                }\n                bool _5808;\n                if (_5802)\n                {\n                    _5808 = _5774 < 1.0;\n                }\n                else\n                {\n                    _5808 = _5802;\n                }\n                if (_5808)\n                {\n                    ivec2 _5815 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5826 = clamp(ivec2(vec2(_5770, _5774) * fa_mesh_fs_params[24].zw), ivec2(0), _5815 - ivec2(1));\n                    bool _5829 = _5718 < 1.5;\n                    float _5830;\n                    if (_5829)\n                    {\n                        _5830 = 1.0;\n                    }\n                    else\n                    {\n                        _5830 = (_5718 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5844 = texelFetch(fa_screen_tex_fa_shadow_smp, _5826, 0);\n                    bool _5847 = _5844.w > 0.5;\n                    bool _5857;\n                    if (_5847)\n                    {\n                        _5857 = abs(_5731 - _5844.x) <= _5737;\n                    }\n                    else\n                    {\n                        _5857 = _5847;\n                    }\n                    if (_5857)\n                    {\n                        best = mod(floor(_5844.z / _5830), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5826;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5826 + ivec2(-1);\n                        ivec2 param_2 = _5815;\n                        float param_3 = _5731;\n                        float param_4 = _5737;\n                        float param_5 = _5830;\n                        float param_6 = best;\n                        float _5882 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5882;\n                        ivec2 param_7 = _5826 + ivec2(0, -1);\n                        ivec2 param_8 = _5815;\n                        float param_9 = _5731;\n                        float param_10 = _5737;\n                        float param_11 = _5830;\n                        float param_12 = _5882;\n                        float _5896 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5896;\n                        ivec2 param_13 = _5826 + ivec2(1, -1);\n                        ivec2 param_14 = _5815;\n                        float param_15 = _5731;\n                        float param_16 = _5737;\n                        float param_17 = _5830;\n                        float param_18 = _5896;\n                        float _5910 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5910;\n                        ivec2 param_19 = _5826 + ivec2(-1, 0);\n                        ivec2 param_20 = _5815;\n                        float param_21 = _5731;\n                        float param_22 = _5737;\n                        float param_23 = _5830;\n                        float param_24 = _5910;\n                        float _5924 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5924;\n                        ivec2 param_25 = _5826 + ivec2(1, 0);\n                        ivec2 param_26 = _5815;\n                        float param_27 = _5731;\n                        float param_28 = _5737;\n                        float param_29 = _5830;\n                        float param_30 = _5924;\n                        float _5938 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5938;\n                        ivec2 param_31 = _5826 + ivec2(-1, 1);\n                        ivec2 param_32 = _5815;\n                        float param_33 = _5731;\n                        float param_34 = _5737;\n                        float param_35 = _5830;\n                        float param_36 = _5938;\n                        float _5952 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5952;\n                        ivec2 param_37 = _5826 + ivec2(0, 1);\n                        ivec2 param_38 = _5815;\n                        float param_39 = _5731;\n                        float param_40 = _5737;\n                        float param_41 = _5830;\n                        float param_42 = _5952;\n                        float _5966 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5966;\n                        ivec2 param_43 = _5826 + ivec2(1);\n                        ivec2 param_44 = _5815;\n                        float param_45 = _5731;\n                        float param_46 = _5737;\n                        float param_47 = _5830;\n                        float param_48 = _5966;\n                        float _5980 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5980;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5999 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5815.x, 0), 0);\n                        float _6003;\n                        if (_5829)\n                        {\n                            _6003 = _5999.y;\n                        }\n                        else\n                        {\n                            float _6011;\n                            if (_5718 < 2.5)\n                            {\n                                _6011 = _5999.z;\n                            }\n                            else\n                            {\n                                _6011 = _5999.w;\n                            }\n                            _6003 = _6011;\n                        }\n                        if (_6003 < 16777214.0)\n                        {\n                            float param_49 = _6003;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _6030 = !traced;\n    bool _6037;\n    if (!_6030)\n    {\n        _6037 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _6037 = _6030;\n    }\n    if (_6037)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _6050 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _6050;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _8181 = fa_mesh_fs_params[24].x < 0.5;\n    bool _8188;\n    if (!_8181)\n    {\n        _8188 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _8188 = _8181;\n    }\n    if (_8188)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _8201 = fa_light_texel(param);\n    float _8202 = _8201.y;\n    float len = _8202;\n    if (_8202 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8212 = fa_mesh_fs_params[71].x > 0.0;\n    bool _8220;\n    if (_8212)\n    {\n        _8220 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _8220 = _8212;\n    }\n    vec4 _8221;\n    if (_8220)\n    {\n        _8221 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _8221 = fa_mesh_fs_params[0];\n    }\n    float _8232 = length(world - _8221.xyz);\n    float _8241 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _8232);\n    if (_8241 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8247 = len;\n    float _8250 = min(_8247, 0.89999997615814208984375 * dist);\n    len = _8250;\n    float _8255 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8232);\n    float _8260 = _8255 + (0.5 * _8250);\n    vec3 _8266 = world + (gn * _8255);\n    float _8268 = fa_shadow_noise();\n    float occ = 0.0;\n    float _8329;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8283 = (float(k) + _8268) * 0.083333335816860198974609375;\n        vec3 _8291 = _8266 + (l * (_8283 * len));\n        vec4 _8297 = vec4(_8291, 1.0);\n        float _8302 = dot(fa_mesh_fs_params[28], _8297);\n        if (_8302 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _8320 = vec2(dot(fa_mesh_fs_params[26], _8297), dot(fa_mesh_fs_params[27], _8297)) / vec2(_8302);\n        float _8324 = _8320.x * 0.5;\n        float _8325 = _8324 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8329 = (_8320.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8329 = 0.5 - (_8320.y * 0.5);\n        }\n        bool _8345 = _8325 < 0.0;\n        bool _8352;\n        if (!_8345)\n        {\n            _8352 = _8325 >= 1.0;\n        }\n        else\n        {\n            _8352 = _8345;\n        }\n        bool _8359;\n        if (!_8352)\n        {\n            _8359 = _8329 < 0.0;\n        }\n        else\n        {\n            _8359 = _8352;\n        }\n        bool _8366;\n        if (!_8359)\n        {\n            _8366 = _8329 >= 1.0;\n        }\n        else\n        {\n            _8366 = _8359;\n        }\n        if (_8366)\n        {\n            break;\n        }\n        vec4 _8390 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_8325, _8329) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_8390.w < 0.5)\n        {\n            continue;\n        }\n        float _8408 = (dot(fa_mesh_fs_params[29].xyz, _8291) + fa_mesh_fs_params[29].w) - _8390.x;\n        if ((_8408 > _8255) && (_8408 < _8260))\n        {\n            occ = max(occ, (1.0 - (_8283 * _8283)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_8325, 0.5 - _8324), min(_8329, 1.0 - _8329))));\n        }\n    }\n    return 1.0 - (occ * _8241);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9106 = fa_baked_keep(param);\n    if (_9106 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _9132 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _16641 = _9132.color;\n    float _16642 = _9132.attenuation;\n    float _16643 = _9132.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _9136 = shadow_always || fa_light_is_area;\n    bool _9143;\n    if (!_9136)\n    {\n        _9143 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _9143 = _9136;\n    }\n    bool _9152;\n    if (!_9143)\n    {\n        _9152 = dot(seen, _9132.direction) > 0.0;\n    }\n    else\n    {\n        _9152 = _9143;\n    }\n    bool _9161;\n    if (!_9152)\n    {\n        _9161 = dot(coat, _9132.direction) > 0.0;\n    }\n    else\n    {\n        _9161 = _9152;\n    }\n    bool _9168;\n    if (_9161)\n    {\n        _9168 = _9132.type == 0;\n    }\n    else\n    {\n        _9168 = _9161;\n    }\n    if (_9168 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _9132.direction;\n        float _9179 = fa_shadow_factor(param_5, param_6);\n        _16643 = _9179;\n        _16641 = (_16641 * _9179) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9196;\n        if (_9161)\n        {\n            _9196 = _9132.type != 0;\n        }\n        else\n        {\n            _9196 = _9161;\n        }\n        bool _9202;\n        if (_9196)\n        {\n            _9202 = _16642 > 0.0;\n        }\n        else\n        {\n            _9202 = _9196;\n        }\n        if (_9202)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _9132.direction;\n            float _9221 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _16643 = _9221;\n            _16641 = (_16641 * _9221) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9240;\n    if (_9161)\n    {\n        _9240 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _9240 = _9161;\n    }\n    bool _9246;\n    if (_9240)\n    {\n        _9246 = _16642 > 0.0;\n    }\n    else\n    {\n        _9246 = _9240;\n    }\n    if (_9246)\n    {\n        float _9253;\n        if (_9132.type == 0)\n        {\n            _9253 = 1000000000.0;\n        }\n        else\n        {\n            _9253 = _9132._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _9132.direction;\n        float param_18 = _9253;\n        float _9271 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _16643 *= _9271;\n        _16641 *= _9271;\n    }\n    float _9284 = _16642;\n    float _9285 = _9284 * _9106;\n    _16642 = _9285;\n    vec3 _9289 = _16641;\n    vec3 _9290 = _9289 * _9106;\n    _16641 = _9290;\n    return LightSample(_9132.direction, _9290, _9285, _16643, _9132._distance, _9132.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _9361 = v - (n * dot(v, n));\n    vec3 t = _9361;\n    float _9365 = dot(_9361, _9361);\n    float l2 = _9365;\n    if (_9365 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _9375;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9375 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9375 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _9375;\n        l2 = dot(_9375, _9375);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9762;\n    if ((j == 0) || (j == 7))\n    {\n        _9762 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9772;\n        if ((j == 3) || (j == 4))\n        {\n            _9772 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9772 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9762 = _9772;\n    }\n    float _9793;\n    if ((j == 1) || (j == 2))\n    {\n        _9793 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9802;\n        if ((j == 5) || (j == 6))\n        {\n            _9802 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9802 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9793 = _9802;\n    }\n    return (pc + (ex * _9762)) + (ey * _9793);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _9410 = dot(a, a);\n    float _9414 = dot(b, b);\n    if ((_9410 < 1.0000000195414813782625560981111e-24) || (_9414 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9428 = a * inversesqrt(_9410);\n    vec3 _9433 = b * inversesqrt(_9414);\n    float _9437 = dot(_9428, _9433);\n    float _9440 = abs(_9437);\n    float g = (((((((((((0.0416471660137176513671875 * _9440) - 0.1924748718738555908203125) * _9440) + 0.4179156124591827392578125) * _9440) - 0.616057217121124267578125) * _9440) + 0.777722418308258056640625) * _9440) - 0.999542415142059326171875) * _9440) + 1.570791721343994140625;\n    if (_9437 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_9437 * _9437), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9428, _9433) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _9497 = a.z > 0.0;\n    bool _9501 = b.z > 0.0;\n    if (_9497 && _9501)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9497 != _9501)\n        {\n            vec3 _9536 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9536.z = 0.0;\n            if (_9497)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _9536;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9536;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _9536;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9536;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9585 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9611 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9637 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9663 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9585;\n    vec3 param_1 = _9611;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9611;\n    vec3 param_7 = _9637;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9637;\n    vec3 param_13 = _9663;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9663;\n    vec3 param_19 = _9585;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9831 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9849;\n    for (int k = 0; k < (2 * _9831); k++)\n    {\n        bool _9846 = k >= _9831;\n        if (_9846)\n        {\n            _9849 = k - _9831;\n        }\n        else\n        {\n            _9849 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9831 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9895 = 2 * _9849;\n            int param_4 = _9895 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9895 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9895 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9932 = bvec4(_9846);\n        vec4 param_16 = vec4(_9932.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9932.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9932.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9932.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9943 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9846)\n        {\n            vec2 _16978 = sum;\n            _16978.y = _16978.y + _9943;\n            sum = _16978;\n        }\n        else\n        {\n            vec2 _16981 = sum;\n            _16981.x = _16981.x + _9943;\n            sum = _16981;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9967 = fa_light_base(param);\n    int param_1 = _9967;\n    int param_2 = _9967 + 1;\n    int param_3 = _9967 + 2;\n    int param_4 = _9967 + 4;\n    vec4 _9989 = fa_light_texel(param_4);\n    int param_5 = _9967 + 5;\n    vec4 _9994 = fa_light_texel(param_5);\n    int param_6 = _9967 + 6;\n    vec4 _9999 = fa_light_texel(param_6);\n    float _10000 = _9999.w;\n    vec3 _10005 = fa_light_texel(param_1).xyz - world_pos;\n    bool _10007 = _10000 < 1.5;\n    bool _10014;\n    if (_10007)\n    {\n        _10014 = dot(normalize(fa_light_texel(param_3).xyz), _10005) >= 0.0;\n    }\n    else\n    {\n        _10014 = _10007;\n    }\n    if (_10014)\n    {\n        return vec3(0.0);\n    }\n    bool _10023 = (_10000 > 0.5) && _10007;\n    float _10027 = _10023 ? 1.0539000034332275390625 : 1.0;\n    vec3 _10030 = _9989.xyz;\n    float _10032 = _9989.w;\n    vec3 _10038 = _9994.xyz;\n    float _10040 = _9994.w;\n    vec3 up = _10038 * (_10040 * _10027);\n    float _10046;\n    if (_10023)\n    {\n        _10046 = (3.1415927410125732421875 * _10032) * _10032;\n    }\n    else\n    {\n        _10046 = (4.0 * _10032) * _10040;\n    }\n    if (_10000 > 1.5)\n    {\n        vec3 _10072 = cross(_10030, -_10005);\n        vec3 perp = _10072;\n        float _10076 = dot(_10072, _10072);\n        vec3 _10079;\n        if (_10076 > 1.0000000133514319600180897396058e-10)\n        {\n            _10079 = perp * inversesqrt(_10076);\n        }\n        else\n        {\n            _10079 = _10038;\n        }\n        perp = _10079;\n        up = _10079 * _10040;\n    }\n    float _10100 = max(_10046, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _10110 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _10110;\n    vec3 param_10 = n;\n    vec3 param_11 = _10005;\n    vec3 param_12 = _10110;\n    vec3 param_13 = n;\n    vec3 param_14 = _10030 * (_10032 * _10027);\n    vec3 param_15 = _10110;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _10141 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _10141;\n    vec2 param_21 = _10141 + vec2(64.0, 0.0);\n    vec4 _10151 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _10000;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _10163 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10163.x) + (((f0 * _10151.x) + ((vec3(f90) - f0) * _10151.y)) * _10163.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_10005, _10005)) + _10100) / _10100) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7792 = 1.0 / alpha;\n    return ((2.0 + _7792) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7792)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7827 = max(dot(L.nc, l), 0.0);\n    float _7833 = max(dot(L.nc, h), 0.0);\n    float _7842 = ((_7833 * _7833) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7842) * _7842)) * (0.5 / max(mix((2.0 * _7827) * L.coat_ndv, _7827 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7827)) * _7827;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _10200;\n    if (L.sheen_on)\n    {\n        _10200 = L.sheen_scale;\n    }\n    else\n    {\n        _10200 = 1.0;\n    }\n    vec3 result = base * (L.keep * _10200);\n    vec3 _10213 = normalize(l + v);\n    int param = li;\n    vec3 _10224 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10233 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10213), 0.0);\n        float param_3 = _10233;\n        float param_4 = ndv;\n        result += ((L.sheen * _10224) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10233)) * _10233) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _10213;\n        float param_8 = max(dot(v, _10213), 0.0);\n        result += (_10224 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7695 = tdh / at;\n    float _7699 = bdh / ab;\n    float _7711 = ((_7695 * _7695) + (_7699 * _7699)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7711) * _7711);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7895 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7899 = max(_7895 * 0.25, 1.0);\n    float _7921 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7925 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7921) * pow(sqrt(max(1.0 - (_7921 * _7921), 0.0)), _7895)) * (_7895 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7925) * pow(sqrt(max(1.0 - (_7925 * _7925), 0.0)), _7899)) * (_7899 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7972 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7985 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8051 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _8051) * _8051);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7985 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7972);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7985;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7985 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7972, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7972));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(ivec2 p, ivec2 size, float d)\n{\n    ivec2 _5351 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5358 = texelFetch(fa_screen_tex_fa_shadow_smp, _5351, 0);\n    float _5364 = abs(d - _5358.x);\n    if ((_5358.w > 0.5) && (_5364 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5364;\n        fa_rt_many_px = _5351;\n    }\n}\n\nvec3 fa_rt_many(vec3 world, vec3 diffuse_color, vec3 spec_color)\n{\n    vec4 _5381 = vec4(world, 1.0);\n    vec2 _5400 = vec2(dot(fa_mesh_fs_params[26], _5381), dot(fa_mesh_fs_params[27], _5381)) / vec2(max(dot(fa_mesh_fs_params[28], _5381), 9.9999997473787516355514526367188e-05));\n    float _5409;\n    if (fa_mesh_fs_params[24].y > 0.5)\n    {\n        _5409 = (_5400.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5409 = 0.5 - (_5400.y * 0.5);\n    }\n    ivec2 _5427 = ivec2(fa_mesh_fs_params[24].zw);\n    ivec2 _5438 = clamp(ivec2(vec2((_5400.x * 0.5) + 0.5, _5409) * fa_mesh_fs_params[24].zw), ivec2(0), _5427 - ivec2(1));\n    float _5447 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    ivec2 param = _5438;\n    ivec2 param_1 = _5427;\n    float param_2 = _5447;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5447)))\n    {\n        ivec2 param_3 = _5438 + ivec2(-1, 0);\n        ivec2 param_4 = _5427;\n        float param_5 = _5447;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        ivec2 param_6 = _5438 + ivec2(1, 0);\n        ivec2 param_7 = _5427;\n        float param_8 = _5447;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        ivec2 param_9 = _5438 + ivec2(0, -1);\n        ivec2 param_10 = _5427;\n        float param_11 = _5447;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        ivec2 param_12 = _5438 + ivec2(0, 1);\n        ivec2 param_13 = _5427;\n        float param_14 = _5447;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        ivec2 param_15 = _5438 + ivec2(-1);\n        ivec2 param_16 = _5427;\n        float param_17 = _5447;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        ivec2 param_18 = _5438 + ivec2(1, -1);\n        ivec2 param_19 = _5427;\n        float param_20 = _5447;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        ivec2 param_21 = _5438 + ivec2(-1, 1);\n        ivec2 param_22 = _5427;\n        float param_23 = _5447;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        ivec2 param_24 = _5438 + ivec2(1);\n        ivec2 param_25 = _5427;\n        float param_26 = _5447;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        ivec2 param_27 = _5438 + ivec2(-2, 0);\n        ivec2 param_28 = _5427;\n        float param_29 = _5447;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        ivec2 param_30 = _5438 + ivec2(2, 0);\n        ivec2 param_31 = _5427;\n        float param_32 = _5447;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        ivec2 param_33 = _5438 + ivec2(0, -2);\n        ivec2 param_34 = _5427;\n        float param_35 = _5447;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        ivec2 param_36 = _5438 + ivec2(0, 2);\n        ivec2 param_37 = _5427;\n        float param_38 = _5447;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        ivec2 param_39 = _5438 + ivec2(-2);\n        ivec2 param_40 = _5427;\n        float param_41 = _5447;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        ivec2 param_42 = _5438 + ivec2(2, -2);\n        ivec2 param_43 = _5427;\n        float param_44 = _5447;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        ivec2 param_45 = _5438 + ivec2(-2, 2);\n        ivec2 param_46 = _5427;\n        float param_47 = _5447;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        ivec2 param_48 = _5438 + ivec2(2);\n        ivec2 param_49 = _5427;\n        float param_50 = _5447;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        ivec2 param_51 = _5438 + ivec2(-3, 0);\n        ivec2 param_52 = _5427;\n        float param_53 = _5447;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        ivec2 param_54 = _5438 + ivec2(3, 0);\n        ivec2 param_55 = _5427;\n        float param_56 = _5447;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        ivec2 param_57 = _5438 + ivec2(0, -3);\n        ivec2 param_58 = _5427;\n        float param_59 = _5447;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        ivec2 param_60 = _5438 + ivec2(0, 3);\n        ivec2 param_61 = _5427;\n        float param_62 = _5447;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return vec3(0.0);\n    }\n    int _5661 = _5427.x;\n    return (diffuse_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(2 * _5661, 0), 0).xyz) + (spec_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(_5661, 0), 0).yzw);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6960 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6963 = _6960.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6963 * _6963, exp2((-9.27999973297119140625) * ndv)) * _6963) + _6960.y)) + _6960.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6395 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6402 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6409 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6415 = dot(bx.xyz, d);\n    float _6419 = dot(by.xyz, d);\n    float _6423 = dot(bz.xyz, d);\n    float _6429;\n    if (_6415 > 9.9999999747524270787835121154785e-07)\n    {\n        _6429 = (1.0 - _6395) / _6415;\n    }\n    else\n    {\n        float _6443;\n        if (_6415 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6443 = ((-1.0) - _6395) / _6415;\n        }\n        else\n        {\n            _6443 = 1000000015047466219876688855040.0;\n        }\n        _6429 = _6443;\n    }\n    float tx = _6429;\n    float _6460;\n    if (_6419 > 9.9999999747524270787835121154785e-07)\n    {\n        _6460 = (1.0 - _6402) / _6419;\n    }\n    else\n    {\n        float _6473;\n        if (_6419 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6473 = ((-1.0) - _6402) / _6419;\n        }\n        else\n        {\n            _6473 = 1000000015047466219876688855040.0;\n        }\n        _6460 = _6473;\n    }\n    float ty = _6460;\n    float _6489;\n    if (_6423 > 9.9999999747524270787835121154785e-07)\n    {\n        _6489 = (1.0 - _6409) / _6423;\n    }\n    else\n    {\n        float _6502;\n        if (_6423 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6502 = ((-1.0) - _6409) / _6423;\n        }\n        else\n        {\n            _6502 = 1000000015047466219876688855040.0;\n        }\n        _6489 = _6502;\n    }\n    float _6514 = tx;\n    float _6517 = (_6514 > 0.0) ? _6514 : 1000000015047466219876688855040.0;\n    tx = _6517;\n    float _6518 = ty;\n    float _6521 = (_6518 > 0.0) ? _6518 : 1000000015047466219876688855040.0;\n    ty = _6521;\n    float _6531 = min(_6517, min(_6521, (_6489 > 0.0) ? _6489 : 1000000015047466219876688855040.0));\n    if (_6531 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6547 = (fa_world_pos + (d * _6531)) - posw.xyz;\n    vec3 _6552;\n    if (dot(_6547, _6547) > 1.0000000133514319600180897396058e-10)\n    {\n        _6552 = normalize(_6547);\n    }\n    else\n    {\n        _6552 = d;\n    }\n    return _6552;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _6228;\n    if (lv == 0)\n    {\n        _6228 = 0.0;\n    }\n    else\n    {\n        _6228 = res + 2.0;\n    }\n    float _6238;\n    if (lv == 0)\n    {\n        _6238 = 0.0;\n    }\n    else\n    {\n        _6238 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_6228, _6238)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _6284;\n    if (res > 64.5)\n    {\n        _6284 = 5.0;\n    }\n    else\n    {\n        _6284 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6299 = clamp(rough, 0.0, 1.0) * (_6284 - 1.0);\n    int _6306 = int(min(floor(_6299), _6284 - 2.0));\n    float _6311 = _6299 - float(_6306);\n    vec3 param = d;\n    vec2 _6315 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6306;\n    vec2 param_4 = _6315;\n    vec3 _6325 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6311 < 0.00200000009499490261077880859375)\n    {\n        return _6325;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6306 + 1;\n    vec2 param_8 = _6315;\n    return mix(_6325, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_6311));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6578 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6582 = _6578 > 0.0005000000237487256526947021484375;\n    bool _6588;\n    if (_6582)\n    {\n        _6588 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6588 = _6582;\n    }\n    if (_6588)\n    {\n        float _6594 = rough * rough;\n        float _6623 = 0.60000002384185791015625 * _6594;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6594)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6623, 0.0500000007450580596923828125 + _6623, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6594 * 0.60000002384185791015625)) * _6578;\n    }\n    vec4 _6687;\n    vec4 _6708;\n    vec4 _6722;\n    vec4 _6736;\n    vec4 _6750;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6578;\n        bool _6677;\n        if (_6582)\n        {\n            _6677 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6677 = _6582;\n        }\n        bool run = _6677;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6687 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6687 = fa_mesh_fs_params[47];\n            }\n            origin = _6687.xy;\n            res = _6687.z;\n            wgt = _6687.w;\n            run = _6687.w > 0.0;\n            if (t == 1)\n            {\n                _6708 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6708 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6722 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6722 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6736 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6736 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6750 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6750 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6708;\n                vec4 param_2 = _6722;\n                vec4 param_3 = _6736;\n                vec4 param_4 = _6750;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _7515 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7515, _7515) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_7515), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7543;\n            if (L.aniso >= 0.0)\n            {\n                _7543 = L.b;\n            }\n            else\n            {\n                _7543 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7543, v), _7543), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7574 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7574.x) + (vec3(L.f90) * _7574.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7644 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7644.x) + _7644.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(vec3 n, float roughness)\n{\n    float _14179 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_14179 > 0.0))\n    {\n        return 1.0;\n    }\n    vec3 param = n;\n    return mix(1.0, clamp((dot(fa_pv_light, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / max(dot(fa_ambient_light(param), vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _14179);\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _8511 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _8515 = fa_xm_origin(param_1);\n    vec2 _8521 = (uv * _8511) - vec2(0.5);\n    vec2 _8524 = fract(_8521);\n    vec2 _8527 = floor(_8521);\n    vec2 param_2 = _8511;\n    vec2 param_3 = _8515;\n    vec2 param_4 = _8527;\n    vec2 param_5 = _8511;\n    vec2 param_6 = _8515;\n    vec2 param_7 = _8527 + vec2(1.0, 0.0);\n    vec2 param_8 = _8511;\n    vec2 param_9 = _8515;\n    vec2 param_10 = _8527 + vec2(0.0, 1.0);\n    vec2 param_11 = _8511;\n    vec2 param_12 = _8515;\n    vec2 param_13 = _8527 + vec2(1.0);\n    vec3 _8569 = vec3(_8524.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8569), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8569), vec3(_8524.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8588 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8592 = clamp(lod, 0.0, _8588);\n    int _8596 = int(floor(_8592));\n    int param = _8596;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8606 = float(_8596);\n    float _8607 = _8592 - _8606;\n    bool _8609 = _8607 > 0.001000000047497451305389404296875;\n    bool _8616;\n    if (_8609)\n    {\n        _8616 = _8606 < _8588;\n    }\n    else\n    {\n        _8616 = _8609;\n    }\n    if (_8616)\n    {\n        int param_2 = _8596 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8607));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8642 = fa_env_brdf(param, param_1);\n    vec3 _8666 = ((vec3(1.0) - clamp((f0 * _8642.x) + (vec3(f90) * _8642.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8666;\n    float _8672 = max(s.thickness, 0.0);\n    bool _8677 = _8672 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8677)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8672);\n    }\n    bool _8702 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8708;\n    if (_8702)\n    {\n        _8708 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8708 = _8702;\n    }\n    bool _8715;\n    if (!_8708)\n    {\n        _8715 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8715 = _8708;\n    }\n    if (_8715)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8730 = vec4(fa_world_pos, 1.0);\n    float _8735 = dot(fa_mesh_fs_params[28], _8730);\n    vec2 uv0 = vec2(0.5);\n    if (_8735 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8753 = vec2(dot(fa_mesh_fs_params[26], _8730), dot(fa_mesh_fs_params[27], _8730)) / vec2(_8735);\n        float _8761;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8761 = (_8753.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8761 = 0.5 - (_8753.y * 0.5);\n        }\n        uv0 = vec2((_8753.x * 0.5) + 0.5, _8761);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8782 = fa_xm_size(param_2);\n        vec2 _8790 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8782);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8790), 0).w > 0.5)\n        {\n            int _8810 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8832 = abs(dx) > _8810;\n                    bool _8840;\n                    if (!_8832)\n                    {\n                        _8840 = abs(dy) > _8810;\n                    }\n                    else\n                    {\n                        _8840 = _8832;\n                    }\n                    if (_8840)\n                    {\n                        continue;\n                    }\n                    vec4 _8861 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8790 + vec2(float(dx), float(dy)), vec2(0.0), _8782 - vec2(1.0))), 0);\n                    if (_8861.w > 0.5)\n                    {\n                        acc += _8861.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8666 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8677)\n    {\n        vec4 _8909 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8672), 1.0);\n        float _8914 = dot(fa_mesh_fs_params[28], _8909);\n        uv = vec2(0.5);\n        if (_8914 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8931 = vec2(dot(fa_mesh_fs_params[26], _8909), dot(fa_mesh_fs_params[27], _8909)) / vec2(_8914);\n            float _8939;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8939 = (_8931.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8939 = 0.5 - (_8931.y * 0.5);\n            }\n            uv = vec2((_8931.x * 0.5) + 0.5, _8939);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4955 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4958;\n            if (_4955 == 0)\n            {\n                _4958 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4966;\n                if (_4955 == 1)\n                {\n                    _4966 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4974;\n                    if (_4955 == 2)\n                    {\n                        _4974 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4982;\n                        if (_4955 == 3)\n                        {\n                            _4982 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4992 = bvec3(_4955 == 4);\n                            _4982 = vec3(_4992.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4992.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4992.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4974 = _4982;\n                    }\n                    _4966 = _4974;\n                }\n                _4958 = _4966;\n            }\n            paint = mix(_4958, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _5014 = int(fa_shadows[25].x + 0.5);\n    float _5024 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint_1 = vec3(0.3499999940395355224609375);\n    bool _5027 = _5014 > 0;\n    bool _5036;\n    if (_5027)\n    {\n        int param = _5014 - 1;\n        _5036 = _5024 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5036 = _5027;\n    }\n    if (_5036)\n    {\n        tint_1 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5040 = _5014 > 1;\n        bool _5047;\n        if (_5040)\n        {\n            _5047 = _5024 > fa_shadows[24].x;\n        }\n        else\n        {\n            _5047 = _5040;\n        }\n        if (_5047)\n        {\n            tint_1 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5051 = _5014 > 2;\n        bool _5058;\n        if (_5051)\n        {\n            _5058 = _5024 > fa_shadows[24].y;\n        }\n        else\n        {\n            _5058 = _5051;\n        }\n        if (_5058)\n        {\n            tint_1 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5062 = _5014 > 3;\n        bool _5069;\n        if (_5062)\n        {\n            _5069 = _5024 > fa_shadows[24].z;\n        }\n        else\n        {\n            _5069 = _5062;\n        }\n        if (_5069)\n        {\n            tint_1 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint_1, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _14231 = int(fa_pv_info.x + 0.5);\n    vec3 _14235;\n    if (_14231 == 0)\n    {\n        _14235 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _14242;\n        if (_14231 == 1)\n        {\n            _14242 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _14252 = bvec3(_14231 == 2);\n            _14242 = vec3(_14252.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _14252.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _14252.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _14235 = _14242;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _14235 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _10771 = ivec2(frag) & ivec2(3);\n    int _10774 = _10771.x;\n    int _10777 = _10771.y;\n    int _10778 = _10777 & 1;\n    int _10791 = _10777 >> 1;\n    return (float((4 * ((2 * ((_10774 & 1) ^ _10778)) + _10778)) + ((2 * ((_10774 >> 1) ^ _10791)) + _10791)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _10814 = fa_mesh_fs_params[55].z > 0.5;\n    if (_10814)\n    {\n        vec3 param = c;\n        vec3 _10819 = fa_linear_to_srgb(param);\n        c = _10819;\n    }\n    float _10824 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _10829;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _10839;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _10839 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _10839 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_10839, 0.0);\n        _10829 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10829 = 0.5;\n    }\n    c = floor((c * _10824) + vec3(_10829)) / vec3(_10824);\n    if (_10814)\n    {\n        vec3 param_2 = c;\n        vec3 _10869 = fa_srgb_to_linear(param_2);\n        c = _10869;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _16109 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _16109 = -_16109;\n    }\n    vec2 param = fa_uv;\n    vec2 _15138 = fa_retro_uv(param);\n    bool _15145 = fa_mesh_fs_params[71].x > 0.0;\n    bool _15153;\n    if (_15145)\n    {\n        _15153 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _15153 = _15145;\n    }\n    vec4 _15154;\n    if (_15153)\n    {\n        _15154 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _15154 = fa_mesh_fs_params[0];\n    }\n    vec3 _15166 = normalize(_15154.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _16109, fa_world_tangent, _15138, fa_vertex_color, _15166, gl_FrontFacing);\n    Surface _15174 = fa_standard_surface(param_2);\n    vec3 _16140 = _15174.albedo;\n    float _16141 = _15174.alpha;\n    vec3 _16142 = _15174.normal;\n    float _16143 = _15174.metallic;\n    float _16144 = _15174.roughness;\n    float _16145 = _15174.occlusion;\n    vec3 _16146 = _15174.emission;\n    float _16147 = _15174.clearcoat;\n    float _16148 = _15174.clearcoat_roughness;\n    vec3 _16149 = _15174.sheen_color;\n    float _16150 = _15174.sheen_roughness;\n    float _16151 = _15174.anisotropy;\n    float _16152 = _15174.anisotropy_rotation;\n    float _16153 = _15174.specular;\n    float _16154 = _15174.ior;\n    vec3 _16155 = _15174.specular_color;\n    float _16156 = _15174.transmission;\n    float _16157 = _15174.thickness;\n    vec3 _16158 = _15174.attenuation_color;\n    float _16159 = _15174.attenuation_distance;\n    float _16160 = _15174.hair;\n    float _16161 = _15174.hair_shift;\n    float _16162 = _15174.hair_secondary_shift;\n    vec3 _16163 = _15174.hair_secondary_color;\n    float _16164 = _15174.hair_wrap;\n    vec2 _16165 = _15174.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _16109, fa_world_tangent, _15138, fa_vertex_color, _15166, gl_FrontFacing);\n    Surface param_4 = _15174;\n    surface(param_3, param_4);\n    _16140 = param_4.albedo;\n    _16141 = param_4.alpha;\n    _16142 = param_4.normal;\n    _16143 = param_4.metallic;\n    _16144 = param_4.roughness;\n    _16145 = param_4.occlusion;\n    _16146 = param_4.emission;\n    _16147 = param_4.clearcoat;\n    _16148 = param_4.clearcoat_roughness;\n    _16149 = param_4.sheen_color;\n    _16150 = param_4.sheen_roughness;\n    _16151 = param_4.anisotropy;\n    _16152 = param_4.anisotropy_rotation;\n    _16153 = param_4.specular;\n    _16154 = param_4.ior;\n    _16155 = param_4.specular_color;\n    _16156 = param_4.transmission;\n    _16157 = param_4.thickness;\n    _16158 = param_4.attenuation_color;\n    _16159 = param_4.attenuation_distance;\n    _16160 = param_4.hair;\n    _16161 = param_4.hair_shift;\n    _16162 = param_4.hair_secondary_shift;\n    _16163 = param_4.hair_secondary_color;\n    _16164 = param_4.hair_wrap;\n    _16165 = param_4.hair_flow;\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        vec3 param_5 = fa_world_pos;\n        Surface param_6 = Surface(_16140, _16141, _16142, _16143, _16144, _16145, _16146, _16147, _16148, _16149, _16150, _16151, _16152, _16153, _16154, _16155, _16156, _16157, _16158, _16159, _16160, _16161, _16162, _16163, _16164, _16165);\n        fa_ground_blend(param_5, param_6);\n        _16140 = param_6.albedo;\n        _16141 = param_6.alpha;\n        _16142 = param_6.normal;\n        _16143 = param_6.metallic;\n        _16144 = param_6.roughness;\n        _16145 = param_6.occlusion;\n        _16146 = param_6.emission;\n        _16147 = param_6.clearcoat;\n        _16148 = param_6.clearcoat_roughness;\n        _16149 = param_6.sheen_color;\n        _16150 = param_6.sheen_roughness;\n        _16151 = param_6.anisotropy;\n        _16152 = param_6.anisotropy_rotation;\n        _16153 = param_6.specular;\n        _16154 = param_6.ior;\n        _16155 = param_6.specular_color;\n        _16156 = param_6.transmission;\n        _16157 = param_6.thickness;\n        _16158 = param_6.attenuation_color;\n        _16159 = param_6.attenuation_distance;\n        _16160 = param_6.hair;\n        _16161 = param_6.hair_shift;\n        _16162 = param_6.hair_secondary_shift;\n        _16163 = param_6.hair_secondary_color;\n        _16164 = param_6.hair_wrap;\n        _16165 = param_6.hair_flow;\n    }\n    vec3 param_7 = fa_world_pos;\n    vec3 param_8 = _16109;\n    vec3 param_9 = _16140;\n    vec3 param_10 = _16142;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _16140 = param_9;\n    _16142 = param_10;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_11 = Surface(_16140, _16141, _16142, _16143, _16144, _16145, _16146, _16147, _16148, _16149, _16150, _16151, _16152, _16153, _16154, _16155, _16156, _16157, _16158, _16159, _16160, _16161, _16162, _16163, _16164, _16165);\n        vec3 param_12 = _16109;\n        fa_apply_weather(param_11, param_12);\n        _16140 = param_11.albedo;\n        _16141 = param_11.alpha;\n        _16142 = param_11.normal;\n        _16143 = param_11.metallic;\n        _16144 = param_11.roughness;\n        _16145 = param_11.occlusion;\n        _16146 = param_11.emission;\n        _16147 = param_11.clearcoat;\n        _16148 = param_11.clearcoat_roughness;\n        _16149 = param_11.sheen_color;\n        _16150 = param_11.sheen_roughness;\n        _16151 = param_11.anisotropy;\n        _16152 = param_11.anisotropy_rotation;\n        _16153 = param_11.specular;\n        _16154 = param_11.ior;\n        _16155 = param_11.specular_color;\n        _16156 = param_11.transmission;\n        _16157 = param_11.thickness;\n        _16158 = param_11.attenuation_color;\n        _16159 = param_11.attenuation_distance;\n        _16160 = param_11.hair;\n        _16161 = param_11.hair_shift;\n        _16162 = param_11.hair_secondary_shift;\n        _16163 = param_11.hair_secondary_color;\n        _16164 = param_11.hair_wrap;\n        _16165 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _16140;\n    }\n    else\n    {\n        vec3 _15238 = normalize(_16142);\n        bool _15244 = fa_mesh_fs_params[54].y > 0.5;\n        bool _15250;\n        if (_15244)\n        {\n            _15250 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _15250 = _15244;\n        }\n        if (_15250)\n        {\n            vec3 param_13 = _15238;\n            vec3 param_14 = _15166;\n            fa_pv_apply(param_13, param_14);\n        }\n        float _15261 = clamp(_16143, 0.0, 1.0);\n        float _15265 = clamp(_16144, 0.0500000007450580596923828125, 1.0);\n        float _15269 = _15265 * _15265;\n        float _15273 = _15269 * _15269;\n        float _15278 = max(dot(_15238, _15166), 9.9999997473787516355514526367188e-05);\n        float _15284 = 1.0 - _15261;\n        float _15285 = clamp(_16156, 0.0, 1.0) * _15284;\n        vec3 _15294 = (_16140 * _15284) * (1.0 - _15285);\n        vec3 _15301 = mix(vec3(0.039999999105930328369140625), _16140, vec3(_15261));\n        vec3 f0 = _15301;\n        SurfaceInput param_15 = SurfaceInput(fa_world_pos, _16109, fa_world_tangent, _15138, fa_vertex_color, _15166, gl_FrontFacing);\n        Surface param_16 = Surface(_16140, _16141, _16142, _16143, _16144, _16145, _16146, _16147, _16148, _16149, _16150, _16151, _16152, _16153, _16154, _16155, _16156, _16157, _16158, _16159, _16160, _16161, _16162, _16163, _16164, _16165);\n        vec3 param_17 = _15238;\n        vec3 param_18 = _15166;\n        float param_19 = _15261;\n        float param_20 = _15265;\n        vec3 param_21 = _15301;\n        FaLayers _15317 = fa_layers_setup(param_15, param_16, param_17, param_18, param_19, param_20, param_21);\n        f0 = param_21;\n        vec3 param_22 = _15238;\n        vec3 lit = (fa_indirect_diffuse(param_22) * _15294) * _16145;\n        if (_15317.on)\n        {\n            lit *= _15317.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (fa_mesh_fs_params[53].z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        vec3 _15415;\n        float _15486;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_23 = ln;\n            int _15358 = fa_cl_light(param_23);\n            int param_24 = _15358;\n            if (fa_baked_keep(param_24) <= 0.0)\n            {\n                continue;\n            }\n            bool _15372 = (fa_mesh_fs_params[53].z > 0.5) && (ln >= fa_cl_ndir);\n            bool _15379;\n            if (_15372)\n            {\n                int param_25 = _15358;\n                _15379 = !fa_light_looped(param_25);\n            }\n            else\n            {\n                _15379 = _15372;\n            }\n            if (_15379)\n            {\n                continue;\n            }\n            vec3 sgn = _16109;\n            bool _15388 = fa_mesh_fs_params[59].x > 0.0;\n            bool _15395;\n            if (_15388)\n            {\n                int param_26 = _15358;\n                _15395 = fa_light_type(param_26) < 2.5;\n            }\n            else\n            {\n                _15395 = _15388;\n            }\n            if (_15395)\n            {\n                int param_27 = _15358;\n                vec3 param_28 = fa_world_pos;\n                vec3 param_29 = _16109;\n                sgn = fa_leaf_shadow_normal(param_27, param_28, param_29);\n            }\n            bool _15414;\n            if (_15317.on)\n            {\n                _15414 = _15317.coat > 0.0;\n            }\n            else\n            {\n                _15414 = _15317.on;\n            }\n            if (_15414)\n            {\n                _15415 = _15317.nc;\n            }\n            else\n            {\n                _15415 = _15238;\n            }\n            bool _15435;\n            if (!_15388)\n            {\n                _15435 = _15317.on && _15317.hair_on;\n            }\n            else\n            {\n                _15435 = _15388;\n            }\n            int param_30 = _15358;\n            vec3 param_31 = fa_world_pos;\n            vec3 param_32 = sgn;\n            vec3 param_33 = _15238;\n            vec3 param_34 = _15415;\n            bool param_35 = _15435;\n            LightSample _15450 = fa_light_shadowed(param_30, param_31, param_32, param_33, param_34, param_35);\n            float _15457 = dot(_15238, _15450.direction);\n            float _15458 = max(_15457, 0.0);\n            float _15464 = _15450.attenuation * _15450.shadow;\n            vec3 _15469 = normalize(_15450.direction + _15166);\n            float _15474 = max(dot(_15238, _15469), 0.0);\n            float _15479 = max(dot(_15166, _15469), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_15317.on)\n                {\n                    _15486 = _15317.f90;\n                }\n                else\n                {\n                    _15486 = 1.0;\n                }\n                int param_36 = _15358;\n                vec3 param_37 = fa_world_pos;\n                vec3 param_38 = _15238;\n                vec3 param_39 = _15166;\n                vec3 param_40 = _15294;\n                vec3 param_41 = f0;\n                float param_42 = _15486;\n                float param_43 = _15265;\n                float param_44 = _15278;\n                float param_45 = _15464;\n                vec3 area = fa_area_shade(param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                if (_15317.on)\n                {\n                    FaLayers param_46 = _15317;\n                    vec3 param_47 = area;\n                    int param_48 = _15358;\n                    vec3 param_49 = _15238;\n                    vec3 param_50 = _15166;\n                    vec3 param_51 = _15450.direction;\n                    float param_52 = _15278;\n                    float param_53 = _15464;\n                    area = fa_area_layers(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_15317.on)\n                {\n                    FaLayers param_54 = _15317;\n                    vec3 param_55 = _15294;\n                    vec3 param_56 = f0;\n                    vec3 param_57 = _15238;\n                    vec3 param_58 = _15166;\n                    vec3 param_59 = _15450.direction;\n                    vec3 param_60 = _15469;\n                    float param_61 = _15458;\n                    float param_62 = _15278;\n                    float param_63 = _15474;\n                    float param_64 = _15479;\n                    float param_65 = _15269;\n                    float param_66 = _15273;\n                    int param_67 = _15358;\n                    lit += (fa_layers_light(param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66) * ((fa_light_rgb(param_67) * fa_light_tint) * _15464));\n                }\n                else\n                {\n                    float _15590 = ((_15474 * _15474) * (_15273 - 1.0)) + 1.0;\n                    int param_68 = _15358;\n                    lit += (((_15294 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _15479, 5.0))) * (((_15273 / ((3.1415927410125732421875 * _15590) * _15590)) * (0.5 / max(mix((2.0 * _15458) * _15278, _15458 + _15278, _15269), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _15458))) * (fa_light_rgb(param_68) * fa_light_tint)) * (_15458 * _15464));\n                }\n            }\n            if (_15388 && (!fa_light_is_area))\n            {\n                float _15658 = clamp(-_15457, 0.0, 1.0);\n                if (_15658 > 0.0)\n                {\n                    int param_69 = _15358;\n                    lit += (((_15294 * fa_mesh_fs_params[60].xyz) * (fa_light_rgb(param_69) * fa_light_tint)) * (((_15464 * _15658) * pow(clamp(dot(_15166, -_15450.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[59].y)) * fa_mesh_fs_params[59].x));\n                }\n            }\n        }\n        if (fa_mesh_fs_params[53].z > 0.5)\n        {\n            vec3 param_70 = fa_world_pos;\n            vec3 param_71 = _15294;\n            vec3 param_72 = max(f0, vec3(0.039999999105930328369140625));\n            vec3 _15709 = fa_rt_many(param_70, param_71, param_72);\n            lit += _15709;\n        }\n        FaLayers param_73 = _15317;\n        vec3 param_74 = _15238;\n        vec3 param_75 = _15166;\n        vec3 param_76 = f0;\n        float param_77 = _15265;\n        float param_78 = _16145;\n        vec3 param_79 = _15238;\n        float param_80 = _15265;\n        lit += (fa_layers_ibl(param_73, param_74, param_75, param_76, param_77, param_78) * fa_pv_reflect(param_79, param_80));\n        if (_15285 > 0.0)\n        {\n            float _15740;\n            if (_15317.on)\n            {\n                _15740 = _15317.f90;\n            }\n            else\n            {\n                _15740 = 1.0;\n            }\n            float _15748;\n            if (_15317.on)\n            {\n                _15748 = _15317.base_scale;\n            }\n            else\n            {\n                _15748 = 1.0;\n            }\n            Surface param_81 = Surface(_16140, _16141, _16142, _16143, _16144, _16145, _16146, _16147, _16148, _16149, _16150, _16151, _16152, _16153, _16154, _16155, _16156, _16157, _16158, _16159, _16160, _16161, _16162, _16163, _16164, _16165);\n            vec3 param_82 = _15238;\n            vec3 param_83 = _15166;\n            float param_84 = _15265;\n            vec3 param_85 = f0;\n            float param_86 = _15740;\n            float param_87 = _15748;\n            float param_88 = _15285;\n            float param_89 = fa_tr_blend;\n            vec3 _15772 = fa_transmitted(param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89);\n            fa_tr_blend = param_89;\n            lit += _15772;\n        }\n        result = lit;\n    }\n    vec3 _15779 = result;\n    vec3 _15780 = _15779 + _16146;\n    result = _15780;\n    vec3 param_90 = _15780;\n    vec3 param_91 = fa_world_pos;\n    vec3 _15786 = fa_shadow_debug(param_90, param_91);\n    result = _15786;\n    vec3 param_92 = _15786;\n    result = fa_pv_debug(param_92);\n    bool _15792 = fa_mesh_fs_params[7].w > 0.0;\n    bool _15799;\n    if (!_15792)\n    {\n        _15799 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _15799 = _15792;\n    }\n    if (_15799)\n    {\n        bool _15815;\n        if (_15145)\n        {\n            _15815 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _15815 = _15145;\n        }\n        vec4 _15816;\n        if (_15815)\n        {\n            _15816 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _15816 = fa_mesh_fs_params[0];\n        }\n        vec3 _15826 = fa_world_pos - _15816.xyz;\n        float _15832 = dot(_15826, fa_mesh_fs_params[9].xyz);\n        bool _15836 = fa_mesh_fs_params[9].w > 0.5;\n        float _15837;\n        if (_15836)\n        {\n            _15837 = _15832;\n        }\n        else\n        {\n            _15837 = length(_15826);\n        }\n        float _15849 = _15837 - fa_mesh_fs_params[8].x;\n        if (_15849 > 0.0)\n        {\n            float _15858 = fa_mesh_fs_params[7].w * _15849;\n            float tau = _15858 * _15858;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _15874;\n                if (_15836)\n                {\n                    _15874 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _15832);\n                }\n                else\n                {\n                    bool _15894;\n                    if (_15145)\n                    {\n                        _15894 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _15894 = _15145;\n                    }\n                    vec4 _15895;\n                    if (_15894)\n                    {\n                        _15895 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _15895 = fa_mesh_fs_params[0];\n                    }\n                    _15874 = _15895.y;\n                }\n                float _15914 = mix(_15874, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _15837, 0.0, 1.0));\n                float _15918 = fa_world_pos.y - _15914;\n                float _15923 = _15914 - fa_mesh_fs_params[8].z;\n                float _15928 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _15931 = _15923 <= 0.0;\n                bool _15932 = !_15931;\n                bool _15938;\n                if (_15932)\n                {\n                    _15938 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15938 = _15931;\n                }\n                float _15939;\n                if (_15938)\n                {\n                    _15939 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _15939 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _15923, 80.0));\n                }\n                bool _15966;\n                if (_15932)\n                {\n                    _15966 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15966 = _15931;\n                }\n                float _15967;\n                if (_15966)\n                {\n                    _15967 = fa_mesh_fs_params[8].y * _15923;\n                }\n                else\n                {\n                    _15967 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _15923, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _15992 = _15928 <= 0.0;\n                bool _15999;\n                if (!_15992)\n                {\n                    _15999 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15999 = _15992;\n                }\n                float _16000;\n                if (_15999)\n                {\n                    _16000 = fa_mesh_fs_params[8].y * _15928;\n                }\n                else\n                {\n                    _16000 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _15928, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _16027;\n                if (abs(_15918) < 0.001000000047497451305389404296875)\n                {\n                    _16027 = _15939;\n                }\n                else\n                {\n                    _16027 = (_16000 - _15967) / _15918;\n                }\n                tau += (_15849 * max(_16027, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_15837 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _16080 = 1.0 - fa_tr_blend;\n        result /= vec3(_16080);\n        _16141 *= _16080;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_93 = result;\n        vec3 _16097 = fa_retro_depth(param_93);\n        result = _16097;\n    }\n    fa_frag_color = vec4(result, _16141);\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_976",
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
            "inst_name": "_2672",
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
            "inst_name": "_10301",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_976",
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
            "inst_name": "_2672",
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
            "inst_name": "_10301",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_976",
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
            "inst_name": "_2672",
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
            "inst_name": "_10301",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_976",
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
            "inst_name": "_2672",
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
            "inst_name": "_10301",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_material[1];\nuniform vec4 fa_mesh_fs_params[72];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 8) in vec3 fa_pre_r0;\nlayout(location = 9) in vec3 fa_pre_r1;\nlayout(location = 10) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 7) in float fa_pre_depth;\nlayout(location = 11) in vec3 fa_vel_cur;\nlayout(location = 12) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _696;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _696 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _696 = uv;\n    }\n    return _696;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _228;\n    if (info.x < 0.0)\n    {\n        _228 = (-1.0) - info.x;\n    }\n    else\n    {\n        _228 = info.x;\n    }\n    int _240 = int(_228);\n    int param = _240 + (level >> 1);\n    vec4 _247 = fa_vt_texel(param);\n    vec2 _252;\n    if ((level & 1) == 0)\n    {\n        _252 = _247.xy;\n    }\n    else\n    {\n        _252 = _247.zw;\n    }\n    vec2 _271 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _274 = fract(uv);\n    vec2 _289 = min(floor((_274 * _271) * vec2(0.0078125)), ceil(_271 * vec2(0.0078125)) - vec2(1.0));\n    int _305 = (int(_252.x) + (int(_289.y) * int(_252.y))) + int(_289.x);\n    int param_1 = (_240 + 8) + (_305 >> 2);\n    vec4 _314 = fa_vt_texel(param_1);\n    int _318 = _305 & 3;\n    float _322;\n    if (_318 == 0)\n    {\n        _322 = _314.x;\n    }\n    else\n    {\n        float _330;\n        if (_318 == 1)\n        {\n            _330 = _314.y;\n        }\n        else\n        {\n            float _338;\n            if (_318 == 2)\n            {\n                _338 = _314.z;\n            }\n            else\n            {\n                _338 = _314.w;\n            }\n            _330 = _338;\n        }\n        _322 = _330;\n    }\n    float _352 = max(_322 - 1.0, 0.0);\n    float _357 = floor(_352 * 0.000244140625);\n    float _362 = _352 - (_357 * 4096.0);\n    float _367 = floor(_362 * 0.015625);\n    vec2 _383 = max(floor(info.yz * exp2(-_357)), vec2(1.0));\n    return vec4((((vec2(_362 - (_367 * 64.0), _367) * 136.0) + vec2(4.0)) + clamp((_274 * _383) - (min(floor(_289 * exp2(float(level) - _357)), ceil(_383 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _383 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _440 = dx * info.yz;\n    vec2 _445 = dy * info.yz;\n    float _449 = dot(_440, _440);\n    float _453 = dot(_445, _445);\n    float _475 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _486 = clamp((0.5 * log2(max(max(min(_449, _453), max(_449, _453) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _475);\n    float _489 = floor(_486);\n    weight = _486 - _489;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_489);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_489 + 1.0, _475));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _516 = dx * tap.zw;\n    vec2 _521 = dy * tap.zw;\n    float _529 = max(length(_516), length(_521)) * side;\n    float _533;\n    if (_529 > 4.0)\n    {\n        _533 = 4.0 / _529;\n    }\n    else\n    {\n        _533 = 1.0;\n    }\n    return vec4(_516 * _533, _521 * _533);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _575 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _581 = min(_575, vec2(128.0) - _575);\n    vec3 _596 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _606 = bvec3(min(_581.x, _581.y) < 2.0);\n    return vec4(vec3(_606.x ? vec3(0.0).x : _596.x, _606.y ? vec3(0.0).y : _596.y, _606.z ? vec3(0.0).z : _596.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _673 = fa_linear_to_srgb(param);\n        c = _673;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _681 = fa_srgb_to_linear(param_1);\n            c = _681;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _114;\n    if (i.front_facing)\n    {\n        _114 = i.world_normal;\n    }\n    else\n    {\n        _114 = -i.world_normal;\n    }\n    vec3 _138 = normalize(i.world_tangent.xyz - (_114 * dot(_114, i.world_tangent.xyz)));\n    vec3 _166 = normalize(((_138 * m.x) + ((cross(_114, _138) * i.world_tangent.w) * m.y)) + (_114 * m.z));\n    vec3 _169;\n    if (i.front_facing)\n    {\n        _169 = _166;\n    }\n    else\n    {\n        _169 = -_166;\n    }\n    return _169;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _722 = dFdx(i.uv);\n    vec2 _726 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _722;\n        vec2 param_3 = _726;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _722;\n        vec2 param_9 = _726;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _768 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _722;\n        vec2 param_13 = _726;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _779 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _768.xy, _768.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _779.xy, _779.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _838 = fa_tex_fix(param_21, param_22);\n    vec4 _1946 = base_t;\n    _1946.x = _838.x;\n    _1946.y = _838.y;\n    _1946.z = _838.z;\n    base_t = _1946;\n    vec4 _853 = (_1946 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1878 = i.world_normal;\n    vec2 _1901 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _875 = dFdx(i.uv);\n        vec2 _879 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _875;\n            vec2 param_26 = _879;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _875;\n            vec2 param_32 = _879;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _918 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _875;\n            vec2 param_36 = _879;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _929 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _918.xy, _918.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _929.xy, _929.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _988 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_988 * 2.0) - vec3(1.0);\n        bool _995 = fa_mesh_fs_params[58].w > 0.5;\n        bool _1002;\n        if (_995)\n        {\n            _1002 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _1002 = _995;\n        }\n        if (_1002)\n        {\n            _1901 = m.xy;\n        }\n        else\n        {\n            vec3 _1011 = m;\n            vec2 _1013 = _1011.xy * fa_mesh_fs_params[6].x;\n            vec3 _1955 = _1011;\n            _1955.x = _1013.x;\n            _1955.y = _1013.y;\n            m = _1955;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1955;\n            _1878 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _1027 = dFdx(i.uv);\n    vec2 _1031 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _1027;\n        vec2 param_51 = _1031;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _1027;\n        vec2 param_57 = _1031;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1070 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _1027;\n        vec2 param_61 = _1031;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1081 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1070.xy, _1070.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1081.xy, _1081.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1139 = fa_tex_fix(param_69, param_70);\n    vec4 _1959 = mrt;\n    _1959.x = _1139.x;\n    _1959.y = _1139.y;\n    _1959.z = _1139.z;\n    mrt = _1959;\n    vec2 _1165 = dFdx(i.uv);\n    vec2 _1169 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1165;\n        vec2 param_74 = _1169;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1165;\n        vec2 param_80 = _1169;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1208 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1165;\n        vec2 param_84 = _1169;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1219 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1208.xy, _1208.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1219.xy, _1219.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1279 = fa_tex_fix(param_92, param_93);\n    vec2 _1291 = dFdx(i.uv);\n    vec2 _1295 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1291;\n        vec2 param_97 = _1295;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1291;\n        vec2 param_103 = _1295;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1334 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1291;\n        vec2 param_107 = _1295;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1345 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1334.xy, _1334.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1345.xy, _1345.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1415 = fa_tex_fix(param_115, param_116);\n    float _1883 = fa_mesh_fs_params[20].x;\n    float _1884 = fa_mesh_fs_params[20].y;\n    float _1887 = fa_mesh_fs_params[20].z;\n    float _1886 = fa_mesh_fs_params[21].w;\n    float _1889 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1883 *= _1279.y;\n            _1884 *= _1279.z;\n            _1886 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1887 *= mrt.x;\n            _1889 *= mrt.w;\n        }\n    }\n    return Surface(_853.xyz, _853.w, _1878, clamp(fa_mesh_fs_params[5].x * _1139.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1139.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1279.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1415), _1883, _1884, fa_mesh_fs_params[21].xyz, _1886, _1887, fa_mesh_fs_params[20].w, _1889, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1901);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1749 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1749 = -_1749;\n    }\n    vec2 param = fa_uv;\n    vec2 _1583 = fa_retro_uv(param);\n    bool _1591 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1599;\n    if (_1591)\n    {\n        _1599 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1599 = _1591;\n    }\n    vec4 _1600;\n    if (_1599)\n    {\n        _1600 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1600 = fa_mesh_fs_params[0];\n    }\n    vec3 _1613 = normalize(_1600.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1749, fa_world_tangent, _1583, fa_vertex_color, _1613, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1749, fa_world_tangent, _1583, fa_vertex_color, _1613, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1628 = normalize(param_3.normal);\n    vec3 _1643 = normalize(vec3(dot(fa_pre_r0, _1628), dot(fa_pre_r1, _1628), dot(fa_pre_r2, _1628)));\n    float _1655 = _1643.z;\n    vec2 e = _1643.xy / vec2((abs(_1643.x) + abs(_1643.y)) + abs(_1655));\n    if (_1655 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1698 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1705;\n    if (_1698)\n    {\n        _1705 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1705 = _1698;\n    }\n    if (_1705)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_192",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_691",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_192",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_691",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_192",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_691",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_192",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_691",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
