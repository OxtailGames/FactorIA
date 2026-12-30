{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "74b704ddbeb63853ac3224e75c0ab9a9389d4f8bed5f45ef2fbf21789120c303",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _7064[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _10731;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _10731 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10731 = uv;\n    }\n    return _10731;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1928 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1935;\n    if (!_1928)\n    {\n        _1935 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1935 = _1928;\n    }\n    bool _1943;\n    if (!_1935)\n    {\n        _1943 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1943 = _1935;\n    }\n    bool _1950;\n    if (!_1943)\n    {\n        _1950 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1950 = _1943;\n    }\n    bool _1957;\n    if (!_1950)\n    {\n        _1957 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1957 = _1950;\n    }\n    if (_1957)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1967 = vec4(world_pos, 1.0);\n    float _1973 = dot(fa_mesh_fs_params[16], _1967);\n    if (!(_1973 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1995 = vec2(dot(fa_mesh_fs_params[14], _1967), dot(fa_mesh_fs_params[15], _1967)) / vec2(_1973);\n    int _1999 = int(fa_mesh_fs_params[18].x);\n    int _2003 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _2003) + clamp(int(floor(((_1995.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _2003 - 1)) * _1999)) + clamp(int(floor(((_1995.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1999 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2079 = fa_cluster_texel(param);\n    return ivec2(int(_2079.x), int(_2079.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _9046 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _9049 = fwidth(_9046);\n    bool _9052 = fa_mesh_fs_params[25].y > 0.5;\n    bool _9059;\n    if (!_9052)\n    {\n        _9059 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _9059 = _9052;\n    }\n    if (_9059)\n    {\n        fa_rt_slope = min(1.5 * _9049, 0.100000001490116119384765625 * _9046);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _9074 = fa_cluster_lookup(param);\n    fa_cl_slot = _9074.x;\n    fa_cl_local = _9074.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _10309;\n    if (info.x < 0.0)\n    {\n        _10309 = (-1.0) - info.x;\n    }\n    else\n    {\n        _10309 = info.x;\n    }\n    int _10320 = int(_10309);\n    int param = _10320 + (level >> 1);\n    vec4 _10327 = fa_vt_texel(param);\n    vec2 _10332;\n    if ((level & 1) == 0)\n    {\n        _10332 = _10327.xy;\n    }\n    else\n    {\n        _10332 = _10327.zw;\n    }\n    vec2 _10350 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _10353 = fract(uv);\n    vec2 _10367 = min(floor((_10353 * _10350) * vec2(0.0078125)), ceil(_10350 * vec2(0.0078125)) - vec2(1.0));\n    int _10383 = (int(_10332.x) + (int(_10367.y) * int(_10332.y))) + int(_10367.x);\n    int param_1 = (_10320 + 8) + (_10383 >> 2);\n    vec4 _10391 = fa_vt_texel(param_1);\n    int _10394 = _10383 & 3;\n    float _10398;\n    if (_10394 == 0)\n    {\n        _10398 = _10391.x;\n    }\n    else\n    {\n        float _10406;\n        if (_10394 == 1)\n        {\n            _10406 = _10391.y;\n        }\n        else\n        {\n            float _10414;\n            if (_10394 == 2)\n            {\n                _10414 = _10391.z;\n            }\n            else\n            {\n                _10414 = _10391.w;\n            }\n            _10406 = _10414;\n        }\n        _10398 = _10406;\n    }\n    float _10428 = max(_10398 - 1.0, 0.0);\n    float _10433 = floor(_10428 * 0.000244140625);\n    float _10438 = _10428 - (_10433 * 4096.0);\n    float _10442 = floor(_10438 * 0.015625);\n    vec2 _10458 = max(floor(info.yz * exp2(-_10433)), vec2(1.0));\n    return vec4((((vec2(_10438 - (_10442 * 64.0), _10442) * 136.0) + vec2(4.0)) + clamp((_10353 * _10458) - (min(floor(_10367 * exp2(float(level) - _10433)), ceil(_10458 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _10458 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _10511 = dx * info.yz;\n    vec2 _10516 = dy * info.yz;\n    float _10520 = dot(_10511, _10511);\n    float _10524 = dot(_10516, _10516);\n    float _10545 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10554 = clamp((0.5 * log2(max(max(min(_10520, _10524), max(_10520, _10524) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _10545);\n    float _10557 = floor(_10554);\n    weight = _10554 - _10557;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_10557);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_10557 + 1.0, _10545));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _10584 = dx * tap.zw;\n    vec2 _10589 = dy * tap.zw;\n    float _10597 = max(length(_10584), length(_10589)) * side;\n    float _10601;\n    if (_10597 > 4.0)\n    {\n        _10601 = 4.0 / _10597;\n    }\n    else\n    {\n        _10601 = 1.0;\n    }\n    return vec4(_10584 * _10601, _10589 * _10601);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _10643 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _10649 = min(_10643, vec2(128.0) - _10643);\n    vec3 _10662 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _10670 = bvec3(min(_10649.x, _10649.y) < 2.0);\n    return vec4(vec3(_10670.x ? vec3(0.0).x : _10662.x, _10670.y ? vec3(0.0).y : _10662.y, _10670.z ? vec3(0.0).z : _10662.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _10715 = fa_linear_to_srgb(param);\n        c = _10715;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _10723 = fa_srgb_to_linear(param_1);\n            c = _10723;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _777;\n    if (i.front_facing)\n    {\n        _777 = i.world_normal;\n    }\n    else\n    {\n        _777 = -i.world_normal;\n    }\n    vec3 _801 = normalize(i.world_tangent.xyz - (_777 * dot(_777, i.world_tangent.xyz)));\n    vec3 _828 = normalize(((_801 * m.x) + ((cross(_777, _801) * i.world_tangent.w) * m.y)) + (_777 * m.z));\n    vec3 _831;\n    if (i.front_facing)\n    {\n        _831 = _828;\n    }\n    else\n    {\n        _831 = -_828;\n    }\n    return _831;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _10860 = dFdx(i.uv);\n    vec2 _10864 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _10860;\n        vec2 param_3 = _10864;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _10860;\n        vec2 param_9 = _10864;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _10904 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _10860;\n        vec2 param_13 = _10864;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _10915 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _10904.xy, _10904.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _10915.xy, _10915.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _10974 = fa_tex_fix(param_21, param_22);\n    vec4 _16988 = base_t;\n    _16988.x = _10974.x;\n    _16988.y = _10974.y;\n    _16988.z = _10974.z;\n    base_t = _16988;\n    vec4 _10988 = (_16988 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _16637 = i.world_normal;\n    vec2 _16660 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _11008 = dFdx(i.uv);\n        vec2 _11012 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _11008;\n            vec2 param_26 = _11012;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _11008;\n            vec2 param_32 = _11012;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _11051 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _11008;\n            vec2 param_36 = _11012;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _11062 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _11051.xy, _11051.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _11062.xy, _11062.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _11121 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_11121 * 2.0) - vec3(1.0);\n        bool _11128 = fa_mesh_fs_params[58].w > 0.5;\n        bool _11135;\n        if (_11128)\n        {\n            _11135 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _11135 = _11128;\n        }\n        if (_11135)\n        {\n            _16660 = m.xy;\n        }\n        else\n        {\n            vec3 _11144 = m;\n            vec2 _11146 = _11144.xy * fa_mesh_fs_params[6].x;\n            vec3 _16997 = _11144;\n            _16997.x = _11146.x;\n            _16997.y = _11146.y;\n            m = _16997;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _16997;\n            _16637 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _11160 = dFdx(i.uv);\n    vec2 _11164 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _11160;\n        vec2 param_51 = _11164;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _11160;\n        vec2 param_57 = _11164;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _11203 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _11160;\n        vec2 param_61 = _11164;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _11214 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _11203.xy, _11203.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _11214.xy, _11214.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _11272 = fa_tex_fix(param_69, param_70);\n    vec4 _17001 = mrt;\n    _17001.x = _11272.x;\n    _17001.y = _11272.y;\n    _17001.z = _11272.z;\n    mrt = _17001;\n    vec2 _11296 = dFdx(i.uv);\n    vec2 _11300 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _11296;\n        vec2 param_74 = _11300;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _11296;\n        vec2 param_80 = _11300;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _11339 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _11296;\n        vec2 param_84 = _11300;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _11350 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _11339.xy, _11339.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _11350.xy, _11350.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _11409 = fa_tex_fix(param_92, param_93);\n    vec2 _11421 = dFdx(i.uv);\n    vec2 _11425 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _11421;\n        vec2 param_97 = _11425;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _11421;\n        vec2 param_103 = _11425;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _11464 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _11421;\n        vec2 param_107 = _11425;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _11475 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _11464.xy, _11464.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _11475.xy, _11475.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _11545 = fa_tex_fix(param_115, param_116);\n    float _16642 = fa_mesh_fs_params[20].x;\n    float _16643 = fa_mesh_fs_params[20].y;\n    float _16646 = fa_mesh_fs_params[20].z;\n    float _16645 = fa_mesh_fs_params[21].w;\n    float _16648 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _16642 *= _11409.y;\n            _16643 *= _11409.z;\n            _16645 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _16646 *= mrt.x;\n            _16648 *= mrt.w;\n        }\n    }\n    return Surface(_10988.xyz, _10988.w, _16637, clamp(fa_mesh_fs_params[5].x * _11272.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _11272.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_11409.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _11545), _16642, _16643, fa_mesh_fs_params[21].xyz, _16645, _16646, fa_mesh_fs_params[20].w, _16648, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _16660);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nvec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    vec4 _14439 = fa_light_texel(param);\n    vec2 _14444;\n    if ((level & 1) == 0)\n    {\n        _14444 = _14439.xy;\n    }\n    else\n    {\n        _14444 = _14439.zw;\n    }\n    vec2 _14462 = max(floor(g0.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _14476 = min(floor((uv * _14462) * vec2(0.0078125)), ceil(_14462 * vec2(0.0078125)) - vec2(1.0));\n    int _14492 = (int(_14444.x) + (int(_14476.y) * int(_14444.y))) + int(_14476.x);\n    int param_1 = (base_levels + 8) + (_14492 >> 2);\n    vec4 _14500 = fa_light_texel(param_1);\n    int _14503 = _14492 & 3;\n    float _14507;\n    if (_14503 == 0)\n    {\n        _14507 = _14500.x;\n    }\n    else\n    {\n        float _14515;\n        if (_14503 == 1)\n        {\n            _14515 = _14500.y;\n        }\n        else\n        {\n            float _14523;\n            if (_14503 == 2)\n            {\n                _14523 = _14500.z;\n            }\n            else\n            {\n                _14523 = _14500.w;\n            }\n            _14515 = _14523;\n        }\n        _14507 = _14515;\n    }\n    float _14537 = max(_14507 - 1.0, 0.0);\n    float _14541 = floor(_14537 * 0.000244140625);\n    float _14546 = _14537 - (_14541 * 4096.0);\n    float _14550 = floor(_14546 * 0.015625);\n    vec2 _14566 = max(floor(g0.yz * exp2(-_14541)), vec2(1.0));\n    return vec4(((vec2(_14546 - (_14550 * 64.0), _14550) * 136.0) + vec2(4.0)) + clamp((uv * _14566) - (min(floor(_14476 * exp2(float(level) - _14541)), ceil(_14566 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.0), vec2(131.0)), _14566);\n}\n\nvoid fa_ground_blend(vec3 world, inout Surface s)\n{\n    int _14613 = int(fa_mesh_fs_params[56].w + 0.5);\n    int param = _14613 - 1;\n    vec4 _14618 = fa_light_texel(param);\n    int param_1 = _14613;\n    vec4 _14623 = fa_light_texel(param_1);\n    int param_2 = _14613 + 1;\n    vec4 _14628 = fa_light_texel(param_2);\n    int param_3 = _14613 + 2;\n    vec4 _14633 = fa_light_texel(param_3);\n    int param_4 = _14613 + 3;\n    vec4 _14638 = fa_light_texel(param_4);\n    int param_5 = _14613 + 4;\n    vec4 _14643 = fa_light_texel(param_5);\n    vec4 _14649 = vec4(world, 1.0);\n    float _14656 = dot(_14623, _14649);\n    vec3 _14663 = dFdx(world);\n    vec3 _14666 = dFdy(world);\n    vec2 _14671 = _14638.xy;\n    vec2 _14674 = (vec3(dot(_14618, _14649), _14656, dot(_14628, _14649)).xz * _14671) + vec2(0.5);\n    bool _14678 = any(lessThan(_14674, vec2(0.0)));\n    bool _14685;\n    if (!_14678)\n    {\n        _14685 = any(greaterThan(_14674, vec2(1.0)));\n    }\n    else\n    {\n        _14685 = _14678;\n    }\n    if (_14685)\n    {\n        return;\n    }\n    vec3 _14691 = _14618.xyz;\n    vec3 _14695 = _14628.xyz;\n    vec2 _14703 = _14633.yz;\n    vec2 _14704 = (vec2(dot(_14691, _14663), dot(_14695, _14663)) * _14671) * _14703;\n    vec2 _14720 = (vec2(dot(_14691, _14666), dot(_14695, _14666)) * _14671) * _14703;\n    float _14724 = dot(_14704, _14704);\n    float _14728 = dot(_14720, _14720);\n    vec4 param_6 = _14633;\n    int param_7 = int(_14633.x + 0.5);\n    vec2 param_8 = _14674;\n    int param_9 = int(clamp((0.5 * log2(max(max(min(_14724, _14728), max(_14724, _14728) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _14638.z - 1.0));\n    vec4 _14761 = fa_ground_page(param_6, param_7, param_8, param_9);\n    vec2 _14766 = _14761.xy - vec2(0.5);\n    vec2 _14769 = floor(_14766);\n    ivec2 _14770 = ivec2(_14769);\n    vec2 _14781 = _14766 - _14769;\n    vec4 _14788 = texelFetch(fa_emissive_tex_fa_smp, _14770, 0);\n    vec4 _14796 = texelFetch(fa_emissive_tex_fa_smp, _14770 + ivec2(1, 0), 0);\n    vec4 _14804 = texelFetch(fa_emissive_tex_fa_smp, _14770 + ivec2(0, 1), 0);\n    vec4 _14812 = texelFetch(fa_emissive_tex_fa_smp, _14770 + ivec2(1), 0);\n    ivec2 _14819 = _14770 + ivec2(int(_14633.w + 0.5), 0);\n    vec4 _14821 = texelFetch(fa_emissive_tex_fa_smp, _14819, 0);\n    vec4 _14831 = texelFetch(fa_emissive_tex_fa_smp, _14819 + ivec2(1, 0), 0);\n    vec4 _14841 = texelFetch(fa_emissive_tex_fa_smp, _14819 + ivec2(0, 1), 0);\n    vec4 _14851 = texelFetch(fa_emissive_tex_fa_smp, _14819 + ivec2(1), 0);\n    float _14862 = ((_14788.w * 65280.0) + (_14821.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _14871 = ((_14796.w * 65280.0) + (_14831.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _14880 = ((_14804.w * 65280.0) + (_14841.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _14889 = ((_14812.w * 65280.0) + (_14851.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _14896 = _14781.x;\n    float _14904 = _14781.y;\n    float _14907 = _14643.y;\n    float _14922 = 1.0 - smoothstep(0.0, fa_mesh_fs_params[60].w, (_14656 - (_14643.x + (mix(mix(_14862, _14871, _14896), mix(_14880, _14889, _14896), _14904) * _14907))) * _14643.z);\n    if (_14922 <= 0.0)\n    {\n        return;\n    }\n    vec4 _14933 = vec4(_14896);\n    vec4 _14943 = vec4(_14904);\n    vec4 _14944 = mix(mix(_14788, _14796, _14933), mix(_14804, _14812, _14933), _14943);\n    vec4 _14961 = mix(mix(_14821, _14831, _14933), mix(_14841, _14851, _14933), _14943);\n    vec2 _14971 = vec2(1.0) / max(_14671 * _14761.zw, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _15009 = (_14961.xy * 2.0) - vec2(1.0);\n    vec3 _15029 = (normalize(vec3(-((mix(_14871 - _14862, _14889 - _14880, _14904) * _14907) / _14971.x), 1.0, -((mix(_14880 - _14862, _14889 - _14871, _14896) * _14907) / _14971.y))) * sqrt(max(1.0 - dot(_15009, _15009), 0.0))) + vec3(_15009.x, 0.0, _15009.y);\n    vec3 _15054;\n    if (_14638.w > 0.5)\n    {\n        vec3 param_10 = _14944.xyz;\n        float param_11 = 1.0;\n        vec3 _15061 = fa_tex_fix(param_10, param_11);\n        _15054 = _15061;\n    }\n    else\n    {\n        _15054 = _14944.xyz;\n    }\n    vec3 _15067 = vec3(_14922);\n    s.albedo = mix(s.albedo, _15054, _15067);\n    s.normal = normalize(mix(s.normal, normalize(((_14691 * _15029.x) + (_14623.xyz * _15029.y)) + (_14695 * _15029.z)), _15067));\n    s.roughness = mix(s.roughness, _14961.z, _14922);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2159 = rect.zw - rect.xy;\n    vec2 _2163 = _2159 * atlas;\n    vec2 _2167 = ddx * _2163;\n    vec2 _2171 = ddy * _2163;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2159), clamp(0.5 * log2(max(max(dot(_2167, _2167), dot(_2171, _2171)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2204 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2211;\n    if (!_2204)\n    {\n        _2211 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2211 = _2204;\n    }\n    if (_2211)\n    {\n        return;\n    }\n    vec3 _2217 = dFdx(world_pos);\n    vec3 _2220 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2224 = fa_cluster_texel(param);\n    int _2228 = int(_2224.w);\n    if (_2228 < 1)\n    {\n        return;\n    }\n    int _2238 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2238;\n    vec4 _2242 = fa_light_texel(param_1);\n    vec2 _2245 = _2242.yz;\n    int _2249 = int(_2242.w);\n    int param_2 = _2238 + 1;\n    vec4 _2254 = fa_light_texel(param_2);\n    float _2255 = _2254.x;\n    int _2261 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2265 = int(_2224.z);\n    vec3 _2530;\n    for (int k = 0; k < _2228; k++)\n    {\n        int _2278 = _2265 + k;\n        int param_3 = _2249 + (_2278 >> 2);\n        int _2295 = (_2238 + 2) + (int(fa_light_texel(param_3)[_2278 & 3]) * 7);\n        int param_4 = _2295 + 6;\n        vec4 _2300 = fa_light_texel(param_4);\n        if (((int(_2300.w + 0.5) >> _2261) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2295;\n        vec4 _2315 = fa_light_texel(param_5);\n        int param_6 = _2295 + 1;\n        vec4 _2320 = fa_light_texel(param_6);\n        int param_7 = _2295 + 2;\n        vec4 _2325 = fa_light_texel(param_7);\n        vec3 _2328 = _2315.xyz;\n        float _2333 = dot(_2328, world_pos) + _2315.w;\n        vec3 _2335 = _2320.xyz;\n        float _2340 = dot(_2335, world_pos) + _2320.w;\n        vec3 _2342 = _2325.xyz;\n        float _2347 = dot(_2342, world_pos) + _2325.w;\n        bool _2352 = abs(_2333) > 0.5;\n        bool _2360;\n        if (!_2352)\n        {\n            _2360 = abs(_2340) > 0.5;\n        }\n        else\n        {\n            _2360 = _2352;\n        }\n        bool _2368;\n        if (!_2360)\n        {\n            _2368 = abs(_2347) > 0.5;\n        }\n        else\n        {\n            _2368 = _2360;\n        }\n        if (_2368)\n        {\n            continue;\n        }\n        float _2383 = clamp(dot(geo_normal, normalize(_2342)) * _2300.z, 0.0, 1.0);\n        if (_2383 <= 0.0)\n        {\n            continue;\n        }\n        float _2403 = (clamp((0.5 - abs(_2347)) * 10.0, 0.0, 1.0) * _2383) * _2300.x;\n        vec2 _2411 = vec2(_2333 + 0.5, 0.5 - _2340);\n        vec2 _2421 = vec2(dot(_2328, _2217), dot(_2335, _2217));\n        vec2 _2431 = vec2(dot(_2328, _2220), dot(_2335, _2220));\n        int param_8 = _2295 + 5;\n        vec4 _2436 = fa_light_texel(param_8);\n        int param_9 = _2295 + 3;\n        vec4 _2441 = fa_light_texel(param_9);\n        int param_10 = _2295 + 4;\n        vec4 _2446 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2436.xyz;\n        bool _2456 = _2441.z > _2441.x;\n        if (_2456)\n        {\n            vec4 param_11 = _2441;\n            vec2 param_12 = _2411;\n            vec2 param_13 = _2245;\n            vec2 param_14 = _2421;\n            vec2 param_15 = _2431;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2255 > 0.5) && (_2255 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2482 = fa_dc_to_linear(param_16);\n                vec4 _16738 = tx;\n                _16738.x = _2482.x;\n                _16738.y = _2482.y;\n                _16738.z = _2482.z;\n                tx = _16738;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2403 * tex_a) * _2436.w, 0.0, 1.0)));\n        if (_2446.z > _2446.x)\n        {\n            vec4 param_17 = _2446;\n            vec2 param_18 = _2411;\n            vec2 param_19 = _2245;\n            vec2 param_20 = _2421;\n            vec2 param_21 = _2431;\n            vec4 _2526 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2255 > 1.5)\n            {\n                vec3 param_22 = _2526.xyz;\n                vec3 _2536 = fa_dc_to_srgb(param_22);\n                _2530 = _2536;\n            }\n            else\n            {\n                _2530 = _2526.xyz;\n            }\n            vec3 _2545 = (_2530 * 2.0) - vec3(1.0);\n            vec2 _2550 = _2545.xy * _2300.y;\n            vec3 _2572 = (normalize(_2328) * _2550.x) + (normalize(_2335) * _2550.y);\n            vec3 _2575 = normalize(normal);\n            normal = normalize(mix(_2575, normalize((_2575 * max(_2545.z, 0.0500000007450580596923828125)) + (_2572 - (_2575 * dot(_2575, _2572)))), vec3(clamp(_2403 * (_2456 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _11874 = ix < org.x;\n    bool _11883;\n    if (!_11874)\n    {\n        _11883 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11883 = _11874;\n    }\n    bool _11891;\n    if (!_11883)\n    {\n        _11891 = iz < org.y;\n    }\n    else\n    {\n        _11891 = _11883;\n    }\n    bool _11900;\n    if (!_11891)\n    {\n        _11900 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11900 = _11891;\n    }\n    if (_11900)\n    {\n        return 0.0;\n    }\n    int _11910 = ((ix & 31) * 32) + (iz & 31);\n    int _11915 = base + (_11910 >> 2);\n    vec4 _11926 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_11915 & 1023, _11915 >> 10), 0);\n    int _11929 = _11910 & 3;\n    float _11933;\n    if (_11929 == 0)\n    {\n        _11933 = _11926.x;\n    }\n    else\n    {\n        float _11941;\n        if (_11929 == 1)\n        {\n            _11941 = _11926.y;\n        }\n        else\n        {\n            float _11949;\n            if (_11929 == 2)\n            {\n                _11949 = _11926.z;\n            }\n            else\n            {\n                _11949 = _11926.w;\n            }\n            _11941 = _11949;\n        }\n        _11933 = _11941;\n    }\n    return float(y < (_11933 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _11979 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _11984 = _11979.xz - vec2(0.5);\n    vec2 _11987 = floor(_11984);\n    vec2 _11991 = _11984 - _11987;\n    int _11995 = int(_11987.x);\n    int _11999 = int(_11987.y);\n    int _12003 = int(fa_mesh_fs_params[68].x);\n    ivec2 _12011 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _11995;\n    int param_1 = _11999;\n    float _12019 = _11979.y;\n    float param_2 = _12019;\n    int param_3 = _12003;\n    ivec2 param_4 = _12011;\n    int _12027 = _11995 + 1;\n    int param_5 = _12027;\n    int param_6 = _11999;\n    float param_7 = _12019;\n    int param_8 = _12003;\n    ivec2 param_9 = _12011;\n    int _12041 = _11999 + 1;\n    int param_10 = _11995;\n    int param_11 = _12041;\n    float param_12 = _12019;\n    int param_13 = _12003;\n    ivec2 param_14 = _12011;\n    int param_15 = _12027;\n    int param_16 = _12041;\n    float param_17 = _12019;\n    int param_18 = _12003;\n    ivec2 param_19 = _12011;\n    float _12071 = _11991.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _12071), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _12071), _11991.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _11661 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _11671 = _11661 + vec3(dot(_11661, _11661.yzx + vec3(33.3300018310546875)));\n    return fract((_11671.x + _11671.y) * _11671.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _11685 = floor(p);\n    vec2 _11688 = fract(p);\n    vec2 _11696 = (_11688 * _11688) * (vec2(3.0) - (_11688 * 2.0));\n    vec2 _11701 = mod(_11685, vec2(period));\n    vec2 _11708 = mod(_11685 + vec2(1.0), vec2(period));\n    vec2 param = _11701;\n    vec2 param_1 = vec2(_11708.x, _11701.y);\n    float _11720 = _11696.x;\n    vec2 param_2 = vec2(_11701.x, _11708.y);\n    vec2 param_3 = _11708;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _11720), mix(fa_hash21(param_2), fa_hash21(param_3), _11720), _11696.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _11763 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_11763 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _11771 = xz * 3.0;\n    vec2 _11777 = mod(floor(_11771), vec2(3840.0));\n    vec2 param = _11777 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _11795 = fract(_11771) - vec2(0.5);\n    vec2 param_1 = _11777 + vec2(3.0);\n    vec2 param_2 = _11777 + vec2(29.0);\n    vec2 _11813 = _11795 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _11777 + vec2(17.0);\n    float _11825 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _11828 = length(_11813);\n    float _11833 = _11828 - (_11825 * 0.3499999940395355224609375);\n    return (_11813 / vec2(max(_11828, 9.9999997473787516355514526367188e-05))) * ((sin(_11833 * 70.0) * (((1.0 - _11825) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_11833)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_11795.x), abs(_11795.y))))) * _11763);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _12087 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _12087;\n    float _12091 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _12091;\n    float _12095 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _12095;\n    if (((_12087 <= 0.0) && (_12091 <= 0.0)) && (_12095 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _12113 = 1.0 - fa_shelter(param);\n    float _12115 = wet;\n    float _12116 = _12115 * _12113;\n    wet = _12116;\n    float _12118 = snow;\n    float _12119 = _12118 * _12113;\n    snow = _12119;\n    float _12121 = pud;\n    float _12122 = _12121 * _12113;\n    pud = _12122;\n    if (((_12116 <= 0.0) && (_12119 <= 0.0)) && (_12122 <= 0.0))\n    {\n        return;\n    }\n    vec3 _12137 = s.normal;\n    float _12141 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_12137).y);\n    float _12144 = s.metallic;\n    float _12146 = 1.0 - clamp(_12144, 0.0, 1.0);\n    float _12150 = 1.0 - _12141;\n    float _12151 = wet * _12150;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _12151) * _12146));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _12151);\n    float _12174 = (0.300000011920928955078125 * _12151) * _12146;\n    if (_12174 > s.clearcoat)\n    {\n        s.clearcoat = _12174;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _12187;\n    if (pud > 0.0)\n    {\n        _12187 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _12187 = 0.0;\n    }\n    if (_12187 > 0.0)\n    {\n        vec2 _12205 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _12205 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_12205 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _12238 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _12187) * _12150;\n        if (_12238 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_12238));\n            float _12253 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_12253 > 0.0)\n            {\n                vec2 param_5 = _12205;\n                float param_6 = _12253;\n                float param_7 = fa_footprint;\n                vec2 _12265 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_12265.x, 0.0, _12265.y) * _12238);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _12238));\n            s.metallic *= (1.0 - _12238);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _12238);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _12238);\n            s.clearcoat = max(s.clearcoat, _12238);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_12141 * 0.949999988079071044921875));\n    s.metallic *= _12150;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _12141);\n    s.clearcoat *= _12150;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _12967 = float(3 << rootLevel);\n    float span = _12967;\n    vec3 _12973 = floor(rel / vec3(_12967));\n    bool _12976 = any(lessThan(_12973, vec3(0.0)));\n    bool _12984;\n    if (!_12976)\n    {\n        _12984 = any(greaterThanEqual(_12973, dims));\n    }\n    else\n    {\n        _12984 = _12976;\n    }\n    if (_12984)\n    {\n        return 0;\n    }\n    int _13004 = int((_12973.x + (dims.x * (_12973.y + (dims.y * _12973.z)))) + 0.5);\n    int param = base + (_13004 / 4);\n    int code = int(fa_light_texel(param)[_13004 & 3]);\n    vec3 org = _12973 * span;\n    int _13022 = rootLevel + 2;\n    for (int k = 0; (k < _13022) && (code > 0); k++)\n    {\n        float _13035 = span;\n        float _13036 = _13035 * 0.5;\n        span = _13036;\n        vec3 _13038 = org;\n        vec3 _13043 = step(_13038 + vec3(_13036), rel);\n        org = _13038 + (_13043 * _13036);\n        int _13061 = int(((_13043.x + (2.0 * _13043.y)) + (4.0 * _13043.z)) + 0.5);\n        int param_1 = (base + code) + (_13061 / 4);\n        code = int(fa_light_texel(param_1)[_13061 & 3]);\n    }\n    int _13078;\n    if (code < 0)\n    {\n        _13078 = -code;\n    }\n    else\n    {\n        _13078 = 0;\n    }\n    return _13078;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _6170 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6173 = _6170.x;\n    float _6175 = _6170.z;\n    vec2 e = vec2(_6173, _6175);\n    if (_6170.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_6175)) * ((_6173 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6173)) * ((_6175 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _13093 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _13101 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _13109 = fa_light_texel(param_2);\n    float _13113 = max(_13093.w, 9.9999997473787516355514526367188e-05);\n    vec3 _13121 = (fa_world_pos - _13093.xyz) / vec3(_13113);\n    int _13128 = region + int(_13109.x + 0.5);\n    int param_3 = _13128;\n    vec3 param_4 = _13121;\n    vec3 param_5 = _13101.xyz;\n    int param_6 = int(_13101.w + 0.5);\n    int _13142 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_13142 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _13156 = _13121 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _13160 = _13128 + _13142;\n    int param_7 = _13160;\n    vec4 _13162 = fa_light_texel(param_7);\n    bool _13166 = _13162.x < 0.0;\n    int _13169;\n    if (_13166)\n    {\n        _13169 = min(int(_13162.y + 0.5), 8);\n    }\n    else\n    {\n        _13169 = 1;\n    }\n    float _13183 = 0.3257350027561187744140625 * n.y;\n    float _13187 = 0.3257350027561187744140625 * n.z;\n    float _13191 = 0.3257350027561187744140625 * n.x;\n    float _13198 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _13205 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _13214 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _13221 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _13234 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _13244 = 8 + int(_13109.w);\n    int _13256;\n    float _13412;\n    float _13425;\n    float _13439;\n    for (int i = 0; i < _13169; i++)\n    {\n        if (_13166)\n        {\n            int param_8 = (_13160 + 1) + (i / 4);\n            _13256 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _13256 = _13142;\n        }\n        vec4 brick = _13162;\n        if (_13166)\n        {\n            int param_9 = _13128 + _13256;\n            brick = fa_light_texel(param_9);\n        }\n        int _13289 = int(brick.x + 0.5);\n        int _13292 = _13289 & 15;\n        float _13296 = float(1 << _13292);\n        bool _13299 = !_13166;\n        bool _13305;\n        if (_13299)\n        {\n            _13305 = (_13289 & 16) != 0;\n        }\n        else\n        {\n            _13305 = _13299;\n        }\n        bool _13309 = (_13289 & 32) != 0;\n        vec3 spot = _13121;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_13166)\n        {\n            vec3 _13318 = spot;\n            vec3 _13327 = clamp(_13318, brick.yzw, brick.yzw + vec3(3.0 * _13296));\n            float _13334 = 1.0 - (length(_13318 - _13327) / _13296);\n            within = _13334;\n            spot = _13327;\n            if (!(_13334 > 0.0))\n            {\n                continue;\n            }\n            float _13344 = 1.0 - within;\n            pull = within / max(_13344 * _13344, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _13113 * _13296;\n            info.x = float(_13292);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _13371 = (spot - brick.yzw) / vec3(_13296);\n        vec3 _13374 = floor(_13371);\n        vec3 _13375 = clamp(_13374, vec3(0.0), vec3(2.0));\n        vec3 _13380 = clamp(_13371 - _13375, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _13244; k++)\n        {\n            float _13398 = float(k & 1);\n            float _13402 = float((k >> 1) & 1);\n            float _13406 = float((k >> 2) & 1);\n            if (_13398 > 0.5)\n            {\n                _13412 = _13380.x;\n            }\n            else\n            {\n                _13412 = 1.0 - _13380.x;\n            }\n            if (_13402 > 0.5)\n            {\n                _13425 = _13380.y;\n            }\n            else\n            {\n                _13425 = 1.0 - _13380.y;\n            }\n            if (_13406 > 0.5)\n            {\n                _13439 = _13380.z;\n            }\n            else\n            {\n                _13439 = 1.0 - _13380.z;\n            }\n            float w = (_13412 * _13425) * _13439;\n            vec3 _13453 = _13375 + vec3(_13398, _13402, _13406);\n            int _13466 = int(((_13453.x + (4.0 * _13453.y)) + (16.0 * _13453.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13128 + _13256) + 1) + (_13466 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _13486 = int(blocks[_13466 & 3]);\n            if (_13486 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_13486 < 0))\n            {\n                continue;\n            }\n            vec2 _13513 = vec2(float(_13486 % 102) * 10.0, 1024.0 + (float(_13486 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_13309)\n            {\n                vec2 param_11 = _13513 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _13536 = ((_13156 - (brick.yzw + (_13453 * _13296))) * _13113) - moved;\n            float _13539 = length(_13536);\n            if (_13539 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _13548 = _13536 / vec3(_13539);\n                float _13555 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_13548, n)) * 0.5);\n                w *= (_13555 * _13555);\n                if (!_13305)\n                {\n                    vec3 param_12 = _13548;\n                    vec2 param_13 = (_13513 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _13576 = fa_gi_fetch(param_13);\n                    float _13583 = min(_13539 / _13109.y, 1.0);\n                    float _13586 = _13576.x;\n                    if (_13583 > _13586)\n                    {\n                        float _13599 = max(_13576.y - (_13586 * _13586), 0.0);\n                        float _13604 = _13583 - _13586;\n                        float _13613 = _13599 / max(_13599 + (_13604 * _13604), 9.9999999600419720025001879548654e-13);\n                        w *= ((_13613 * _13613) * _13613);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _13513 + vec2(0.5, 10.5);\n            vec4 _13633 = fa_gi_fetch(param_14);\n            vec2 param_15 = _13513 + vec2(1.5, 10.5);\n            vec4 _13638 = fa_gi_fetch(param_15);\n            vec2 param_16 = _13513 + vec2(2.5, 10.5);\n            vec4 _13643 = fa_gi_fetch(param_16);\n            vec2 param_17 = _13513 + vec2(3.5, 10.5);\n            vec4 _13648 = fa_gi_fetch(param_17);\n            vec2 param_18 = _13513 + vec2(4.5, 10.5);\n            vec4 _13653 = fa_gi_fetch(param_18);\n            vec2 param_19 = _13513 + vec2(5.5, 10.5);\n            vec4 _13658 = fa_gi_fetch(param_19);\n            vec2 param_20 = _13513 + vec2(6.5, 10.5);\n            here += ((((((((((_13633.xyz * 0.2820948064327239990234375) + (vec3(_13633.w, _13638.xy) * _13183)) + (vec3(_13638.zw, _13643.x) * _13187)) + (_13643.yzw * _13191)) + (_13648.xyz * _13198)) + (vec3(_13648.w, _13653.xy) * _13205)) + (vec3(_13653.zw, _13658.x) * _13214)) + (_13658.yzw * _13221)) + (fa_gi_fetch(param_20).xyz * _13234)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _13749 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_13749 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_13749 / total));\n        weights += _13749;\n        if (_13299 || (_13749 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13374, vec3(1.0)), 2.0);\n        }\n        if (_13166 && (_13749 > strongest))\n        {\n            strongest = _13749;\n            spacing = _13113 * _13296;\n            info.x = float(_13292);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _13109.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _13823 = !moving;\n    bool _13830;\n    if (_13823)\n    {\n        _13830 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _13830 = _13823;\n    }\n    if (_13830)\n    {\n        return;\n    }\n    vec4 _13835 = slot;\n    float _13837 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _13835;\n    spacing = _13837;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _13846 = left * layer.w;\n    bool _13849 = !(left > 0.001000000047497451305389404296875);\n    bool _13856;\n    if (!_13849)\n    {\n        _13856 = !(_13846 > 0.0);\n    }\n    else\n    {\n        _13856 = _13849;\n    }\n    if (_13856)\n    {\n        return;\n    }\n    acc += (layer.xyz * _13846);\n    left -= _13846;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _13874 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _13879 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _13879) && (i < 8); i++)\n    {\n        int param = _13874;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _13921 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _13921;\n        if (!(_13921.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_13879 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6990 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6998 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _7001 = int(_6990);\n    int _7004 = int(_6998);\n    float _7014 = _6998 - float(_7004);\n    int _7068 = (_7001 * 9) + _7004;\n    int _7088 = ((_7001 + 1) * 9) + _7004;\n    return mix(mix(_7064[_7068], _7064[_7068 + 1], _7014), mix(_7064[_7088], _7064[_7088 + 1], _7014), _6990 - float(_7001));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _16546 = false;\n    float _16547 = 1.0;\n    float _16548 = 1.0;\n    float _16549 = 1.0;\n    float _16550 = 0.0;\n    float _16551 = 0.0;\n    float _16552 = 0.0;\n    float _16553 = 0.0;\n    float _16555 = 1.0;\n    bool _16556 = false;\n    vec3 _16557 = vec3(0.0);\n    float _16558 = 1.0;\n    float _16559 = 1.0;\n    float _16560 = 1.0;\n    float _16561 = 0.0;\n    float _16562 = 0.0;\n    vec3 _16563 = vec3(1.0, 0.0, 0.0);\n    vec3 _16564 = vec3(0.0, 0.0, 1.0);\n    float _16565 = 1.0;\n    float _16566 = 1.0;\n    bool _16567 = false;\n    float _16568 = 0.0;\n    vec3 _16569 = vec3(1.0, 0.0, 0.0);\n    float _16570 = 0.0;\n    float _16571 = 0.0;\n    vec3 _16572 = vec3(1.0);\n    float _16573 = 0.0;\n    float _7147 = clamp(s.specular, 0.0, 1.0);\n    float _7151 = clamp(s.ior, 1.0, 3.0);\n    bool _7156 = (_7147 != 1.0) || (_7151 != 1.5);\n    bool _7164;\n    if (!_7156)\n    {\n        _7164 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _7164 = _7156;\n    }\n    if (_7164)\n    {\n        float _7172 = (_7151 - 1.0) / (_7151 + 1.0);\n        f0 = mix(min(vec3(_7172 * _7172) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _7147, s.albedo, vec3(metallic));\n        _16547 = mix(_7147, 1.0, metallic);\n        _16546 = true;\n    }\n    float _7199 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_7199 > 0.0)\n    {\n        float _7207 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _16550 = _7199;\n        _16551 = _7207;\n        float _7214 = _7207 * _7207;\n        _16552 = _7214;\n        _16553 = _7214 * _7214;\n        float _7226 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _16555 = _7226;\n        _16548 = 1.0 - (_7199 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _7226, 0.0, 1.0), 5.0))));\n        _16546 = true;\n    }\n    vec3 _7245 = max(s.sheen_color, vec3(0.0));\n    float _7254 = max(_7245.x, max(_7245.y, _7245.z));\n    if (_7254 > 0.0)\n    {\n        float _7262 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _16556 = true;\n        _16557 = _7245;\n        _16558 = _7262;\n        _16559 = _7262 * _7262;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7262;\n        float _7279 = fa_sheen_albedo(param, param_1);\n        _16561 = _7279;\n        _16560 = 1.0 - min(_7254 * _7279, 1.0);\n        _16546 = true;\n    }\n    _16549 = _16548 * _16560;\n    float _7298 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_7298 != 0.0)\n    {\n        vec3 _7313 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _7313;\n        if (dot(_7313, _7313) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7325 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_7325.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7325.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7325.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7329 = t;\n        vec3 _7330 = normalize(_7329);\n        t = _7330;\n        vec3 _7355 = normalize((_7330 * cos(s.anisotropy_rotation)) + ((cross(n, _7330) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _16563 = _7355;\n        _16564 = cross(n, _7355);\n        float _7365 = roughness * roughness;\n        float _7371 = mix(_7365, 1.0, _7298 * _7298);\n        bool _7373 = _7298 > 0.0;\n        _16565 = _7373 ? _7371 : _7365;\n        _16566 = _7373 ? _7365 : _7371;\n        _16562 = _7298;\n        _16546 = true;\n    }\n    float _7390 = clamp(s.hair, 0.0, 1.0);\n    if (_7390 > 0.0)\n    {\n        vec3 _7405 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _7405;\n        if (dot(_7405, _7405) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7416 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_7416.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7416.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7416.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7420 = t_1;\n        vec3 _7421 = normalize(_7420);\n        t_1 = _7421;\n        vec3 _7430 = cross(n, _7421) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _16569 = normalize((t_1 * s.hair_flow.x) + (_7430 * s.hair_flow.y));\n        }\n        else\n        {\n            _16569 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7430 * sin(s.anisotropy_rotation)));\n        }\n        _16567 = true;\n        _16568 = _7390;\n        _16570 = clamp(s.hair_shift, -1.0, 1.0);\n        _16571 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _16572 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _16573 = clamp(s.hair_wrap, 0.0, 1.0) * _7390;\n        _16546 = true;\n    }\n    return FaLayers(_16546, _16547, _16548, _16549, _16550, _16551, _16552, _16553, i.world_normal, _16555, _16556, _16557, _16558, _16559, _16560, _16561, _16562, _16563, _16564, _16565, _16566, _16567, _16568, _16569, _16570, _16571, _16572, _16573);\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _6150 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _6150;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6802 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6807 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6802 > 0.0005000000237487256526947021484375)\n    {\n        if (_6807)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6802;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6802;\n        }\n    }\n    bool _6857 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6857)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6888 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6888)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6807 || _6857) || _6888)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _12353 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _12358 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _12363 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _12368 = fa_light_texel(param_3);\n    bool _12371 = _12368.z < 0.5;\n    bool _12379;\n    if (!_12371)\n    {\n        _12379 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _12379 = _12371;\n    }\n    if (_12379)\n    {\n        return vec3(0.0);\n    }\n    float _12386 = max(_12353.w, 9.9999997473787516355514526367188e-05);\n    vec3 _12389 = _12358.xyz;\n    vec3 _12393 = _12353.xyz;\n    vec3 _12397 = (fa_world_pos - _12393) / vec3(_12386);\n    vec3 _12406 = min(_12397 + vec3(0.5), (_12389 - vec3(0.5)) - _12397);\n    float _12415 = min(_12406.x, min(_12406.y, _12406.z));\n    if (!(_12415 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _12430 = _12389 - vec3(1.0);\n    vec3 _12431 = clamp(_12397, vec3(0.0), _12430);\n    vec3 _12439 = min(floor(_12431), max(_12389 - vec3(2.0), vec3(0.0)));\n    vec3 _12443 = _12431 - _12439;\n    vec3 _12454 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _12386));\n    int _12459 = int(_12363.y + 0.5);\n    float _12464 = 0.3257350027561187744140625 * n.y;\n    float _12468 = 0.3257350027561187744140625 * n.z;\n    float _12472 = 0.3257350027561187744140625 * n.x;\n    float _12479 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12486 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12495 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12502 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12515 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _12522 = 8 + int(_12368.w);\n    float _12549;\n    float _12562;\n    float _12576;\n    for (int k = 0; k < _12522; k++)\n    {\n        float _12535 = float(k & 1);\n        float _12539 = float((k >> 1) & 1);\n        float _12543 = float((k >> 2) & 1);\n        if (_12535 > 0.5)\n        {\n            _12549 = _12443.x;\n        }\n        else\n        {\n            _12549 = 1.0 - _12443.x;\n        }\n        if (_12539 > 0.5)\n        {\n            _12562 = _12443.y;\n        }\n        else\n        {\n            _12562 = 1.0 - _12443.y;\n        }\n        if (_12543 > 0.5)\n        {\n            _12576 = _12443.z;\n        }\n        else\n        {\n            _12576 = 1.0 - _12443.z;\n        }\n        float _12586 = (_12549 * _12562) * _12576;\n        if (!(_12586 > 0.0))\n        {\n            continue;\n        }\n        vec3 _12599 = min(_12439 + vec3(_12535, _12539, _12543), _12430);\n        int _12619 = int(((_12363.x + _12599.x) + (_12358.x * (_12599.y + (_12358.y * _12599.z)))) + 0.5);\n        vec2 _12633 = vec2(float(_12619 % _12459) * 10.0, 1024.0 + (float(_12619 / _12459) * 11.0));\n        vec2 param_4 = _12633 + vec2(9.5, 10.5);\n        vec4 _12641 = fa_gi_fetch(param_4);\n        bool _12644 = _12641.y < 0.5;\n        bool _12653;\n        if (!_12644)\n        {\n            _12653 = _12641.x > _12368.y;\n        }\n        else\n        {\n            _12653 = _12644;\n        }\n        if (_12653)\n        {\n            continue;\n        }\n        vec3 _12665 = _12454 - (_12393 + (_12599 * _12386));\n        float _12668 = length(_12665);\n        vec3 _12674 = _12665 / vec3(max(_12668, 9.9999997473787516355514526367188e-05));\n        float _12684 = max(9.9999997473787516355514526367188e-05, (dot(-_12674, n) + 1.0) * 0.5);\n        float w = _12586 * (_12684 * _12684);\n        vec3 param_5 = _12674;\n        vec2 param_6 = (_12633 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _12703 = fa_gi_fetch(param_6);\n        float _12710 = _12668 / max(_12363.z, 9.9999997473787516355514526367188e-05);\n        float _12713 = _12703.x;\n        if (_12710 > _12713)\n        {\n            float _12726 = max(_12703.y - (_12713 * _12713), 0.0);\n            float _12731 = _12710 - _12713;\n            float _12740 = _12726 / max(_12726 + (_12731 * _12731), 9.9999999600419720025001879548654e-13);\n            w *= ((_12740 * _12740) * _12740);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _12633 + vec2(0.5, 10.5);\n        vec2 param_8 = _12633 + vec2(1.5, 10.5);\n        vec2 param_9 = _12633 + vec2(2.5, 10.5);\n        vec2 param_10 = _12633 + vec2(3.5, 10.5);\n        vec2 param_11 = _12633 + vec2(4.5, 10.5);\n        vec2 param_12 = _12633 + vec2(5.5, 10.5);\n        vec2 param_13 = _12633 + vec2(6.5, 10.5);\n        vec2 param_14 = _12633 + vec2(7.5, 10.5);\n        vec2 param_15 = _12633 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _12464)) + (fa_gi_fetch(param_9).xyz * _12468)) + (fa_gi_fetch(param_10).xyz * _12472)) + (fa_gi_fetch(param_11).xyz * _12479)) + (fa_gi_fetch(param_12).xyz * _12486)) + (fa_gi_fetch(param_13).xyz * _12495)) + (fa_gi_fetch(param_14).xyz * _12502)) + (fa_gi_fetch(param_15).xyz * _12515)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_12415 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _12864;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _12864 = _12368.x;\n    }\n    else\n    {\n        _12864 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_12363.w * _12864);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _12884 = fa_mesh_fs_params[71].x > 0.0;\n    bool _12892;\n    if (_12884)\n    {\n        _12892 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _12892 = _12884;\n    }\n    vec4 _12893;\n    if (_12892)\n    {\n        _12893 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _12893 = fa_mesh_fs_params[0];\n    }\n    vec3 _12905 = normalize(_12893.xyz - fa_world_pos);\n    int _12910 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _12915 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _12915) && (k < 8); k++)\n    {\n        int param = _12910 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _12905;\n        vec3 _12940 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12945 = param_3 * left;\n        acc += (_12940 * _12945);\n        left -= _12945;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _14258 = 1.0 - fa_pv_cover;\n    float left = _14258;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_14258 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _14273 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _14273;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _14314 = vec4(fa_world_pos, 1.0);\n        vec2 _14333 = vec2(dot(fa_mesh_fs_params[26], _14314), dot(fa_mesh_fs_params[27], _14314)) / vec2(max(dot(fa_mesh_fs_params[28], _14314), 9.9999997473787516355514526367188e-05));\n        float _14342;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _14342 = (_14333.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _14342 = 0.5 - (_14333.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_14333.x * 0.5) + 0.5, _14342) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8976;\n    if (fa_lm.z > 0.5)\n    {\n        _8976 = 0.0;\n    }\n    else\n    {\n        _8976 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _8992 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_8976 >= 1.0) && (!_8992))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _9007 = fa_light_texel(param_1);\n    bool _9022;\n    if (_8992)\n    {\n        _9022 = (int(_9007.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _9022 = _8992;\n    }\n    if (_9022)\n    {\n        return 0.0;\n    }\n    bool _9027 = _8976 < 1.0;\n    bool _9033;\n    if (_9027)\n    {\n        _9033 = _9007.w > 0.5;\n    }\n    else\n    {\n        _9033 = _9027;\n    }\n    return _9033 ? _8976 : 1.0;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _9295 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _9301;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _9301 = normalize(_9295);\n    }\n    else\n    {\n        _9301 = normalize(_9295 - world_pos);\n    }\n    vec3 _9316;\n    if (dot(gn, _9301) < 0.0)\n    {\n        _9316 = -gn;\n    }\n    else\n    {\n        _9316 = gn;\n    }\n    return _9316;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1157 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1170 = (c - (ru * hx)) - p;\n        vec3 _1176 = ru * (2.0 * hx);\n        float _1182 = max(dot(_1176, _1176), 9.9999999392252902907785028219223e-09);\n        float _1186 = dot(_1170, _1176);\n        float t = clamp((-_1186) / _1182, 0.0, 1.0);\n        if (_1157)\n        {\n            float _1201 = dot(r, _1176);\n            float _1207 = _1182 - (_1201 * _1201);\n            if (abs(_1207) > (9.9999997473787516355514526367188e-06 * _1182))\n            {\n                t = clamp(((dot(r, _1170) * _1201) - _1186) / _1207, 0.0, 1.0);\n            }\n        }\n        return (p + _1170) + (_1176 * t);\n    }\n    vec3 q = p;\n    float _1239 = dot(r, axis);\n    bool _1247;\n    if (_1157)\n    {\n        _1247 = abs(_1239) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1247 = _1157;\n    }\n    if (_1247)\n    {\n        float _1257 = dot(c - p, axis) / _1239;\n        if (_1257 > 0.0)\n        {\n            q = p + (r * _1257);\n        }\n    }\n    vec3 _1270 = q - c;\n    vec2 xy = vec2(dot(_1270, ru), dot(_1270, uu));\n    if (shape > 0.5)\n    {\n        float _1285 = length(xy);\n        if (_1285 > hx)\n        {\n            xy *= (hx / _1285);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _843 = abs(d);\n    float _845 = _843.x;\n    float _847 = _843.y;\n    bool _848 = _845 >= _847;\n    bool _856;\n    if (_848)\n    {\n        _856 = _845 >= _843.z;\n    }\n    else\n    {\n        _856 = _848;\n    }\n    int _857;\n    if (_856)\n    {\n        _857 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _870;\n        if (_847 >= _843.z)\n        {\n            _870 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _870 = (d.z > 0.0) ? 4 : 5;\n        }\n        _857 = _870;\n    }\n    return _857;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1076 = dot(d, right);\n    float _1080 = dot(d, up);\n    float _1091;\n    if (((_1076 * _1076) + (_1080 * _1080)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1091 = atan(_1080, _1076) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1091 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1091 - floor(_1091)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1323 = fa_light_base(param);\n    bool _1327 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1323;\n    vec4 _1331 = fa_light_texel(param_1);\n    int param_2 = _1323 + 1;\n    vec4 _1336 = fa_light_texel(param_2);\n    float _1339 = _1336.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1349 = _1327 && (_1339 > 2.5);\n    fa_light_is_area = _1349;\n    bool _1351 = _1339 < 0.5;\n    vec3 l;\n    if (_1351)\n    {\n        l = normalize(_1331.xyz);\n        if (_1327)\n        {\n            int param_3 = _1323 + 6;\n            vec4 _1365 = fa_light_texel(param_3);\n            if (_1365.z > 0.5)\n            {\n                int param_4 = _1323 + 4;\n                vec4 _1375 = fa_light_texel(param_4);\n                int param_5 = _1323 + 5;\n                vec4 _1380 = fa_light_texel(param_5);\n                vec2 param_6 = _1365.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1375.xyz) * _1375.w, (-dot(world_pos, _1380.xyz)) * _1380.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1410 = _1331.xyz;\n        vec3 _1412 = _1410 - world_pos;\n        vec3 to_light = _1412;\n        float _1415 = length(_1412);\n        float reach = _1415;\n        bool front = true;\n        if (_1349)\n        {\n            int param_8 = _1323 + 7;\n            reach = max(_1415 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1323 + 4;\n            vec4 _1439 = fa_light_texel(param_9);\n            int param_10 = _1323 + 5;\n            vec4 _1444 = fa_light_texel(param_10);\n            int param_11 = _1323 + 6;\n            vec4 _1449 = fa_light_texel(param_11);\n            float _1450 = _1449.w;\n            int param_12 = _1323 + 2;\n            vec3 _1457 = normalize(fa_light_texel(param_12).xyz);\n            bool _1459 = _1450 > 1.5;\n            bool _1467;\n            if (!_1459)\n            {\n                _1467 = dot(_1457, to_light) < 0.0;\n            }\n            else\n            {\n                _1467 = _1459;\n            }\n            front = _1467;\n            vec3 r = vec3(0.0);\n            bool _1473 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1484;\n            if (_1473)\n            {\n                _1484 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1484 = _1473;\n            }\n            vec4 _1485;\n            if (_1484)\n            {\n                _1485 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1485 = fa_mesh_fs_params[0];\n            }\n            vec3 _1498 = _1485.xyz - world_pos;\n            bool _1502 = dot(n, n) > 0.5;\n            bool _1510;\n            if (_1502)\n            {\n                _1510 = dot(_1498, _1498) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1510 = _1502;\n            }\n            if (_1510)\n            {\n                r = reflect(-normalize(_1498), normalize(n));\n            }\n            vec3 param_13 = _1410;\n            vec3 param_14 = _1457;\n            vec3 param_15 = _1439.xyz;\n            vec3 param_16 = _1444.xyz;\n            float param_17 = _1439.w;\n            float param_18 = _1444.w;\n            float param_19 = _1450;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1546 = length(to_light);\n        dist = _1546;\n        l = to_light / vec3(max(_1546, 9.9999997473787516355514526367188e-05));\n        float _1560 = reach / max(_1331.w, 0.001000000047497451305389404296875);\n        float _1566 = clamp(1.0 - (_1560 * _1560), 0.0, 1.0);\n        float _1568;\n        if (front)\n        {\n            _1568 = _1566 * _1566;\n        }\n        else\n        {\n            _1568 = 0.0;\n        }\n        atten = _1568;\n        bool _1579 = _1339 < 2.5;\n        if ((_1339 > 1.5) && _1579)\n        {\n            int param_22 = _1323 + 2;\n            vec4 _1587 = fa_light_texel(param_22);\n            float _1597 = _1587.w;\n            int param_23 = _1323 + 3;\n            vec4 _1602 = fa_light_texel(param_23);\n            float _1603 = _1602.x;\n            float cos_inner = _1603;\n            if (_1603 > 1.5)\n            {\n                cos_inner = mix(_1597, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1597, cos_inner, dot(-l, normalize(_1587.xyz)));\n        }\n        if (_1327 && (_1339 < 1.5))\n        {\n            int param_24 = _1323 + 6;\n            vec4 _1627 = fa_light_texel(param_24);\n            if (_1627.z > 0.5)\n            {\n                vec3 _1635 = -to_light;\n                int param_25 = _1323 + 4;\n                int param_26 = _1323 + 5;\n                vec3 _1649 = fa_light_texel(param_25).xyz;\n                vec3 _1653 = fa_light_texel(param_26).xyz;\n                vec3 _1662 = vec3(dot(_1635, _1649), dot(_1635, _1653), dot(_1635, cross(_1649, _1653)));\n                vec3 param_27 = _1662;\n                int _1666 = fa_cube_face(param_27);\n                int param_28 = _1666;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1693 = vec2(dot(_1662, cross(param_29, param_30)), dot(_1662, param_30)) / vec2(max(dot(_1662, param_29), 9.9999997473787516355514526367188e-05));\n                int _1697 = _1666 / 3;\n                vec2 param_31 = _1627.xy + (vec2(float(_1666 - (_1697 * 3)), float(_1697)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1693.x), 0.5 - (0.5 * _1693.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1323 + 7;\n            vec4 _1727 = fa_light_texel(param_33);\n            if (_1727.z > 0.5)\n            {\n                int param_34 = _1323 + 2;\n                int param_35 = _1323 + 4;\n                int param_36 = _1323 + 5;\n                vec2 param_37 = _1727.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1327 && _1579)\n            {\n                int param_42 = _1323 + 6;\n                vec4 _1774 = fa_light_texel(param_42);\n                int param_43 = _1323 + 7;\n                vec4 _1779 = fa_light_texel(param_43);\n                bool _1782 = _1774.z > 0.5;\n                bool _1789;\n                if (!_1782)\n                {\n                    _1789 = _1779.z > 0.5;\n                }\n                else\n                {\n                    _1789 = _1782;\n                }\n                if (_1789)\n                {\n                    int param_44 = _1323 + 2;\n                    vec4 _1796 = fa_light_texel(param_44);\n                    vec3 _1800 = normalize(_1796.xyz);\n                    int param_45 = _1323 + 4;\n                    vec4 _1805 = fa_light_texel(param_45);\n                    int param_46 = _1323 + 5;\n                    vec4 _1810 = fa_light_texel(param_46);\n                    if (_1782)\n                    {\n                        vec3 _1818 = -to_light;\n                        float _1825 = _1796.w;\n                        float _1841 = 0.5 / max(dot(_1818, _1800) * (sqrt(max(1.0 - (_1825 * _1825), 0.0)) / max(_1825, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1774.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1818, _1805.xyz) * _1841), 0.5 - (dot(_1818, _1810.xyz) * _1841));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1779.z > 0.5)\n                    {\n                        vec2 param_49 = _1779.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1800;\n                        vec3 param_52 = _1805.xyz;\n                        vec3 param_53 = _1810.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _16534 = _1336.xyz * atten;\n    if (_1327)\n    {\n        _16534 *= fa_light_tint;\n    }\n    int _1910;\n    if (_1351)\n    {\n        _1910 = 0;\n    }\n    else\n    {\n        _1910 = ((_1339 > 1.5) && (_1339 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _16534, atten, 1.0, dist, _1910);\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2654;\n    if (i == 0)\n    {\n        _2654 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2672;\n        if (i == 1)\n        {\n            _2672 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2680;\n            if (i == 2)\n            {\n                _2680 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2680 = fa_shadows[24].w;\n            }\n            _2672 = _2680;\n        }\n        _2654 = _2672;\n    }\n    return _2654;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3122 = fa_vsm_texel(param);\n    int _3125 = entry & 3;\n    float _3128;\n    if (_3125 == 0)\n    {\n        _3128 = _3122.x;\n    }\n    else\n    {\n        float _3136;\n        if (_3125 == 1)\n        {\n            _3136 = _3122.y;\n        }\n        else\n        {\n            float _3144;\n            if (_3125 == 2)\n            {\n                _3144 = _3122.z;\n            }\n            else\n            {\n                _3144 = _3122.w;\n            }\n            _3136 = _3144;\n        }\n        _3128 = _3136;\n    }\n    return _3128;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3171 = 0.125 * exp2(float(level));\n    float _3177 = exp2(float(got - level));\n    float _3200 = _3171 * _3177;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3171)) + vec2(0.5))) / vec2(_3177)) * _3200), _3200, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3219 = 0.125 * exp2(float(level));\n    vec2 _3228 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3219));\n    float _3230 = _3228.x;\n    bool _3231 = _3230 < 0.0;\n    bool _3238;\n    if (!_3231)\n    {\n        _3238 = _3228.y < 0.0;\n    }\n    else\n    {\n        _3238 = _3231;\n    }\n    bool _3245;\n    if (!_3238)\n    {\n        _3245 = _3230 >= 64.0;\n    }\n    else\n    {\n        _3245 = _3238;\n    }\n    bool _3252;\n    if (!_3245)\n    {\n        _3252 = _3228.y >= 64.0;\n    }\n    else\n    {\n        _3252 = _3245;\n    }\n    if (_3252)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3268 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3228)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3268.y * 64) + _3268.x;\n    float _3280 = fa_vsm_entry(param, param_1);\n    if (_3280 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3292 = (int(_3280 + 0.5) >> 14) & 15;\n    if (_3292 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3292;\n        vec2 param_4 = _3228;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3280);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3228 * _3219), _3219, _3280);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3329 = int(found.w + 0.5);\n    int _3337 = (_3329 & 16383) - 1;\n    int _3343 = int(fa_shadows[44].w + 0.5);\n    float _3347 = found.z * 0.0078125;\n    float _3352;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3352 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3352 = found.z * 0.01171875;\n    }\n    float _3365 = _3352 * b.z;\n    int _3391 = _3337 / _3343;\n    vec2 _3402 = vec2(float(_3337 - (_3391 * _3343)), float(_3391)) * 136.0;\n    uv = ((_3402 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3365)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3402 + vec2(0.5)) / fa_shadows[46].xy, (_3402 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3436 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3441;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3441 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3441 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3365)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3441 * (1.0 + (0.5 * b.w))) / _3436), _3347, _3436, ((_3347 * min(b.w, 3.0)) * 0.5) / _3436);\n    fa_vsm_fresh = float(_3329 >> 18);\n    return (_3329 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2969 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2974 = clamp(dot(n, l), 0.0, 1.0);\n    float _2980 = sqrt(1.0 - (_2974 * _2974));\n    float _2988 = min(_2980 / max(_2974, 0.20000000298023223876953125), 4.0);\n    float _2993;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2993 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2993 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _3018 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2993 * _2980)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _3018.xy;\n    z = vec4(0.0);\n    float _3026 = _3018.x;\n    bool _3029 = _3026 < rect.x;\n    bool _3038;\n    if (!_3029)\n    {\n        _3038 = _3026 > rect.z;\n    }\n    else\n    {\n        _3038 = _3029;\n    }\n    bool _3047;\n    if (!_3038)\n    {\n        _3047 = _3018.y < rect.y;\n    }\n    else\n    {\n        _3047 = _3038;\n    }\n    bool _3056;\n    if (!_3047)\n    {\n        _3056 = _3018.y > rect.w;\n    }\n    else\n    {\n        _3056 = _3047;\n    }\n    bool _3063;\n    if (!_3056)\n    {\n        _3063 = _3018.z > 1.0;\n    }\n    else\n    {\n        _3063 = _3056;\n    }\n    if (_3063)\n    {\n        return false;\n    }\n    float _3072;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3072 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3072 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_3018.z - ((_3072 * (1.0 + (0.5 * _2988))) / _2969), fa_shadows[ci * 1 + 20].x, _2969, ((fa_shadows[ci * 1 + 20].x * min(_2988, 3.0)) * 0.5) / _2969);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2713 = fa_shadow_depth(param, param_1);\n    float _2717;\n    if (conv.x < 0.5)\n    {\n        _2717 = _2713;\n    }\n    else\n    {\n        _2717 = (conv.y * conv.z) / (conv.z - (_2713 * (conv.z - conv.y)));\n    }\n    return _2717;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2615;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2615 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2615 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2615, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2763 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2769 = vec2(cos(_2763), sin(_2763));\n    vec2 dir = _2769;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2778;\n        if (k < 0.0)\n        {\n            _2778 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2778 = k;\n        }\n        float _2800 = clamp((_2778 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2818 = sqrt((float(i) + 0.5) * 0.0625) * _2800;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2818));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2832 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2832 < (zr - (_2818 * plane)))\n            {\n                sum += _2832;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2860 = sum / cnt;\n        float _2870;\n        if (k < 0.0)\n        {\n            _2870 = (-k) / max(_2860, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2870 = k;\n        }\n        fa_shadow_want = ((max(zr - _2860, 0.0) * unit) * _2870) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2769;\n    }\n    float lit = 0.0;\n    int _2904 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2904; i_1++)\n    {\n        float _2923 = sqrt((float(i_1) + 0.5) / float(_2904)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2923));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2923 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2904);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4425 = int(fa_shadows[25].x + 0.5);\n    if (_4425 < 1)\n    {\n        return 1.0;\n    }\n    bool _4434 = fa_shadows[29].y > 0.5;\n    float _4444 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4447;\n    if (_4434)\n    {\n        _4447 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4425 - 1;\n        _4447 = fa_shadow_split_at(param);\n    }\n    if (_4444 > _4447)\n    {\n        return 1.0;\n    }\n    int _4469 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4434)\n    {\n        int _4486 = int(fa_shadows[45].w + 0.5);\n        float _4501 = log2(max(((fa_shadows[45].x * _4444) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4506 = clamp(int(floor(_4501)), 0, _4486);\n        own = _4506;\n        if (((fa_shadows[25].y > 0.0) && (_4501 > 0.0)) && (_4506 < _4486))\n        {\n            t = clamp((fract(_4501) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4531 = (_4469 == 2) && (own < _4486);\n        wide = _4531;\n        int _4533;\n        if (_4531)\n        {\n            _4533 = min((own + 2), _4486);\n        }\n        else\n        {\n            _4533 = own;\n        }\n        m = _4533;\n        end = _4486 + 1;\n        tries = _4486 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4549 = _4425 > 1;\n        bool _4556;\n        if (_4549)\n        {\n            _4556 = _4444 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4556 = _4549;\n        }\n        if (_4556)\n        {\n            m = 1;\n        }\n        bool _4560 = _4425 > 2;\n        bool _4567;\n        if (_4560)\n        {\n            _4567 = _4444 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4567 = _4560;\n        }\n        if (_4567)\n        {\n            m = 2;\n        }\n        bool _4571 = _4425 > 3;\n        bool _4578;\n        if (_4571)\n        {\n            _4578 = _4444 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4578 = _4571;\n        }\n        if (_4578)\n        {\n            m = 3;\n        }\n        int _4582 = min(_4425, 4);\n        end = _4582;\n        tries = _4582;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4434)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4618 = clamp(dot(n, l), 0.0, 1.0);\n        float _4624 = sqrt(1.0 - (_4618 * _4618));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4624, min(_4624 / max(_4618, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4717;\n    int _4788;\n    float _4816;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4434)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4671 = fa_vsm_page_at(param_1, param_2);\n            float _4673 = _4671.w;\n            bool _4674 = _4673 >= 0.0;\n            has = _4674;\n            none = (_4673 > (-1.5)) && (!_4674);\n            if (_4674)\n            {\n                vec4 param_3 = _4671;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4694 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4694;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4710 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4710;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4717 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4717 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4469;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4717;\n            float _4759 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4759;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4788 = end;\n            }\n            else\n            {\n                _4788 = m + 1;\n            }\n            m = _4788;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4434)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4816 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4816 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4835 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4816, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4444 - (fa_shadow_split_at(param_29) - _4835)) / _4835, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4434)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4434)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4884 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4444 - (fa_shadows[24].x - _4884)) / _4884, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4905;\n        if ((found + 1) < _4425)\n        {\n            _4905 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4905 = 1.0;\n        }\n        s = mix(s, _4905, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5095 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5101;\n    if (_5095)\n    {\n        _5101 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5101 = _5095;\n    }\n    if (_5101)\n    {\n        float _5115 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5123 = vec4(fa_world_pos, 1.0);\n        float _5129 = dot(fa_mesh_fs_params[28], _5123);\n        if (_5129 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5148 = vec2(dot(fa_mesh_fs_params[26], _5123), dot(fa_mesh_fs_params[27], _5123)) / vec2(_5129);\n            float _5153 = (_5148.x * 0.5) + 0.5;\n            float _5157;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5157 = (_5148.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5157 = 0.5 - (_5148.y * 0.5);\n            }\n            bool _5173 = _5153 >= 0.0;\n            bool _5179;\n            if (_5173)\n            {\n                _5179 = _5153 < 1.0;\n            }\n            else\n            {\n                _5179 = _5173;\n            }\n            bool _5185;\n            if (_5179)\n            {\n                _5185 = _5157 >= 0.0;\n            }\n            else\n            {\n                _5185 = _5179;\n            }\n            bool _5191;\n            if (_5185)\n            {\n                _5191 = _5157 < 1.0;\n            }\n            else\n            {\n                _5191 = _5185;\n            }\n            if (_5191)\n            {\n                ivec2 _5207 = clamp(ivec2(vec2(_5153, _5157) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _5215 = texelFetch(fa_screen_tex_fa_shadow_smp, _5207, 0);\n                bool _5218 = _5215.w > 0.5;\n                bool _5234;\n                if (_5218)\n                {\n                    _5234 = abs(_5115 - _5215.x) <= (((0.00200000009499490261077880859375 * _5115) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5234 = _5218;\n                }\n                if (_5234)\n                {\n                    rt_hit = true;\n                    rt_vis = _5215.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5254 = texelFetch(fa_screen_tex_fa_shadow_smp, _5207 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5255 = _5254.x;\n                        if (_5255 < 16777214.0)\n                        {\n                            float param = _5255;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5268 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5268)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5281 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5281;\n    }\n    if (rt_hit)\n    {\n        float _5286;\n        if (_5268)\n        {\n            _5286 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5286 = rt_vis;\n        }\n        return _5286;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5304 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5311 = texelFetch(fa_screen_tex_fa_shadow_smp, _5304, 0);\n    bool _5314 = _5311.w > 0.5;\n    bool _5324;\n    if (_5314)\n    {\n        _5324 = abs(d - _5311.x) <= tol;\n    }\n    else\n    {\n        _5324 = _5314;\n    }\n    if (_5324)\n    {\n        best = min(best, mod(floor(_5311.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5304;\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3500 = int(face.y + 0.5);\n    int _3511 = 32 >> _3500;\n    int _3514 = 32 >> ((want < _3500) ? _3500 : want);\n    int n = _3514;\n    vec2 _3526 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3538 = ivec2(clamp(floor(_3526 * float(_3514)), vec2(0.0), vec2(float(_3514 - 1))));\n    ivec2 page = _3538;\n    int _3556 = (((((_3511 * _3511) - (_3514 * _3514)) * 4) / 3) + (_3538.y * _3514)) + _3538.x;\n    int param = int(face.x + 0.5) + (_3556 >> 2);\n    vec4 _3566 = fa_light_texel(param);\n    int _3569 = _3556 & 3;\n    float _3573;\n    if (_3569 == 0)\n    {\n        _3573 = _3566.x;\n    }\n    else\n    {\n        float _3581;\n        if (_3569 == 1)\n        {\n            _3581 = _3566.y;\n        }\n        else\n        {\n            float _3589;\n            if (_3569 == 2)\n            {\n                _3589 = _3566.z;\n            }\n            else\n            {\n                _3589 = _3566.w;\n            }\n            _3581 = _3589;\n        }\n        _3573 = _3581;\n    }\n    if (_3573 < 0.5)\n    {\n        return -1;\n    }\n    int _3608 = int(_3573 + 0.5);\n    int _3612 = (_3608 >> 14) & 15;\n    int _3614 = 32 >> _3612;\n    n = _3614;\n    float _3617 = float(_3614);\n    page = ivec2(clamp(floor(_3526 * _3617), vec2(0.0), vec2(float(_3614 - 1))));\n    int _3629 = (_3608 & 16383) - 1;\n    int _3634 = int(fa_shadows[44].w + 0.5);\n    float _3645 = ((2.0 * face.z) * q.z) / (_3617 * 128.0);\n    float _3650;\n    if (biases.y > 0.0)\n    {\n        _3650 = biases.y;\n    }\n    else\n    {\n        _3650 = 1.5 * _3645;\n    }\n    vec3 _3664 = q + (dq * _3650);\n    float _3672 = _3664.z;\n    int _3692 = _3629 / _3634;\n    vec2 _3702 = vec2(float(_3629 - (_3692 * _3634)), float(_3692)) * 136.0;\n    uv = ((_3702 + vec2(4.0)) + clamp(((((_3664.xy / vec2((2.0 * face.z) * max(_3672, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3702 + vec2(0.5)) / fa_shadows[46].xy, (_3702 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3732;\n    if (biases.x > 0.0)\n    {\n        _3732 = biases.x;\n    }\n    else\n    {\n        _3732 = 1.5 * _3645;\n    }\n    z = vec4(_3672 - (_3732 * (1.0 + (0.5 * biases.z))), _3645, (_3645 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3608 >> 18);\n    return _3612;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3766 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3773;\n    if (!_3766)\n    {\n        _3773 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3773 = _3766;\n    }\n    if (_3773)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3786 = fa_light_texel(param);\n    float _3787 = _3786.x;\n    if (_3787 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3796 = int(_3787 + 0.5);\n    int param_1 = _3796;\n    vec4 _3800 = fa_light_texel(param_1);\n    int param_2 = _3796 + 1;\n    vec4 _3805 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3808 = _3800.y;\n    if (_3808 > 0.0)\n    {\n        float _3825 = 1.0 - smoothstep(0.75 * _3808, _3808, length(world - fa_shadows[27].xyz));\n        fade = _3825;\n        if (_3825 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3833 = _3800.x;\n    bool _3834 = _3833 > 2.5;\n    int face = 0;\n    bool _3838 = _3833 > 3.5;\n    bool _3850;\n    if (!_3838)\n    {\n        bool _3843 = !_3834;\n        bool _3849;\n        if (_3843)\n        {\n            _3849 = _3833 > 1.5;\n        }\n        else\n        {\n            _3849 = _3843;\n        }\n        _3850 = _3849;\n    }\n    else\n    {\n        _3850 = _3838;\n    }\n    if (_3850)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3864 = clamp(dot(n, l), 0.0, 1.0);\n    float _3870 = sqrt(1.0 - (_3864 * _3864));\n    int _3875 = int(_3800.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3834)\n    {\n        int param_4 = _3796 + 2;\n        vec4 _3894 = fa_light_texel(param_4);\n        int param_5 = (_3796 + 3) + face;\n        vec4 _3901 = fa_light_texel(param_5);\n        if (_3901.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3912 = world - lpos;\n        vec3 axis;\n        if (_3838)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3912;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3870;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3796 + 4;\n            vec3 _3942 = fa_light_texel(param_12).xyz;\n            int param_13 = _3796 + 5;\n            vec3 _3948 = fa_light_texel(param_13).xyz;\n            int param_14 = _3796 + 6;\n            vec3 _3954 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3912, _3942), dot(_3912, _3948), dot(_3912, _3954));\n            vec3 _3974 = vec3(dot(n, _3942), dot(n, _3948), dot(n, _3954));\n            axis = _3974;\n            dq = _3974 * _3870;\n        }\n        planes = _3894.xy;\n        bool _3984 = q.z < _3894.x;\n        bool _3993;\n        if (!_3984)\n        {\n            _3993 = q.z > planes.y;\n        }\n        else\n        {\n            _3993 = _3984;\n        }\n        bool _4006;\n        if (!_3993)\n        {\n            _4006 = abs(q.x) > (_3894.w * q.z);\n        }\n        else\n        {\n            _4006 = _3993;\n        }\n        bool _4019;\n        if (!_4006)\n        {\n            _4019 = abs(q.y) > (_3894.w * q.z);\n        }\n        else\n        {\n            _4019 = _4006;\n        }\n        if (_4019)\n        {\n            return 1.0;\n        }\n        float _4026 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3805.xy, min(sqrt(1.0 - (_4026 * _4026)) / max(abs(dot(n, _3912)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3901.xy, _3894.w, 0.0);\n        int _4099 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3894.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3805.z)), int(_3901.z + 0.5), 5);\n        own = _4099;\n        bool _4104 = (_3875 == 2) && (_4099 < 5);\n        wide = _4104;\n        tries = _4104 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4113 = (_3796 + 2) + (face * 6);\n        int param_15 = _4113;\n        int param_16 = _4113 + 1;\n        int param_17 = _4113 + 3;\n        vec4 _4127 = fa_light_texel(param_17);\n        int param_18 = _4113 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4113 + 5;\n        vec4 _4136 = fa_light_texel(param_19);\n        float _4148 = _4136.x * max(dot(_4127, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4165 = clamp(dot(n, _4127.xyz), -1.0, 1.0);\n        float _4184 = min(sqrt(1.0 - (_4165 * _4165)) / max(abs(dot(n, world - lpos)) / max(dot(_4127, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4187 = _3805.y;\n        float _4189;\n        if (_4187 > 0.0)\n        {\n            _4189 = _4187;\n        }\n        else\n        {\n            _4189 = 1.5 * _4148;\n        }\n        vec4 _4209 = vec4(world + (n * (_4189 * _3870)), 1.0);\n        float _4213 = dot(_4127, _4209);\n        if (_4213 < _4136.y)\n        {\n            return 1.0;\n        }\n        vec2 _4230 = vec2(dot(fa_light_texel(param_15), _4209), dot(fa_light_texel(param_16), _4209)) / vec2(_4213);\n        uv = _4230;\n        bool _4235 = _4230.x < rect.x;\n        bool _4244;\n        if (!_4235)\n        {\n            _4244 = uv.x > rect.z;\n        }\n        else\n        {\n            _4244 = _4235;\n        }\n        bool _4253;\n        if (!_4244)\n        {\n            _4253 = uv.y < rect.y;\n        }\n        else\n        {\n            _4253 = _4244;\n        }\n        bool _4262;\n        if (!_4253)\n        {\n            _4262 = uv.y > rect.w;\n        }\n        else\n        {\n            _4262 = _4253;\n        }\n        if (_4262)\n        {\n            return 1.0;\n        }\n        float _4268 = _3805.x;\n        float _4270;\n        if (_4268 > 0.0)\n        {\n            _4270 = _4268;\n        }\n        else\n        {\n            _4270 = 1.5 * _4148;\n        }\n        z = vec4(_4213 - (_4270 * (1.0 + (0.5 * _4184))), _4148, (_4148 * min(_4184, 3.0)) * 0.5, 0.0);\n        planes = _4136.yz;\n    }\n    float s = -1.0;\n    int _4310;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4342;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3834)\n        {\n            if (wide)\n            {\n                _4310 = min((own + 2), 5);\n            }\n            else\n            {\n                _4310 = own;\n            }\n            int param_20 = _4310;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4331 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4331;\n            if (_4331 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4342 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4342 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3875;\n        float param_37 = _3800.w;\n        float param_38 = _4342;\n        float _4385 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4385 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4385;\n        if (_3834)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4405;\n    if (s < 0.0)\n    {\n        _4405 = 1.0;\n    }\n    else\n    {\n        _4405 = mix(1.0, s, fade);\n    }\n    return _4405;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5687 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5693;\n    if (_5687)\n    {\n        _5693 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5693 = _5687;\n    }\n    bool _5699;\n    if (_5693)\n    {\n        _5699 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5699 = _5693;\n    }\n    if (_5699)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5711 = fa_light_texel(param);\n        float _5712 = _5711.z;\n        if (_5712 > 0.5)\n        {\n            traced = true;\n            float _5725 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5730 = fa_rt_slope;\n            float _5731 = ((0.00200000009499490261077880859375 * _5725) + 0.00999999977648258209228515625) + _5730;\n            vec4 _5737 = vec4(world, 1.0);\n            float _5742 = dot(fa_mesh_fs_params[28], _5737);\n            if (_5742 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5759 = vec2(dot(fa_mesh_fs_params[26], _5737), dot(fa_mesh_fs_params[27], _5737)) / vec2(_5742);\n                float _5764 = (_5759.x * 0.5) + 0.5;\n                float _5768;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5768 = (_5759.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5768 = 0.5 - (_5759.y * 0.5);\n                }\n                bool _5784 = _5764 >= 0.0;\n                bool _5790;\n                if (_5784)\n                {\n                    _5790 = _5764 < 1.0;\n                }\n                else\n                {\n                    _5790 = _5784;\n                }\n                bool _5796;\n                if (_5790)\n                {\n                    _5796 = _5768 >= 0.0;\n                }\n                else\n                {\n                    _5796 = _5790;\n                }\n                bool _5802;\n                if (_5796)\n                {\n                    _5802 = _5768 < 1.0;\n                }\n                else\n                {\n                    _5802 = _5796;\n                }\n                if (_5802)\n                {\n                    ivec2 _5809 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5820 = clamp(ivec2(vec2(_5764, _5768) * fa_mesh_fs_params[24].zw), ivec2(0), _5809 - ivec2(1));\n                    bool _5823 = _5712 < 1.5;\n                    float _5824;\n                    if (_5823)\n                    {\n                        _5824 = 1.0;\n                    }\n                    else\n                    {\n                        _5824 = (_5712 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5838 = texelFetch(fa_screen_tex_fa_shadow_smp, _5820, 0);\n                    bool _5841 = _5838.w > 0.5;\n                    bool _5851;\n                    if (_5841)\n                    {\n                        _5851 = abs(_5725 - _5838.x) <= _5731;\n                    }\n                    else\n                    {\n                        _5851 = _5841;\n                    }\n                    if (_5851)\n                    {\n                        best = mod(floor(_5838.z / _5824), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5820;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5820 + ivec2(-1);\n                        ivec2 param_2 = _5809;\n                        float param_3 = _5725;\n                        float param_4 = _5731;\n                        float param_5 = _5824;\n                        float param_6 = best;\n                        float _5876 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5876;\n                        ivec2 param_7 = _5820 + ivec2(0, -1);\n                        ivec2 param_8 = _5809;\n                        float param_9 = _5725;\n                        float param_10 = _5731;\n                        float param_11 = _5824;\n                        float param_12 = _5876;\n                        float _5890 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5890;\n                        ivec2 param_13 = _5820 + ivec2(1, -1);\n                        ivec2 param_14 = _5809;\n                        float param_15 = _5725;\n                        float param_16 = _5731;\n                        float param_17 = _5824;\n                        float param_18 = _5890;\n                        float _5904 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5904;\n                        ivec2 param_19 = _5820 + ivec2(-1, 0);\n                        ivec2 param_20 = _5809;\n                        float param_21 = _5725;\n                        float param_22 = _5731;\n                        float param_23 = _5824;\n                        float param_24 = _5904;\n                        float _5918 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5918;\n                        ivec2 param_25 = _5820 + ivec2(1, 0);\n                        ivec2 param_26 = _5809;\n                        float param_27 = _5725;\n                        float param_28 = _5731;\n                        float param_29 = _5824;\n                        float param_30 = _5918;\n                        float _5932 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5932;\n                        ivec2 param_31 = _5820 + ivec2(-1, 1);\n                        ivec2 param_32 = _5809;\n                        float param_33 = _5725;\n                        float param_34 = _5731;\n                        float param_35 = _5824;\n                        float param_36 = _5932;\n                        float _5946 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5946;\n                        ivec2 param_37 = _5820 + ivec2(0, 1);\n                        ivec2 param_38 = _5809;\n                        float param_39 = _5725;\n                        float param_40 = _5731;\n                        float param_41 = _5824;\n                        float param_42 = _5946;\n                        float _5960 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5960;\n                        ivec2 param_43 = _5820 + ivec2(1);\n                        ivec2 param_44 = _5809;\n                        float param_45 = _5725;\n                        float param_46 = _5731;\n                        float param_47 = _5824;\n                        float param_48 = _5960;\n                        float _5974 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5974;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5993 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5809.x, 0), 0);\n                        float _5997;\n                        if (_5823)\n                        {\n                            _5997 = _5993.y;\n                        }\n                        else\n                        {\n                            float _6005;\n                            if (_5712 < 2.5)\n                            {\n                                _6005 = _5993.z;\n                            }\n                            else\n                            {\n                                _6005 = _5993.w;\n                            }\n                            _5997 = _6005;\n                        }\n                        if (_5997 < 16777214.0)\n                        {\n                            float param_49 = _5997;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _6024 = !traced;\n    bool _6031;\n    if (!_6024)\n    {\n        _6031 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _6031 = _6024;\n    }\n    if (_6031)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _6044 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _6044;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _8175 = fa_mesh_fs_params[24].x < 0.5;\n    bool _8182;\n    if (!_8175)\n    {\n        _8182 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _8182 = _8175;\n    }\n    if (_8182)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _8195 = fa_light_texel(param);\n    float _8196 = _8195.y;\n    float len = _8196;\n    if (_8196 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8206 = fa_mesh_fs_params[71].x > 0.0;\n    bool _8214;\n    if (_8206)\n    {\n        _8214 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _8214 = _8206;\n    }\n    vec4 _8215;\n    if (_8214)\n    {\n        _8215 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _8215 = fa_mesh_fs_params[0];\n    }\n    float _8226 = length(world - _8215.xyz);\n    float _8235 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _8226);\n    if (_8235 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8241 = len;\n    float _8244 = min(_8241, 0.89999997615814208984375 * dist);\n    len = _8244;\n    float _8249 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8226);\n    float _8254 = _8249 + (0.5 * _8244);\n    vec3 _8260 = world + (gn * _8249);\n    float _8262 = fa_shadow_noise();\n    float occ = 0.0;\n    float _8323;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8277 = (float(k) + _8262) * 0.083333335816860198974609375;\n        vec3 _8285 = _8260 + (l * (_8277 * len));\n        vec4 _8291 = vec4(_8285, 1.0);\n        float _8296 = dot(fa_mesh_fs_params[28], _8291);\n        if (_8296 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _8314 = vec2(dot(fa_mesh_fs_params[26], _8291), dot(fa_mesh_fs_params[27], _8291)) / vec2(_8296);\n        float _8318 = _8314.x * 0.5;\n        float _8319 = _8318 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8323 = (_8314.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8323 = 0.5 - (_8314.y * 0.5);\n        }\n        bool _8339 = _8319 < 0.0;\n        bool _8346;\n        if (!_8339)\n        {\n            _8346 = _8319 >= 1.0;\n        }\n        else\n        {\n            _8346 = _8339;\n        }\n        bool _8353;\n        if (!_8346)\n        {\n            _8353 = _8323 < 0.0;\n        }\n        else\n        {\n            _8353 = _8346;\n        }\n        bool _8360;\n        if (!_8353)\n        {\n            _8360 = _8323 >= 1.0;\n        }\n        else\n        {\n            _8360 = _8353;\n        }\n        if (_8360)\n        {\n            break;\n        }\n        vec4 _8384 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_8319, _8323) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_8384.w < 0.5)\n        {\n            continue;\n        }\n        float _8402 = (dot(fa_mesh_fs_params[29].xyz, _8285) + fa_mesh_fs_params[29].w) - _8384.x;\n        if ((_8402 > _8249) && (_8402 < _8254))\n        {\n            occ = max(occ, (1.0 - (_8277 * _8277)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_8319, 0.5 - _8318), min(_8323, 1.0 - _8323))));\n        }\n    }\n    return 1.0 - (occ * _8235);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9100 = fa_baked_keep(param);\n    if (_9100 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _9126 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _16617 = _9126.color;\n    float _16618 = _9126.attenuation;\n    float _16619 = _9126.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _9130 = shadow_always || fa_light_is_area;\n    bool _9137;\n    if (!_9130)\n    {\n        _9137 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _9137 = _9130;\n    }\n    bool _9146;\n    if (!_9137)\n    {\n        _9146 = dot(seen, _9126.direction) > 0.0;\n    }\n    else\n    {\n        _9146 = _9137;\n    }\n    bool _9155;\n    if (!_9146)\n    {\n        _9155 = dot(coat, _9126.direction) > 0.0;\n    }\n    else\n    {\n        _9155 = _9146;\n    }\n    bool _9162;\n    if (_9155)\n    {\n        _9162 = _9126.type == 0;\n    }\n    else\n    {\n        _9162 = _9155;\n    }\n    if (_9162 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _9126.direction;\n        float _9173 = fa_shadow_factor(param_5, param_6);\n        _16619 = _9173;\n        _16617 = (_16617 * _9173) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9190;\n        if (_9155)\n        {\n            _9190 = _9126.type != 0;\n        }\n        else\n        {\n            _9190 = _9155;\n        }\n        bool _9196;\n        if (_9190)\n        {\n            _9196 = _16618 > 0.0;\n        }\n        else\n        {\n            _9196 = _9190;\n        }\n        if (_9196)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _9126.direction;\n            float _9215 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _16619 = _9215;\n            _16617 = (_16617 * _9215) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9234;\n    if (_9155)\n    {\n        _9234 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _9234 = _9155;\n    }\n    bool _9240;\n    if (_9234)\n    {\n        _9240 = _16618 > 0.0;\n    }\n    else\n    {\n        _9240 = _9234;\n    }\n    if (_9240)\n    {\n        float _9247;\n        if (_9126.type == 0)\n        {\n            _9247 = 1000000000.0;\n        }\n        else\n        {\n            _9247 = _9126._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _9126.direction;\n        float param_18 = _9247;\n        float _9265 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _16619 *= _9265;\n        _16617 *= _9265;\n    }\n    float _9278 = _16618;\n    float _9279 = _9278 * _9100;\n    _16618 = _9279;\n    vec3 _9283 = _16617;\n    vec3 _9284 = _9283 * _9100;\n    _16617 = _9284;\n    return LightSample(_9126.direction, _9284, _9279, _16619, _9126._distance, _9126.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _9355 = v - (n * dot(v, n));\n    vec3 t = _9355;\n    float _9359 = dot(_9355, _9355);\n    float l2 = _9359;\n    if (_9359 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _9369;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9369 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9369 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _9369;\n        l2 = dot(_9369, _9369);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9756;\n    if ((j == 0) || (j == 7))\n    {\n        _9756 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9766;\n        if ((j == 3) || (j == 4))\n        {\n            _9766 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9766 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9756 = _9766;\n    }\n    float _9787;\n    if ((j == 1) || (j == 2))\n    {\n        _9787 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9796;\n        if ((j == 5) || (j == 6))\n        {\n            _9796 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9796 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9787 = _9796;\n    }\n    return (pc + (ex * _9756)) + (ey * _9787);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _9404 = dot(a, a);\n    float _9408 = dot(b, b);\n    if ((_9404 < 1.0000000195414813782625560981111e-24) || (_9408 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9422 = a * inversesqrt(_9404);\n    vec3 _9427 = b * inversesqrt(_9408);\n    float _9431 = dot(_9422, _9427);\n    float _9434 = abs(_9431);\n    float g = (((((((((((0.0416471660137176513671875 * _9434) - 0.1924748718738555908203125) * _9434) + 0.4179156124591827392578125) * _9434) - 0.616057217121124267578125) * _9434) + 0.777722418308258056640625) * _9434) - 0.999542415142059326171875) * _9434) + 1.570791721343994140625;\n    if (_9431 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_9431 * _9431), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9422, _9427) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _9491 = a.z > 0.0;\n    bool _9495 = b.z > 0.0;\n    if (_9491 && _9495)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9491 != _9495)\n        {\n            vec3 _9530 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9530.z = 0.0;\n            if (_9491)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _9530;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9530;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _9530;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9530;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9579 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9605 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9631 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9657 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9579;\n    vec3 param_1 = _9605;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9605;\n    vec3 param_7 = _9631;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9631;\n    vec3 param_13 = _9657;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9657;\n    vec3 param_19 = _9579;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9825 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9843;\n    for (int k = 0; k < (2 * _9825); k++)\n    {\n        bool _9840 = k >= _9825;\n        if (_9840)\n        {\n            _9843 = k - _9825;\n        }\n        else\n        {\n            _9843 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9825 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9889 = 2 * _9843;\n            int param_4 = _9889 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9889 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9889 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9926 = bvec4(_9840);\n        vec4 param_16 = vec4(_9926.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9926.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9926.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9926.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9937 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9840)\n        {\n            vec2 _16954 = sum;\n            _16954.y = _16954.y + _9937;\n            sum = _16954;\n        }\n        else\n        {\n            vec2 _16957 = sum;\n            _16957.x = _16957.x + _9937;\n            sum = _16957;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9961 = fa_light_base(param);\n    int param_1 = _9961;\n    int param_2 = _9961 + 1;\n    int param_3 = _9961 + 2;\n    int param_4 = _9961 + 4;\n    vec4 _9983 = fa_light_texel(param_4);\n    int param_5 = _9961 + 5;\n    vec4 _9988 = fa_light_texel(param_5);\n    int param_6 = _9961 + 6;\n    vec4 _9993 = fa_light_texel(param_6);\n    float _9994 = _9993.w;\n    vec3 _9999 = fa_light_texel(param_1).xyz - world_pos;\n    bool _10001 = _9994 < 1.5;\n    bool _10008;\n    if (_10001)\n    {\n        _10008 = dot(normalize(fa_light_texel(param_3).xyz), _9999) >= 0.0;\n    }\n    else\n    {\n        _10008 = _10001;\n    }\n    if (_10008)\n    {\n        return vec3(0.0);\n    }\n    bool _10017 = (_9994 > 0.5) && _10001;\n    float _10021 = _10017 ? 1.0539000034332275390625 : 1.0;\n    vec3 _10024 = _9983.xyz;\n    float _10026 = _9983.w;\n    vec3 _10032 = _9988.xyz;\n    float _10034 = _9988.w;\n    vec3 up = _10032 * (_10034 * _10021);\n    float _10040;\n    if (_10017)\n    {\n        _10040 = (3.1415927410125732421875 * _10026) * _10026;\n    }\n    else\n    {\n        _10040 = (4.0 * _10026) * _10034;\n    }\n    if (_9994 > 1.5)\n    {\n        vec3 _10066 = cross(_10024, -_9999);\n        vec3 perp = _10066;\n        float _10070 = dot(_10066, _10066);\n        vec3 _10073;\n        if (_10070 > 1.0000000133514319600180897396058e-10)\n        {\n            _10073 = perp * inversesqrt(_10070);\n        }\n        else\n        {\n            _10073 = _10032;\n        }\n        perp = _10073;\n        up = _10073 * _10034;\n    }\n    float _10094 = max(_10040, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _10104 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _10104;\n    vec3 param_10 = n;\n    vec3 param_11 = _9999;\n    vec3 param_12 = _10104;\n    vec3 param_13 = n;\n    vec3 param_14 = _10024 * (_10026 * _10021);\n    vec3 param_15 = _10104;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _10135 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _10135;\n    vec2 param_21 = _10135 + vec2(64.0, 0.0);\n    vec4 _10145 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9994;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _10157 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10157.x) + (((f0 * _10145.x) + ((vec3(f90) - f0) * _10145.y)) * _10157.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9999, _9999)) + _10094) / _10094) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7786 = 1.0 / alpha;\n    return ((2.0 + _7786) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7786)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7821 = max(dot(L.nc, l), 0.0);\n    float _7827 = max(dot(L.nc, h), 0.0);\n    float _7836 = ((_7827 * _7827) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7836) * _7836)) * (0.5 / max(mix((2.0 * _7821) * L.coat_ndv, _7821 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7821)) * _7821;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _10194;\n    if (L.sheen_on)\n    {\n        _10194 = L.sheen_scale;\n    }\n    else\n    {\n        _10194 = 1.0;\n    }\n    vec3 result = base * (L.keep * _10194);\n    vec3 _10207 = normalize(l + v);\n    int param = li;\n    vec3 _10218 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10227 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10207), 0.0);\n        float param_3 = _10227;\n        float param_4 = ndv;\n        result += ((L.sheen * _10218) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10227)) * _10227) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _10207;\n        float param_8 = max(dot(v, _10207), 0.0);\n        result += (_10218 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7689 = tdh / at;\n    float _7693 = bdh / ab;\n    float _7705 = ((_7689 * _7689) + (_7693 * _7693)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7705) * _7705);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7889 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7893 = max(_7889 * 0.25, 1.0);\n    float _7915 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7919 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7915) * pow(sqrt(max(1.0 - (_7915 * _7915), 0.0)), _7889)) * (_7889 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7919) * pow(sqrt(max(1.0 - (_7919 * _7919), 0.0)), _7893)) * (_7893 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7966 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7979 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8045 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _8045) * _8045);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7979 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7966);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7979;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7979 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7966, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7966));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(ivec2 p, ivec2 size, float d)\n{\n    ivec2 _5345 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5352 = texelFetch(fa_screen_tex_fa_shadow_smp, _5345, 0);\n    float _5358 = abs(d - _5352.x);\n    if ((_5352.w > 0.5) && (_5358 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5358;\n        fa_rt_many_px = _5345;\n    }\n}\n\nvec3 fa_rt_many(vec3 world, vec3 diffuse_color, vec3 spec_color)\n{\n    vec4 _5375 = vec4(world, 1.0);\n    vec2 _5394 = vec2(dot(fa_mesh_fs_params[26], _5375), dot(fa_mesh_fs_params[27], _5375)) / vec2(max(dot(fa_mesh_fs_params[28], _5375), 9.9999997473787516355514526367188e-05));\n    float _5403;\n    if (fa_mesh_fs_params[24].y > 0.5)\n    {\n        _5403 = (_5394.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5403 = 0.5 - (_5394.y * 0.5);\n    }\n    ivec2 _5421 = ivec2(fa_mesh_fs_params[24].zw);\n    ivec2 _5432 = clamp(ivec2(vec2((_5394.x * 0.5) + 0.5, _5403) * fa_mesh_fs_params[24].zw), ivec2(0), _5421 - ivec2(1));\n    float _5441 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    ivec2 param = _5432;\n    ivec2 param_1 = _5421;\n    float param_2 = _5441;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5441)))\n    {\n        ivec2 param_3 = _5432 + ivec2(-1, 0);\n        ivec2 param_4 = _5421;\n        float param_5 = _5441;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        ivec2 param_6 = _5432 + ivec2(1, 0);\n        ivec2 param_7 = _5421;\n        float param_8 = _5441;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        ivec2 param_9 = _5432 + ivec2(0, -1);\n        ivec2 param_10 = _5421;\n        float param_11 = _5441;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        ivec2 param_12 = _5432 + ivec2(0, 1);\n        ivec2 param_13 = _5421;\n        float param_14 = _5441;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        ivec2 param_15 = _5432 + ivec2(-1);\n        ivec2 param_16 = _5421;\n        float param_17 = _5441;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        ivec2 param_18 = _5432 + ivec2(1, -1);\n        ivec2 param_19 = _5421;\n        float param_20 = _5441;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        ivec2 param_21 = _5432 + ivec2(-1, 1);\n        ivec2 param_22 = _5421;\n        float param_23 = _5441;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        ivec2 param_24 = _5432 + ivec2(1);\n        ivec2 param_25 = _5421;\n        float param_26 = _5441;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        ivec2 param_27 = _5432 + ivec2(-2, 0);\n        ivec2 param_28 = _5421;\n        float param_29 = _5441;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        ivec2 param_30 = _5432 + ivec2(2, 0);\n        ivec2 param_31 = _5421;\n        float param_32 = _5441;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        ivec2 param_33 = _5432 + ivec2(0, -2);\n        ivec2 param_34 = _5421;\n        float param_35 = _5441;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        ivec2 param_36 = _5432 + ivec2(0, 2);\n        ivec2 param_37 = _5421;\n        float param_38 = _5441;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        ivec2 param_39 = _5432 + ivec2(-2);\n        ivec2 param_40 = _5421;\n        float param_41 = _5441;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        ivec2 param_42 = _5432 + ivec2(2, -2);\n        ivec2 param_43 = _5421;\n        float param_44 = _5441;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        ivec2 param_45 = _5432 + ivec2(-2, 2);\n        ivec2 param_46 = _5421;\n        float param_47 = _5441;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        ivec2 param_48 = _5432 + ivec2(2);\n        ivec2 param_49 = _5421;\n        float param_50 = _5441;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        ivec2 param_51 = _5432 + ivec2(-3, 0);\n        ivec2 param_52 = _5421;\n        float param_53 = _5441;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        ivec2 param_54 = _5432 + ivec2(3, 0);\n        ivec2 param_55 = _5421;\n        float param_56 = _5441;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        ivec2 param_57 = _5432 + ivec2(0, -3);\n        ivec2 param_58 = _5421;\n        float param_59 = _5441;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        ivec2 param_60 = _5432 + ivec2(0, 3);\n        ivec2 param_61 = _5421;\n        float param_62 = _5441;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return vec3(0.0);\n    }\n    int _5655 = _5421.x;\n    return (diffuse_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(2 * _5655, 0), 0).xyz) + (spec_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(_5655, 0), 0).yzw);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6954 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6957 = _6954.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6957 * _6957, exp2((-9.27999973297119140625) * ndv)) * _6957) + _6954.y)) + _6954.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6389 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6396 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6403 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6409 = dot(bx.xyz, d);\n    float _6413 = dot(by.xyz, d);\n    float _6417 = dot(bz.xyz, d);\n    float _6423;\n    if (_6409 > 9.9999999747524270787835121154785e-07)\n    {\n        _6423 = (1.0 - _6389) / _6409;\n    }\n    else\n    {\n        float _6437;\n        if (_6409 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6437 = ((-1.0) - _6389) / _6409;\n        }\n        else\n        {\n            _6437 = 1000000015047466219876688855040.0;\n        }\n        _6423 = _6437;\n    }\n    float tx = _6423;\n    float _6454;\n    if (_6413 > 9.9999999747524270787835121154785e-07)\n    {\n        _6454 = (1.0 - _6396) / _6413;\n    }\n    else\n    {\n        float _6467;\n        if (_6413 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6467 = ((-1.0) - _6396) / _6413;\n        }\n        else\n        {\n            _6467 = 1000000015047466219876688855040.0;\n        }\n        _6454 = _6467;\n    }\n    float ty = _6454;\n    float _6483;\n    if (_6417 > 9.9999999747524270787835121154785e-07)\n    {\n        _6483 = (1.0 - _6403) / _6417;\n    }\n    else\n    {\n        float _6496;\n        if (_6417 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6496 = ((-1.0) - _6403) / _6417;\n        }\n        else\n        {\n            _6496 = 1000000015047466219876688855040.0;\n        }\n        _6483 = _6496;\n    }\n    float _6508 = tx;\n    float _6511 = (_6508 > 0.0) ? _6508 : 1000000015047466219876688855040.0;\n    tx = _6511;\n    float _6512 = ty;\n    float _6515 = (_6512 > 0.0) ? _6512 : 1000000015047466219876688855040.0;\n    ty = _6515;\n    float _6525 = min(_6511, min(_6515, (_6483 > 0.0) ? _6483 : 1000000015047466219876688855040.0));\n    if (_6525 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6541 = (fa_world_pos + (d * _6525)) - posw.xyz;\n    vec3 _6546;\n    if (dot(_6541, _6541) > 1.0000000133514319600180897396058e-10)\n    {\n        _6546 = normalize(_6541);\n    }\n    else\n    {\n        _6546 = d;\n    }\n    return _6546;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _6222;\n    if (lv == 0)\n    {\n        _6222 = 0.0;\n    }\n    else\n    {\n        _6222 = res + 2.0;\n    }\n    float _6232;\n    if (lv == 0)\n    {\n        _6232 = 0.0;\n    }\n    else\n    {\n        _6232 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_6222, _6232)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _6278;\n    if (res > 64.5)\n    {\n        _6278 = 5.0;\n    }\n    else\n    {\n        _6278 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6293 = clamp(rough, 0.0, 1.0) * (_6278 - 1.0);\n    int _6300 = int(min(floor(_6293), _6278 - 2.0));\n    float _6305 = _6293 - float(_6300);\n    vec3 param = d;\n    vec2 _6309 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6300;\n    vec2 param_4 = _6309;\n    vec3 _6319 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6305 < 0.00200000009499490261077880859375)\n    {\n        return _6319;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6300 + 1;\n    vec2 param_8 = _6309;\n    return mix(_6319, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_6305));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6572 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6576 = _6572 > 0.0005000000237487256526947021484375;\n    bool _6582;\n    if (_6576)\n    {\n        _6582 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6582 = _6576;\n    }\n    if (_6582)\n    {\n        float _6588 = rough * rough;\n        float _6617 = 0.60000002384185791015625 * _6588;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6588)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6617, 0.0500000007450580596923828125 + _6617, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6588 * 0.60000002384185791015625)) * _6572;\n    }\n    vec4 _6681;\n    vec4 _6702;\n    vec4 _6716;\n    vec4 _6730;\n    vec4 _6744;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6572;\n        bool _6671;\n        if (_6576)\n        {\n            _6671 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6671 = _6576;\n        }\n        bool run = _6671;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6681 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6681 = fa_mesh_fs_params[47];\n            }\n            origin = _6681.xy;\n            res = _6681.z;\n            wgt = _6681.w;\n            run = _6681.w > 0.0;\n            if (t == 1)\n            {\n                _6702 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6702 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6716 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6716 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6730 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6730 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6744 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6744 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6702;\n                vec4 param_2 = _6716;\n                vec4 param_3 = _6730;\n                vec4 param_4 = _6744;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _7509 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7509, _7509) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_7509), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7537;\n            if (L.aniso >= 0.0)\n            {\n                _7537 = L.b;\n            }\n            else\n            {\n                _7537 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7537, v), _7537), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7568 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7568.x) + (vec3(L.f90) * _7568.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7638 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7638.x) + _7638.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(vec3 n, float roughness)\n{\n    float _14155 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_14155 > 0.0))\n    {\n        return 1.0;\n    }\n    vec3 param = n;\n    return mix(1.0, clamp((dot(fa_pv_light, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / max(dot(fa_ambient_light(param), vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _14155);\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _8505 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _8509 = fa_xm_origin(param_1);\n    vec2 _8515 = (uv * _8505) - vec2(0.5);\n    vec2 _8518 = fract(_8515);\n    vec2 _8521 = floor(_8515);\n    vec2 param_2 = _8505;\n    vec2 param_3 = _8509;\n    vec2 param_4 = _8521;\n    vec2 param_5 = _8505;\n    vec2 param_6 = _8509;\n    vec2 param_7 = _8521 + vec2(1.0, 0.0);\n    vec2 param_8 = _8505;\n    vec2 param_9 = _8509;\n    vec2 param_10 = _8521 + vec2(0.0, 1.0);\n    vec2 param_11 = _8505;\n    vec2 param_12 = _8509;\n    vec2 param_13 = _8521 + vec2(1.0);\n    vec3 _8563 = vec3(_8518.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8563), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8563), vec3(_8518.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8582 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8586 = clamp(lod, 0.0, _8582);\n    int _8590 = int(floor(_8586));\n    int param = _8590;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8600 = float(_8590);\n    float _8601 = _8586 - _8600;\n    bool _8603 = _8601 > 0.001000000047497451305389404296875;\n    bool _8610;\n    if (_8603)\n    {\n        _8610 = _8600 < _8582;\n    }\n    else\n    {\n        _8610 = _8603;\n    }\n    if (_8610)\n    {\n        int param_2 = _8590 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8601));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8636 = fa_env_brdf(param, param_1);\n    vec3 _8660 = ((vec3(1.0) - clamp((f0 * _8636.x) + (vec3(f90) * _8636.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8660;\n    float _8666 = max(s.thickness, 0.0);\n    bool _8671 = _8666 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8671)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8666);\n    }\n    bool _8696 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8702;\n    if (_8696)\n    {\n        _8702 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8702 = _8696;\n    }\n    bool _8709;\n    if (!_8702)\n    {\n        _8709 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8709 = _8702;\n    }\n    if (_8709)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8724 = vec4(fa_world_pos, 1.0);\n    float _8729 = dot(fa_mesh_fs_params[28], _8724);\n    vec2 uv0 = vec2(0.5);\n    if (_8729 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8747 = vec2(dot(fa_mesh_fs_params[26], _8724), dot(fa_mesh_fs_params[27], _8724)) / vec2(_8729);\n        float _8755;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8755 = (_8747.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8755 = 0.5 - (_8747.y * 0.5);\n        }\n        uv0 = vec2((_8747.x * 0.5) + 0.5, _8755);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8776 = fa_xm_size(param_2);\n        vec2 _8784 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8776);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8784), 0).w > 0.5)\n        {\n            int _8804 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8826 = abs(dx) > _8804;\n                    bool _8834;\n                    if (!_8826)\n                    {\n                        _8834 = abs(dy) > _8804;\n                    }\n                    else\n                    {\n                        _8834 = _8826;\n                    }\n                    if (_8834)\n                    {\n                        continue;\n                    }\n                    vec4 _8855 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8784 + vec2(float(dx), float(dy)), vec2(0.0), _8776 - vec2(1.0))), 0);\n                    if (_8855.w > 0.5)\n                    {\n                        acc += _8855.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8660 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8671)\n    {\n        vec4 _8903 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8666), 1.0);\n        float _8908 = dot(fa_mesh_fs_params[28], _8903);\n        uv = vec2(0.5);\n        if (_8908 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8925 = vec2(dot(fa_mesh_fs_params[26], _8903), dot(fa_mesh_fs_params[27], _8903)) / vec2(_8908);\n            float _8933;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8933 = (_8925.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8933 = 0.5 - (_8925.y * 0.5);\n            }\n            uv = vec2((_8925.x * 0.5) + 0.5, _8933);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4949 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4952;\n            if (_4949 == 0)\n            {\n                _4952 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4960;\n                if (_4949 == 1)\n                {\n                    _4960 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4968;\n                    if (_4949 == 2)\n                    {\n                        _4968 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4976;\n                        if (_4949 == 3)\n                        {\n                            _4976 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4986 = bvec3(_4949 == 4);\n                            _4976 = vec3(_4986.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4986.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4986.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4968 = _4976;\n                    }\n                    _4960 = _4968;\n                }\n                _4952 = _4960;\n            }\n            paint = mix(_4952, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _5008 = int(fa_shadows[25].x + 0.5);\n    float _5018 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _5021 = _5008 > 0;\n    bool _5030;\n    if (_5021)\n    {\n        int param = _5008 - 1;\n        _5030 = _5018 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5030 = _5021;\n    }\n    if (_5030)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5034 = _5008 > 1;\n        bool _5041;\n        if (_5034)\n        {\n            _5041 = _5018 > fa_shadows[24].x;\n        }\n        else\n        {\n            _5041 = _5034;\n        }\n        if (_5041)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5045 = _5008 > 2;\n        bool _5052;\n        if (_5045)\n        {\n            _5052 = _5018 > fa_shadows[24].y;\n        }\n        else\n        {\n            _5052 = _5045;\n        }\n        if (_5052)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5056 = _5008 > 3;\n        bool _5063;\n        if (_5056)\n        {\n            _5063 = _5018 > fa_shadows[24].z;\n        }\n        else\n        {\n            _5063 = _5056;\n        }\n        if (_5063)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _14207 = int(fa_pv_info.x + 0.5);\n    vec3 _14211;\n    if (_14207 == 0)\n    {\n        _14211 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _14218;\n        if (_14207 == 1)\n        {\n            _14218 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _14228 = bvec3(_14207 == 2);\n            _14218 = vec3(_14228.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _14228.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _14228.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _14211 = _14218;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _14211 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _10747 = ivec2(frag) & ivec2(3);\n    int _10750 = _10747.x;\n    int _10753 = _10747.y;\n    int _10754 = _10753 & 1;\n    int _10767 = _10753 >> 1;\n    return (float((4 * ((2 * ((_10750 & 1) ^ _10754)) + _10754)) + ((2 * ((_10750 >> 1) ^ _10767)) + _10767)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _10790 = fa_mesh_fs_params[55].z > 0.5;\n    if (_10790)\n    {\n        vec3 param = c;\n        vec3 _10795 = fa_linear_to_srgb(param);\n        c = _10795;\n    }\n    float _10800 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _10805;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _10815;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _10815 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _10815 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_10815, 0.0);\n        _10805 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10805 = 0.5;\n    }\n    c = floor((c * _10800) + vec3(_10805)) / vec3(_10800);\n    if (_10790)\n    {\n        vec3 param_2 = c;\n        vec3 _10845 = fa_srgb_to_linear(param_2);\n        c = _10845;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _16085 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _16085 = -_16085;\n    }\n    vec2 param = fa_uv;\n    vec2 _15114 = fa_retro_uv(param);\n    bool _15121 = fa_mesh_fs_params[71].x > 0.0;\n    bool _15129;\n    if (_15121)\n    {\n        _15129 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _15129 = _15121;\n    }\n    vec4 _15130;\n    if (_15129)\n    {\n        _15130 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _15130 = fa_mesh_fs_params[0];\n    }\n    vec3 _15142 = normalize(_15130.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _16085, fa_world_tangent, _15114, fa_vertex_color, _15142, gl_FrontFacing);\n    Surface _15150 = fa_standard_surface(param_2);\n    vec3 _16116 = _15150.albedo;\n    float _16117 = _15150.alpha;\n    vec3 _16118 = _15150.normal;\n    float _16119 = _15150.metallic;\n    float _16120 = _15150.roughness;\n    float _16121 = _15150.occlusion;\n    vec3 _16122 = _15150.emission;\n    float _16123 = _15150.clearcoat;\n    float _16124 = _15150.clearcoat_roughness;\n    vec3 _16125 = _15150.sheen_color;\n    float _16126 = _15150.sheen_roughness;\n    float _16127 = _15150.anisotropy;\n    float _16128 = _15150.anisotropy_rotation;\n    float _16129 = _15150.specular;\n    float _16130 = _15150.ior;\n    vec3 _16131 = _15150.specular_color;\n    float _16132 = _15150.transmission;\n    float _16133 = _15150.thickness;\n    vec3 _16134 = _15150.attenuation_color;\n    float _16135 = _15150.attenuation_distance;\n    float _16136 = _15150.hair;\n    float _16137 = _15150.hair_shift;\n    float _16138 = _15150.hair_secondary_shift;\n    vec3 _16139 = _15150.hair_secondary_color;\n    float _16140 = _15150.hair_wrap;\n    vec2 _16141 = _15150.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _16085, fa_world_tangent, _15114, fa_vertex_color, _15142, gl_FrontFacing);\n    Surface param_4 = _15150;\n    surface(param_3, param_4);\n    _16116 = param_4.albedo;\n    _16117 = param_4.alpha;\n    _16118 = param_4.normal;\n    _16119 = param_4.metallic;\n    _16120 = param_4.roughness;\n    _16121 = param_4.occlusion;\n    _16122 = param_4.emission;\n    _16123 = param_4.clearcoat;\n    _16124 = param_4.clearcoat_roughness;\n    _16125 = param_4.sheen_color;\n    _16126 = param_4.sheen_roughness;\n    _16127 = param_4.anisotropy;\n    _16128 = param_4.anisotropy_rotation;\n    _16129 = param_4.specular;\n    _16130 = param_4.ior;\n    _16131 = param_4.specular_color;\n    _16132 = param_4.transmission;\n    _16133 = param_4.thickness;\n    _16134 = param_4.attenuation_color;\n    _16135 = param_4.attenuation_distance;\n    _16136 = param_4.hair;\n    _16137 = param_4.hair_shift;\n    _16138 = param_4.hair_secondary_shift;\n    _16139 = param_4.hair_secondary_color;\n    _16140 = param_4.hair_wrap;\n    _16141 = param_4.hair_flow;\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        vec3 param_5 = fa_world_pos;\n        Surface param_6 = Surface(_16116, _16117, _16118, _16119, _16120, _16121, _16122, _16123, _16124, _16125, _16126, _16127, _16128, _16129, _16130, _16131, _16132, _16133, _16134, _16135, _16136, _16137, _16138, _16139, _16140, _16141);\n        fa_ground_blend(param_5, param_6);\n        _16116 = param_6.albedo;\n        _16117 = param_6.alpha;\n        _16118 = param_6.normal;\n        _16119 = param_6.metallic;\n        _16120 = param_6.roughness;\n        _16121 = param_6.occlusion;\n        _16122 = param_6.emission;\n        _16123 = param_6.clearcoat;\n        _16124 = param_6.clearcoat_roughness;\n        _16125 = param_6.sheen_color;\n        _16126 = param_6.sheen_roughness;\n        _16127 = param_6.anisotropy;\n        _16128 = param_6.anisotropy_rotation;\n        _16129 = param_6.specular;\n        _16130 = param_6.ior;\n        _16131 = param_6.specular_color;\n        _16132 = param_6.transmission;\n        _16133 = param_6.thickness;\n        _16134 = param_6.attenuation_color;\n        _16135 = param_6.attenuation_distance;\n        _16136 = param_6.hair;\n        _16137 = param_6.hair_shift;\n        _16138 = param_6.hair_secondary_shift;\n        _16139 = param_6.hair_secondary_color;\n        _16140 = param_6.hair_wrap;\n        _16141 = param_6.hair_flow;\n    }\n    vec3 param_7 = fa_world_pos;\n    vec3 param_8 = _16085;\n    vec3 param_9 = _16116;\n    vec3 param_10 = _16118;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _16116 = param_9;\n    _16118 = param_10;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_11 = Surface(_16116, _16117, _16118, _16119, _16120, _16121, _16122, _16123, _16124, _16125, _16126, _16127, _16128, _16129, _16130, _16131, _16132, _16133, _16134, _16135, _16136, _16137, _16138, _16139, _16140, _16141);\n        vec3 param_12 = _16085;\n        fa_apply_weather(param_11, param_12);\n        _16116 = param_11.albedo;\n        _16117 = param_11.alpha;\n        _16118 = param_11.normal;\n        _16119 = param_11.metallic;\n        _16120 = param_11.roughness;\n        _16121 = param_11.occlusion;\n        _16122 = param_11.emission;\n        _16123 = param_11.clearcoat;\n        _16124 = param_11.clearcoat_roughness;\n        _16125 = param_11.sheen_color;\n        _16126 = param_11.sheen_roughness;\n        _16127 = param_11.anisotropy;\n        _16128 = param_11.anisotropy_rotation;\n        _16129 = param_11.specular;\n        _16130 = param_11.ior;\n        _16131 = param_11.specular_color;\n        _16132 = param_11.transmission;\n        _16133 = param_11.thickness;\n        _16134 = param_11.attenuation_color;\n        _16135 = param_11.attenuation_distance;\n        _16136 = param_11.hair;\n        _16137 = param_11.hair_shift;\n        _16138 = param_11.hair_secondary_shift;\n        _16139 = param_11.hair_secondary_color;\n        _16140 = param_11.hair_wrap;\n        _16141 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _16116;\n    }\n    else\n    {\n        vec3 _15214 = normalize(_16118);\n        bool _15220 = fa_mesh_fs_params[54].y > 0.5;\n        bool _15226;\n        if (_15220)\n        {\n            _15226 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _15226 = _15220;\n        }\n        if (_15226)\n        {\n            vec3 param_13 = _15214;\n            vec3 param_14 = _15142;\n            fa_pv_apply(param_13, param_14);\n        }\n        float _15237 = clamp(_16119, 0.0, 1.0);\n        float _15241 = clamp(_16120, 0.0500000007450580596923828125, 1.0);\n        float _15245 = _15241 * _15241;\n        float _15249 = _15245 * _15245;\n        float _15254 = max(dot(_15214, _15142), 9.9999997473787516355514526367188e-05);\n        float _15260 = 1.0 - _15237;\n        float _15261 = clamp(_16132, 0.0, 1.0) * _15260;\n        vec3 _15270 = (_16116 * _15260) * (1.0 - _15261);\n        vec3 _15277 = mix(vec3(0.039999999105930328369140625), _16116, vec3(_15237));\n        vec3 f0 = _15277;\n        SurfaceInput param_15 = SurfaceInput(fa_world_pos, _16085, fa_world_tangent, _15114, fa_vertex_color, _15142, gl_FrontFacing);\n        Surface param_16 = Surface(_16116, _16117, _16118, _16119, _16120, _16121, _16122, _16123, _16124, _16125, _16126, _16127, _16128, _16129, _16130, _16131, _16132, _16133, _16134, _16135, _16136, _16137, _16138, _16139, _16140, _16141);\n        vec3 param_17 = _15214;\n        vec3 param_18 = _15142;\n        float param_19 = _15237;\n        float param_20 = _15241;\n        vec3 param_21 = _15277;\n        FaLayers _15293 = fa_layers_setup(param_15, param_16, param_17, param_18, param_19, param_20, param_21);\n        f0 = param_21;\n        vec3 param_22 = _15214;\n        vec3 lit = (fa_indirect_diffuse(param_22) * _15270) * _16121;\n        if (_15293.on)\n        {\n            lit *= _15293.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (fa_mesh_fs_params[53].z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        vec3 _15391;\n        float _15462;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_23 = ln;\n            int _15334 = fa_cl_light(param_23);\n            int param_24 = _15334;\n            if (fa_baked_keep(param_24) <= 0.0)\n            {\n                continue;\n            }\n            bool _15348 = (fa_mesh_fs_params[53].z > 0.5) && (ln >= fa_cl_ndir);\n            bool _15355;\n            if (_15348)\n            {\n                int param_25 = _15334;\n                _15355 = !fa_light_looped(param_25);\n            }\n            else\n            {\n                _15355 = _15348;\n            }\n            if (_15355)\n            {\n                continue;\n            }\n            vec3 sgn = _16085;\n            bool _15364 = fa_mesh_fs_params[59].x > 0.0;\n            bool _15371;\n            if (_15364)\n            {\n                int param_26 = _15334;\n                _15371 = fa_light_type(param_26) < 2.5;\n            }\n            else\n            {\n                _15371 = _15364;\n            }\n            if (_15371)\n            {\n                int param_27 = _15334;\n                vec3 param_28 = fa_world_pos;\n                vec3 param_29 = _16085;\n                sgn = fa_leaf_shadow_normal(param_27, param_28, param_29);\n            }\n            bool _15390;\n            if (_15293.on)\n            {\n                _15390 = _15293.coat > 0.0;\n            }\n            else\n            {\n                _15390 = _15293.on;\n            }\n            if (_15390)\n            {\n                _15391 = _15293.nc;\n            }\n            else\n            {\n                _15391 = _15214;\n            }\n            bool _15411;\n            if (!_15364)\n            {\n                _15411 = _15293.on && _15293.hair_on;\n            }\n            else\n            {\n                _15411 = _15364;\n            }\n            int param_30 = _15334;\n            vec3 param_31 = fa_world_pos;\n            vec3 param_32 = sgn;\n            vec3 param_33 = _15214;\n            vec3 param_34 = _15391;\n            bool param_35 = _15411;\n            LightSample _15426 = fa_light_shadowed(param_30, param_31, param_32, param_33, param_34, param_35);\n            float _15433 = dot(_15214, _15426.direction);\n            float _15434 = max(_15433, 0.0);\n            float _15440 = _15426.attenuation * _15426.shadow;\n            vec3 _15445 = normalize(_15426.direction + _15142);\n            float _15450 = max(dot(_15214, _15445), 0.0);\n            float _15455 = max(dot(_15142, _15445), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_15293.on)\n                {\n                    _15462 = _15293.f90;\n                }\n                else\n                {\n                    _15462 = 1.0;\n                }\n                int param_36 = _15334;\n                vec3 param_37 = fa_world_pos;\n                vec3 param_38 = _15214;\n                vec3 param_39 = _15142;\n                vec3 param_40 = _15270;\n                vec3 param_41 = f0;\n                float param_42 = _15462;\n                float param_43 = _15241;\n                float param_44 = _15254;\n                float param_45 = _15440;\n                vec3 area = fa_area_shade(param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                if (_15293.on)\n                {\n                    FaLayers param_46 = _15293;\n                    vec3 param_47 = area;\n                    int param_48 = _15334;\n                    vec3 param_49 = _15214;\n                    vec3 param_50 = _15142;\n                    vec3 param_51 = _15426.direction;\n                    float param_52 = _15254;\n                    float param_53 = _15440;\n                    area = fa_area_layers(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_15293.on)\n                {\n                    FaLayers param_54 = _15293;\n                    vec3 param_55 = _15270;\n                    vec3 param_56 = f0;\n                    vec3 param_57 = _15214;\n                    vec3 param_58 = _15142;\n                    vec3 param_59 = _15426.direction;\n                    vec3 param_60 = _15445;\n                    float param_61 = _15434;\n                    float param_62 = _15254;\n                    float param_63 = _15450;\n                    float param_64 = _15455;\n                    float param_65 = _15245;\n                    float param_66 = _15249;\n                    int param_67 = _15334;\n                    lit += (fa_layers_light(param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66) * ((fa_light_rgb(param_67) * fa_light_tint) * _15440));\n                }\n                else\n                {\n                    float _15566 = ((_15450 * _15450) * (_15249 - 1.0)) + 1.0;\n                    int param_68 = _15334;\n                    lit += (((_15270 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _15455, 5.0))) * (((_15249 / ((3.1415927410125732421875 * _15566) * _15566)) * (0.5 / max(mix((2.0 * _15434) * _15254, _15434 + _15254, _15245), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _15434))) * (fa_light_rgb(param_68) * fa_light_tint)) * (_15434 * _15440));\n                }\n            }\n            if (_15364 && (!fa_light_is_area))\n            {\n                float _15634 = clamp(-_15433, 0.0, 1.0);\n                if (_15634 > 0.0)\n                {\n                    int param_69 = _15334;\n                    lit += (((_15270 * fa_mesh_fs_params[60].xyz) * (fa_light_rgb(param_69) * fa_light_tint)) * (((_15440 * _15634) * pow(clamp(dot(_15142, -_15426.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[59].y)) * fa_mesh_fs_params[59].x));\n                }\n            }\n        }\n        if (fa_mesh_fs_params[53].z > 0.5)\n        {\n            vec3 param_70 = fa_world_pos;\n            vec3 param_71 = _15270;\n            vec3 param_72 = max(f0, vec3(0.039999999105930328369140625));\n            vec3 _15685 = fa_rt_many(param_70, param_71, param_72);\n            lit += _15685;\n        }\n        FaLayers param_73 = _15293;\n        vec3 param_74 = _15214;\n        vec3 param_75 = _15142;\n        vec3 param_76 = f0;\n        float param_77 = _15241;\n        float param_78 = _16121;\n        vec3 param_79 = _15214;\n        float param_80 = _15241;\n        lit += (fa_layers_ibl(param_73, param_74, param_75, param_76, param_77, param_78) * fa_pv_reflect(param_79, param_80));\n        if (_15261 > 0.0)\n        {\n            float _15716;\n            if (_15293.on)\n            {\n                _15716 = _15293.f90;\n            }\n            else\n            {\n                _15716 = 1.0;\n            }\n            float _15724;\n            if (_15293.on)\n            {\n                _15724 = _15293.base_scale;\n            }\n            else\n            {\n                _15724 = 1.0;\n            }\n            Surface param_81 = Surface(_16116, _16117, _16118, _16119, _16120, _16121, _16122, _16123, _16124, _16125, _16126, _16127, _16128, _16129, _16130, _16131, _16132, _16133, _16134, _16135, _16136, _16137, _16138, _16139, _16140, _16141);\n            vec3 param_82 = _15214;\n            vec3 param_83 = _15142;\n            float param_84 = _15241;\n            vec3 param_85 = f0;\n            float param_86 = _15716;\n            float param_87 = _15724;\n            float param_88 = _15261;\n            float param_89 = fa_tr_blend;\n            vec3 _15748 = fa_transmitted(param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89);\n            fa_tr_blend = param_89;\n            lit += _15748;\n        }\n        result = lit;\n    }\n    vec3 _15755 = result;\n    vec3 _15756 = _15755 + _16122;\n    result = _15756;\n    vec3 param_90 = _15756;\n    vec3 param_91 = fa_world_pos;\n    vec3 _15762 = fa_shadow_debug(param_90, param_91);\n    result = _15762;\n    vec3 param_92 = _15762;\n    result = fa_pv_debug(param_92);\n    bool _15768 = fa_mesh_fs_params[7].w > 0.0;\n    bool _15775;\n    if (!_15768)\n    {\n        _15775 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _15775 = _15768;\n    }\n    if (_15775)\n    {\n        bool _15791;\n        if (_15121)\n        {\n            _15791 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _15791 = _15121;\n        }\n        vec4 _15792;\n        if (_15791)\n        {\n            _15792 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _15792 = fa_mesh_fs_params[0];\n        }\n        vec3 _15802 = fa_world_pos - _15792.xyz;\n        float _15808 = dot(_15802, fa_mesh_fs_params[9].xyz);\n        bool _15812 = fa_mesh_fs_params[9].w > 0.5;\n        float _15813;\n        if (_15812)\n        {\n            _15813 = _15808;\n        }\n        else\n        {\n            _15813 = length(_15802);\n        }\n        float _15825 = _15813 - fa_mesh_fs_params[8].x;\n        if (_15825 > 0.0)\n        {\n            float _15834 = fa_mesh_fs_params[7].w * _15825;\n            float tau = _15834 * _15834;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _15850;\n                if (_15812)\n                {\n                    _15850 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _15808);\n                }\n                else\n                {\n                    bool _15870;\n                    if (_15121)\n                    {\n                        _15870 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _15870 = _15121;\n                    }\n                    vec4 _15871;\n                    if (_15870)\n                    {\n                        _15871 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _15871 = fa_mesh_fs_params[0];\n                    }\n                    _15850 = _15871.y;\n                }\n                float _15890 = mix(_15850, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _15813, 0.0, 1.0));\n                float _15894 = fa_world_pos.y - _15890;\n                float _15899 = _15890 - fa_mesh_fs_params[8].z;\n                float _15904 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _15907 = _15899 <= 0.0;\n                bool _15908 = !_15907;\n                bool _15914;\n                if (_15908)\n                {\n                    _15914 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15914 = _15907;\n                }\n                float _15915;\n                if (_15914)\n                {\n                    _15915 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _15915 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _15899, 80.0));\n                }\n                bool _15942;\n                if (_15908)\n                {\n                    _15942 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15942 = _15907;\n                }\n                float _15943;\n                if (_15942)\n                {\n                    _15943 = fa_mesh_fs_params[8].y * _15899;\n                }\n                else\n                {\n                    _15943 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _15899, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _15968 = _15904 <= 0.0;\n                bool _15975;\n                if (!_15968)\n                {\n                    _15975 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15975 = _15968;\n                }\n                float _15976;\n                if (_15975)\n                {\n                    _15976 = fa_mesh_fs_params[8].y * _15904;\n                }\n                else\n                {\n                    _15976 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _15904, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _16003;\n                if (abs(_15894) < 0.001000000047497451305389404296875)\n                {\n                    _16003 = _15915;\n                }\n                else\n                {\n                    _16003 = (_15976 - _15943) / _15894;\n                }\n                tau += (_15825 * max(_16003, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_15813 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _16056 = 1.0 - fa_tr_blend;\n        result /= vec3(_16056);\n        _16117 *= _16056;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_93 = result;\n        vec3 _16073 = fa_retro_depth(param_93);\n        result = _16073;\n    }\n    fa_frag_color = vec4(result, _16117);\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_970",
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
            "inst_name": "_2666",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_970",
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
            "inst_name": "_2666",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_970",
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
            "inst_name": "_2666",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_970",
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
            "inst_name": "_2666",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _671;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _671 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _671 = uv;\n    }\n    return _671;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _214;\n    if (info.x < 0.0)\n    {\n        _214 = (-1.0) - info.x;\n    }\n    else\n    {\n        _214 = info.x;\n    }\n    int _226 = int(_214);\n    int param = _226 + (level >> 1);\n    vec4 _233 = fa_vt_texel(param);\n    vec2 _238;\n    if ((level & 1) == 0)\n    {\n        _238 = _233.xy;\n    }\n    else\n    {\n        _238 = _233.zw;\n    }\n    vec2 _257 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _260 = fract(uv);\n    vec2 _275 = min(floor((_260 * _257) * vec2(0.0078125)), ceil(_257 * vec2(0.0078125)) - vec2(1.0));\n    int _291 = (int(_238.x) + (int(_275.y) * int(_238.y))) + int(_275.x);\n    int param_1 = (_226 + 8) + (_291 >> 2);\n    vec4 _300 = fa_vt_texel(param_1);\n    int _303 = _291 & 3;\n    float _307;\n    if (_303 == 0)\n    {\n        _307 = _300.x;\n    }\n    else\n    {\n        float _315;\n        if (_303 == 1)\n        {\n            _315 = _300.y;\n        }\n        else\n        {\n            float _323;\n            if (_303 == 2)\n            {\n                _323 = _300.z;\n            }\n            else\n            {\n                _323 = _300.w;\n            }\n            _315 = _323;\n        }\n        _307 = _315;\n    }\n    float _337 = max(_307 - 1.0, 0.0);\n    float _342 = floor(_337 * 0.000244140625);\n    float _347 = _337 - (_342 * 4096.0);\n    float _352 = floor(_347 * 0.015625);\n    vec2 _368 = max(floor(info.yz * exp2(-_342)), vec2(1.0));\n    return vec4((((vec2(_347 - (_352 * 64.0), _352) * 136.0) + vec2(4.0)) + clamp((_260 * _368) - (min(floor(_275 * exp2(float(level) - _342)), ceil(_368 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _368 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _425 = dx * info.yz;\n    vec2 _430 = dy * info.yz;\n    float _434 = dot(_425, _425);\n    float _438 = dot(_430, _430);\n    float _460 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _471 = clamp((0.5 * log2(max(max(min(_434, _438), max(_434, _438) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _460);\n    float _474 = floor(_471);\n    weight = _471 - _474;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_474);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_474 + 1.0, _460));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _501 = dx * tap.zw;\n    vec2 _506 = dy * tap.zw;\n    float _514 = max(length(_501), length(_506)) * side;\n    float _518;\n    if (_514 > 4.0)\n    {\n        _518 = 4.0 / _514;\n    }\n    else\n    {\n        _518 = 1.0;\n    }\n    return vec4(_501 * _518, _506 * _518);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _560 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _566 = min(_560, vec2(128.0) - _560);\n    vec3 _581 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _590 = bvec3(min(_566.x, _566.y) < 2.0);\n    return vec4(vec3(_590.x ? vec3(0.0).x : _581.x, _590.y ? vec3(0.0).y : _581.y, _590.z ? vec3(0.0).z : _581.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _647 = fa_linear_to_srgb(param);\n        c = _647;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _655 = fa_srgb_to_linear(param_1);\n            c = _655;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _108;\n    if (i.front_facing)\n    {\n        _108 = i.world_normal;\n    }\n    else\n    {\n        _108 = -i.world_normal;\n    }\n    vec3 _132 = normalize(i.world_tangent.xyz - (_108 * dot(_108, i.world_tangent.xyz)));\n    vec3 _160 = normalize(((_132 * m.x) + ((cross(_108, _132) * i.world_tangent.w) * m.y)) + (_108 * m.z));\n    vec3 _163;\n    if (i.front_facing)\n    {\n        _163 = _160;\n    }\n    else\n    {\n        _163 = -_160;\n    }\n    return _163;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _698 = dFdx(i.uv);\n    vec2 _702 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _698;\n        vec2 param_3 = _702;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _698;\n        vec2 param_9 = _702;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _744 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _698;\n        vec2 param_13 = _702;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _755 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _744.xy, _744.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _755.xy, _755.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _814 = fa_tex_fix(param_21, param_22);\n    vec4 _1921 = base_t;\n    _1921.x = _814.x;\n    _1921.y = _814.y;\n    _1921.z = _814.z;\n    base_t = _1921;\n    vec4 _828 = (_1921 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1853 = i.world_normal;\n    vec2 _1876 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _850 = dFdx(i.uv);\n        vec2 _854 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _850;\n            vec2 param_26 = _854;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _850;\n            vec2 param_32 = _854;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _893 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _850;\n            vec2 param_36 = _854;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _904 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _893.xy, _893.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _904.xy, _904.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _963 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_963 * 2.0) - vec3(1.0);\n        bool _970 = fa_mesh_fs_params[58].w > 0.5;\n        bool _977;\n        if (_970)\n        {\n            _977 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _977 = _970;\n        }\n        if (_977)\n        {\n            _1876 = m.xy;\n        }\n        else\n        {\n            vec3 _986 = m;\n            vec2 _988 = _986.xy * fa_mesh_fs_params[6].x;\n            vec3 _1930 = _986;\n            _1930.x = _988.x;\n            _1930.y = _988.y;\n            m = _1930;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1930;\n            _1853 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _1002 = dFdx(i.uv);\n    vec2 _1006 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _1002;\n        vec2 param_51 = _1006;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _1002;\n        vec2 param_57 = _1006;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1045 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _1002;\n        vec2 param_61 = _1006;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1056 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1045.xy, _1045.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1056.xy, _1056.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1114 = fa_tex_fix(param_69, param_70);\n    vec4 _1934 = mrt;\n    _1934.x = _1114.x;\n    _1934.y = _1114.y;\n    _1934.z = _1114.z;\n    mrt = _1934;\n    vec2 _1140 = dFdx(i.uv);\n    vec2 _1144 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1140;\n        vec2 param_74 = _1144;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1140;\n        vec2 param_80 = _1144;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1183 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1140;\n        vec2 param_84 = _1144;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1194 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1183.xy, _1183.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1194.xy, _1194.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1254 = fa_tex_fix(param_92, param_93);\n    vec2 _1266 = dFdx(i.uv);\n    vec2 _1270 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1266;\n        vec2 param_97 = _1270;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1266;\n        vec2 param_103 = _1270;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1309 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1266;\n        vec2 param_107 = _1270;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1320 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1309.xy, _1309.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1320.xy, _1320.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1390 = fa_tex_fix(param_115, param_116);\n    float _1858 = fa_mesh_fs_params[20].x;\n    float _1859 = fa_mesh_fs_params[20].y;\n    float _1862 = fa_mesh_fs_params[20].z;\n    float _1861 = fa_mesh_fs_params[21].w;\n    float _1864 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1858 *= _1254.y;\n            _1859 *= _1254.z;\n            _1861 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1862 *= mrt.x;\n            _1864 *= mrt.w;\n        }\n    }\n    return Surface(_828.xyz, _828.w, _1853, clamp(fa_mesh_fs_params[5].x * _1114.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1114.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1254.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1390), _1858, _1859, fa_mesh_fs_params[21].xyz, _1861, _1862, fa_mesh_fs_params[20].w, _1864, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1876);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1724 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1724 = -_1724;\n    }\n    vec2 param = fa_uv;\n    vec2 _1558 = fa_retro_uv(param);\n    bool _1566 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1574;\n    if (_1566)\n    {\n        _1574 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1574 = _1566;\n    }\n    vec4 _1575;\n    if (_1574)\n    {\n        _1575 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1575 = fa_mesh_fs_params[0];\n    }\n    vec3 _1588 = normalize(_1575.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1724, fa_world_tangent, _1558, fa_vertex_color, _1588, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1724, fa_world_tangent, _1558, fa_vertex_color, _1588, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1603 = normalize(param_3.normal);\n    vec3 _1618 = normalize(vec3(dot(fa_pre_r0, _1603), dot(fa_pre_r1, _1603), dot(fa_pre_r2, _1603)));\n    float _1630 = _1618.z;\n    vec2 e = _1618.xy / vec2((abs(_1618.x) + abs(_1618.y)) + abs(_1630));\n    if (_1630 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1673 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1680;\n    if (_1673)\n    {\n        _1680 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1680 = _1673;\n    }\n    if (_1680)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_665",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_665",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_665",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_665",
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
