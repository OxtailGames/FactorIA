{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "1ed2972b9098bc2793666fb23bd3f888310f1fddea3e7d367ad8ec2817c16370",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _7058[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 7) in vec3 fa_lm;\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _10743;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _10743 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10743 = uv;\n    }\n    return _10743;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1922 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1929;\n    if (!_1922)\n    {\n        _1929 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1929 = _1922;\n    }\n    bool _1937;\n    if (!_1929)\n    {\n        _1937 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1937 = _1929;\n    }\n    bool _1944;\n    if (!_1937)\n    {\n        _1944 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1944 = _1937;\n    }\n    bool _1951;\n    if (!_1944)\n    {\n        _1951 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1951 = _1944;\n    }\n    if (_1951)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1961 = vec4(world_pos, 1.0);\n    float _1967 = dot(fa_mesh_fs_params[16], _1961);\n    if (!(_1967 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1989 = vec2(dot(fa_mesh_fs_params[14], _1961), dot(fa_mesh_fs_params[15], _1961)) / vec2(_1967);\n    int _1993 = int(fa_mesh_fs_params[18].x);\n    int _1997 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1997) + clamp(int(floor(((_1989.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1997 - 1)) * _1993)) + clamp(int(floor(((_1989.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1993 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2073 = fa_cluster_texel(param);\n    return ivec2(int(_2073.x), int(_2073.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _9040 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _9043 = fwidth(_9040);\n    bool _9046 = fa_mesh_fs_params[25].y > 0.5;\n    bool _9053;\n    if (!_9046)\n    {\n        _9053 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _9053 = _9046;\n    }\n    if (_9053)\n    {\n        fa_rt_slope = min(1.5 * _9043, 0.100000001490116119384765625 * _9040);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _9068 = fa_cluster_lookup(param);\n    fa_cl_slot = _9068.x;\n    fa_cl_local = _9068.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _10313;\n    if (info.x < 0.0)\n    {\n        _10313 = (-1.0) - info.x;\n    }\n    else\n    {\n        _10313 = info.x;\n    }\n    int _10324 = int(_10313);\n    int param = _10324 + (level >> 1);\n    vec4 _10331 = fa_vt_texel(param);\n    vec2 _10336;\n    if ((level & 1) == 0)\n    {\n        _10336 = _10331.xy;\n    }\n    else\n    {\n        _10336 = _10331.zw;\n    }\n    vec2 _10354 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _10357 = fract(uv);\n    vec2 _10371 = min(floor((_10357 * _10354) * vec2(0.0078125)), ceil(_10354 * vec2(0.0078125)) - vec2(1.0));\n    int _10387 = (int(_10336.x) + (int(_10371.y) * int(_10336.y))) + int(_10371.x);\n    int param_1 = (_10324 + 8) + (_10387 >> 2);\n    vec4 _10395 = fa_vt_texel(param_1);\n    int _10398 = _10387 & 3;\n    float _10402;\n    if (_10398 == 0)\n    {\n        _10402 = _10395.x;\n    }\n    else\n    {\n        float _10410;\n        if (_10398 == 1)\n        {\n            _10410 = _10395.y;\n        }\n        else\n        {\n            float _10418;\n            if (_10398 == 2)\n            {\n                _10418 = _10395.z;\n            }\n            else\n            {\n                _10418 = _10395.w;\n            }\n            _10410 = _10418;\n        }\n        _10402 = _10410;\n    }\n    float _10432 = max(_10402 - 1.0, 0.0);\n    float _10437 = floor(_10432 * 0.000244140625);\n    float _10442 = _10432 - (_10437 * 4096.0);\n    float _10446 = floor(_10442 * 0.015625);\n    vec2 _10462 = max(floor(info.yz * exp2(-_10437)), vec2(1.0));\n    return vec4((((vec2(_10442 - (_10446 * 64.0), _10446) * 136.0) + vec2(4.0)) + clamp((_10357 * _10462) - (min(floor(_10371 * exp2(float(level) - _10437)), ceil(_10462 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _10462 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _10515 = dx * info.yz;\n    vec2 _10520 = dy * info.yz;\n    float _10524 = dot(_10515, _10515);\n    float _10528 = dot(_10520, _10520);\n    float _10549 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10558 = clamp((0.5 * log2(max(max(min(_10524, _10528), max(_10524, _10528) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _10549);\n    float _10561 = floor(_10558);\n    weight = _10558 - _10561;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_10561);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_10561 + 1.0, _10549));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _10588 = dx * tap.zw;\n    vec2 _10593 = dy * tap.zw;\n    float _10601 = max(length(_10588), length(_10593)) * side;\n    float _10605;\n    if (_10601 > 4.0)\n    {\n        _10605 = 4.0 / _10601;\n    }\n    else\n    {\n        _10605 = 1.0;\n    }\n    return vec4(_10588 * _10605, _10593 * _10605);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _10647 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _10653 = min(_10647, vec2(128.0) - _10647);\n    vec3 _10666 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _10674 = bvec3(min(_10653.x, _10653.y) < 2.0);\n    return vec4(vec3(_10674.x ? vec3(0.0).x : _10666.x, _10674.y ? vec3(0.0).y : _10666.y, _10674.z ? vec3(0.0).z : _10666.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _10727 = fa_linear_to_srgb(param);\n        c = _10727;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _10735 = fa_srgb_to_linear(param_1);\n            c = _10735;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _771;\n    if (i.front_facing)\n    {\n        _771 = i.world_normal;\n    }\n    else\n    {\n        _771 = -i.world_normal;\n    }\n    vec3 _795 = normalize(i.world_tangent.xyz - (_771 * dot(_771, i.world_tangent.xyz)));\n    vec3 _822 = normalize(((_795 * m.x) + ((cross(_771, _795) * i.world_tangent.w) * m.y)) + (_771 * m.z));\n    vec3 _825;\n    if (i.front_facing)\n    {\n        _825 = _822;\n    }\n    else\n    {\n        _825 = -_822;\n    }\n    return _825;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _10872 = dFdx(i.uv);\n    vec2 _10876 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _10872;\n        vec2 param_3 = _10876;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _10872;\n        vec2 param_9 = _10876;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _10916 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _10872;\n        vec2 param_13 = _10876;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _10927 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _10916.xy, _10916.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _10927.xy, _10927.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _10986 = fa_tex_fix(param_21, param_22);\n    vec4 _16276 = base_t;\n    _16276.x = _10986.x;\n    _16276.y = _10986.y;\n    _16276.z = _10986.z;\n    base_t = _16276;\n    vec4 _11000 = (_16276 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _15925 = i.world_normal;\n    vec2 _15948 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _11020 = dFdx(i.uv);\n        vec2 _11024 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _11020;\n            vec2 param_26 = _11024;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _11020;\n            vec2 param_32 = _11024;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _11063 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _11020;\n            vec2 param_36 = _11024;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _11074 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _11063.xy, _11063.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _11074.xy, _11074.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _11133 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_11133 * 2.0) - vec3(1.0);\n        bool _11140 = fa_mesh_fs_params[58].w > 0.5;\n        bool _11147;\n        if (_11140)\n        {\n            _11147 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _11147 = _11140;\n        }\n        if (_11147)\n        {\n            _15948 = m.xy;\n        }\n        else\n        {\n            vec3 _11156 = m;\n            vec2 _11158 = _11156.xy * fa_mesh_fs_params[6].x;\n            vec3 _16285 = _11156;\n            _16285.x = _11158.x;\n            _16285.y = _11158.y;\n            m = _16285;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _16285;\n            _15925 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _11172 = dFdx(i.uv);\n    vec2 _11176 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _11172;\n        vec2 param_51 = _11176;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _11172;\n        vec2 param_57 = _11176;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _11215 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _11172;\n        vec2 param_61 = _11176;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _11226 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _11215.xy, _11215.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _11226.xy, _11226.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _11284 = fa_tex_fix(param_69, param_70);\n    vec4 _16289 = mrt;\n    _16289.x = _11284.x;\n    _16289.y = _11284.y;\n    _16289.z = _11284.z;\n    mrt = _16289;\n    vec2 _11308 = dFdx(i.uv);\n    vec2 _11312 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _11308;\n        vec2 param_74 = _11312;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _11308;\n        vec2 param_80 = _11312;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _11351 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _11308;\n        vec2 param_84 = _11312;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _11362 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _11351.xy, _11351.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _11362.xy, _11362.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _11421 = fa_tex_fix(param_92, param_93);\n    vec2 _11433 = dFdx(i.uv);\n    vec2 _11437 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _11433;\n        vec2 param_97 = _11437;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _11433;\n        vec2 param_103 = _11437;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _11476 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _11433;\n        vec2 param_107 = _11437;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _11487 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _11476.xy, _11476.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _11487.xy, _11487.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _11551 = fa_tex_fix(param_115, param_116);\n    float _15930 = fa_mesh_fs_params[20].x;\n    float _15931 = fa_mesh_fs_params[20].y;\n    float _15934 = fa_mesh_fs_params[20].z;\n    float _15933 = fa_mesh_fs_params[21].w;\n    float _15936 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _15930 *= _11421.y;\n            _15931 *= _11421.z;\n            _15933 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _15934 *= mrt.x;\n            _15936 *= mrt.w;\n        }\n    }\n    return Surface(_11000.xyz, _11000.w, _15925, clamp(fa_mesh_fs_params[5].x * _11284.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _11284.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_11421.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _11551), _15930, _15931, fa_mesh_fs_params[21].xyz, _15933, _15934, fa_mesh_fs_params[20].w, _15936, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _15948);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2153 = rect.zw - rect.xy;\n    vec2 _2157 = _2153 * atlas;\n    vec2 _2161 = ddx * _2157;\n    vec2 _2165 = ddy * _2157;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2153), clamp(0.5 * log2(max(max(dot(_2161, _2161), dot(_2165, _2165)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2198 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2205;\n    if (!_2198)\n    {\n        _2205 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2205 = _2198;\n    }\n    if (_2205)\n    {\n        return;\n    }\n    vec3 _2211 = dFdx(world_pos);\n    vec3 _2214 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2218 = fa_cluster_texel(param);\n    int _2222 = int(_2218.w);\n    if (_2222 < 1)\n    {\n        return;\n    }\n    int _2232 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2232;\n    vec4 _2236 = fa_light_texel(param_1);\n    vec2 _2239 = _2236.yz;\n    int _2243 = int(_2236.w);\n    int param_2 = _2232 + 1;\n    vec4 _2248 = fa_light_texel(param_2);\n    float _2249 = _2248.x;\n    int _2255 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2259 = int(_2218.z);\n    vec3 _2524;\n    for (int k = 0; k < _2222; k++)\n    {\n        int _2272 = _2259 + k;\n        int param_3 = _2243 + (_2272 >> 2);\n        int _2289 = (_2232 + 2) + (int(fa_light_texel(param_3)[_2272 & 3]) * 7);\n        int param_4 = _2289 + 6;\n        vec4 _2294 = fa_light_texel(param_4);\n        if (((int(_2294.w + 0.5) >> _2255) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2289;\n        vec4 _2309 = fa_light_texel(param_5);\n        int param_6 = _2289 + 1;\n        vec4 _2314 = fa_light_texel(param_6);\n        int param_7 = _2289 + 2;\n        vec4 _2319 = fa_light_texel(param_7);\n        vec3 _2322 = _2309.xyz;\n        float _2327 = dot(_2322, world_pos) + _2309.w;\n        vec3 _2329 = _2314.xyz;\n        float _2334 = dot(_2329, world_pos) + _2314.w;\n        vec3 _2336 = _2319.xyz;\n        float _2341 = dot(_2336, world_pos) + _2319.w;\n        bool _2346 = abs(_2327) > 0.5;\n        bool _2354;\n        if (!_2346)\n        {\n            _2354 = abs(_2334) > 0.5;\n        }\n        else\n        {\n            _2354 = _2346;\n        }\n        bool _2362;\n        if (!_2354)\n        {\n            _2362 = abs(_2341) > 0.5;\n        }\n        else\n        {\n            _2362 = _2354;\n        }\n        if (_2362)\n        {\n            continue;\n        }\n        float _2377 = clamp(dot(geo_normal, normalize(_2336)) * _2294.z, 0.0, 1.0);\n        if (_2377 <= 0.0)\n        {\n            continue;\n        }\n        float _2397 = (clamp((0.5 - abs(_2341)) * 10.0, 0.0, 1.0) * _2377) * _2294.x;\n        vec2 _2405 = vec2(_2327 + 0.5, 0.5 - _2334);\n        vec2 _2415 = vec2(dot(_2322, _2211), dot(_2329, _2211));\n        vec2 _2425 = vec2(dot(_2322, _2214), dot(_2329, _2214));\n        int param_8 = _2289 + 5;\n        vec4 _2430 = fa_light_texel(param_8);\n        int param_9 = _2289 + 3;\n        vec4 _2435 = fa_light_texel(param_9);\n        int param_10 = _2289 + 4;\n        vec4 _2440 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2430.xyz;\n        bool _2450 = _2435.z > _2435.x;\n        if (_2450)\n        {\n            vec4 param_11 = _2435;\n            vec2 param_12 = _2405;\n            vec2 param_13 = _2239;\n            vec2 param_14 = _2415;\n            vec2 param_15 = _2425;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2249 > 0.5) && (_2249 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2476 = fa_dc_to_linear(param_16);\n                vec4 _16026 = tx;\n                _16026.x = _2476.x;\n                _16026.y = _2476.y;\n                _16026.z = _2476.z;\n                tx = _16026;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2397 * tex_a) * _2430.w, 0.0, 1.0)));\n        if (_2440.z > _2440.x)\n        {\n            vec4 param_17 = _2440;\n            vec2 param_18 = _2405;\n            vec2 param_19 = _2239;\n            vec2 param_20 = _2415;\n            vec2 param_21 = _2425;\n            vec4 _2520 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2249 > 1.5)\n            {\n                vec3 param_22 = _2520.xyz;\n                vec3 _2530 = fa_dc_to_srgb(param_22);\n                _2524 = _2530;\n            }\n            else\n            {\n                _2524 = _2520.xyz;\n            }\n            vec3 _2539 = (_2524 * 2.0) - vec3(1.0);\n            vec2 _2544 = _2539.xy * _2294.y;\n            vec3 _2566 = (normalize(_2322) * _2544.x) + (normalize(_2329) * _2544.y);\n            vec3 _2569 = normalize(normal);\n            normal = normalize(mix(_2569, normalize((_2569 * max(_2539.z, 0.0500000007450580596923828125)) + (_2566 - (_2569 * dot(_2569, _2566)))), vec3(clamp(_2397 * (_2450 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _11880 = ix < org.x;\n    bool _11889;\n    if (!_11880)\n    {\n        _11889 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11889 = _11880;\n    }\n    bool _11897;\n    if (!_11889)\n    {\n        _11897 = iz < org.y;\n    }\n    else\n    {\n        _11897 = _11889;\n    }\n    bool _11906;\n    if (!_11897)\n    {\n        _11906 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11906 = _11897;\n    }\n    if (_11906)\n    {\n        return 0.0;\n    }\n    int _11916 = ((ix & 31) * 32) + (iz & 31);\n    int _11921 = base + (_11916 >> 2);\n    vec4 _11932 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_11921 & 1023, _11921 >> 10), 0);\n    int _11935 = _11916 & 3;\n    float _11939;\n    if (_11935 == 0)\n    {\n        _11939 = _11932.x;\n    }\n    else\n    {\n        float _11947;\n        if (_11935 == 1)\n        {\n            _11947 = _11932.y;\n        }\n        else\n        {\n            float _11955;\n            if (_11935 == 2)\n            {\n                _11955 = _11932.z;\n            }\n            else\n            {\n                _11955 = _11932.w;\n            }\n            _11947 = _11955;\n        }\n        _11939 = _11947;\n    }\n    return float(y < (_11939 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _11985 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _11990 = _11985.xz - vec2(0.5);\n    vec2 _11993 = floor(_11990);\n    vec2 _11997 = _11990 - _11993;\n    int _12001 = int(_11993.x);\n    int _12005 = int(_11993.y);\n    int _12009 = int(fa_mesh_fs_params[68].x);\n    ivec2 _12017 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _12001;\n    int param_1 = _12005;\n    float _12025 = _11985.y;\n    float param_2 = _12025;\n    int param_3 = _12009;\n    ivec2 param_4 = _12017;\n    int _12033 = _12001 + 1;\n    int param_5 = _12033;\n    int param_6 = _12005;\n    float param_7 = _12025;\n    int param_8 = _12009;\n    ivec2 param_9 = _12017;\n    int _12047 = _12005 + 1;\n    int param_10 = _12001;\n    int param_11 = _12047;\n    float param_12 = _12025;\n    int param_13 = _12009;\n    ivec2 param_14 = _12017;\n    int param_15 = _12033;\n    int param_16 = _12047;\n    float param_17 = _12025;\n    int param_18 = _12009;\n    ivec2 param_19 = _12017;\n    float _12077 = _11997.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _12077), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _12077), _11997.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _11667 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _11677 = _11667 + vec3(dot(_11667, _11667.yzx + vec3(33.3300018310546875)));\n    return fract((_11677.x + _11677.y) * _11677.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _11691 = floor(p);\n    vec2 _11694 = fract(p);\n    vec2 _11702 = (_11694 * _11694) * (vec2(3.0) - (_11694 * 2.0));\n    vec2 _11707 = mod(_11691, vec2(period));\n    vec2 _11714 = mod(_11691 + vec2(1.0), vec2(period));\n    vec2 param = _11707;\n    vec2 param_1 = vec2(_11714.x, _11707.y);\n    float _11726 = _11702.x;\n    vec2 param_2 = vec2(_11707.x, _11714.y);\n    vec2 param_3 = _11714;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _11726), mix(fa_hash21(param_2), fa_hash21(param_3), _11726), _11702.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _11769 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_11769 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _11777 = xz * 3.0;\n    vec2 _11783 = mod(floor(_11777), vec2(3840.0));\n    vec2 param = _11783 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _11801 = fract(_11777) - vec2(0.5);\n    vec2 param_1 = _11783 + vec2(3.0);\n    vec2 param_2 = _11783 + vec2(29.0);\n    vec2 _11819 = _11801 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _11783 + vec2(17.0);\n    float _11831 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _11834 = length(_11819);\n    float _11839 = _11834 - (_11831 * 0.3499999940395355224609375);\n    return (_11819 / vec2(max(_11834, 9.9999997473787516355514526367188e-05))) * ((sin(_11839 * 70.0) * (((1.0 - _11831) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_11839)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_11801.x), abs(_11801.y))))) * _11769);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _12093 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _12093;\n    float _12097 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _12097;\n    float _12101 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _12101;\n    if (((_12093 <= 0.0) && (_12097 <= 0.0)) && (_12101 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _12119 = 1.0 - fa_shelter(param);\n    float _12121 = wet;\n    float _12122 = _12121 * _12119;\n    wet = _12122;\n    float _12124 = snow;\n    float _12125 = _12124 * _12119;\n    snow = _12125;\n    float _12127 = pud;\n    float _12128 = _12127 * _12119;\n    pud = _12128;\n    if (((_12122 <= 0.0) && (_12125 <= 0.0)) && (_12128 <= 0.0))\n    {\n        return;\n    }\n    vec3 _12143 = s.normal;\n    float _12147 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_12143).y);\n    float _12150 = s.metallic;\n    float _12152 = 1.0 - clamp(_12150, 0.0, 1.0);\n    float _12156 = 1.0 - _12147;\n    float _12157 = wet * _12156;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _12157) * _12152));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _12157);\n    float _12180 = (0.300000011920928955078125 * _12157) * _12152;\n    if (_12180 > s.clearcoat)\n    {\n        s.clearcoat = _12180;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _12193;\n    if (pud > 0.0)\n    {\n        _12193 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _12193 = 0.0;\n    }\n    if (_12193 > 0.0)\n    {\n        vec2 _12211 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _12211 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_12211 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _12244 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _12193) * _12156;\n        if (_12244 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_12244));\n            float _12259 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_12259 > 0.0)\n            {\n                vec2 param_5 = _12211;\n                float param_6 = _12259;\n                float param_7 = fa_footprint;\n                vec2 _12271 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_12271.x, 0.0, _12271.y) * _12244);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _12244));\n            s.metallic *= (1.0 - _12244);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _12244);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _12244);\n            s.clearcoat = max(s.clearcoat, _12244);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_12147 * 0.949999988079071044921875));\n    s.metallic *= _12156;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _12147);\n    s.clearcoat *= _12156;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _12973 = float(3 << rootLevel);\n    float span = _12973;\n    vec3 _12979 = floor(rel / vec3(_12973));\n    bool _12982 = any(lessThan(_12979, vec3(0.0)));\n    bool _12990;\n    if (!_12982)\n    {\n        _12990 = any(greaterThanEqual(_12979, dims));\n    }\n    else\n    {\n        _12990 = _12982;\n    }\n    if (_12990)\n    {\n        return 0;\n    }\n    int _13010 = int((_12979.x + (dims.x * (_12979.y + (dims.y * _12979.z)))) + 0.5);\n    int param = base + (_13010 / 4);\n    int code = int(fa_light_texel(param)[_13010 & 3]);\n    vec3 org = _12979 * span;\n    int _13028 = rootLevel + 2;\n    for (int k = 0; (k < _13028) && (code > 0); k++)\n    {\n        float _13041 = span;\n        float _13042 = _13041 * 0.5;\n        span = _13042;\n        vec3 _13044 = org;\n        vec3 _13049 = step(_13044 + vec3(_13042), rel);\n        org = _13044 + (_13049 * _13042);\n        int _13067 = int(((_13049.x + (2.0 * _13049.y)) + (4.0 * _13049.z)) + 0.5);\n        int param_1 = (base + code) + (_13067 / 4);\n        code = int(fa_light_texel(param_1)[_13067 & 3]);\n    }\n    int _13084;\n    if (code < 0)\n    {\n        _13084 = -code;\n    }\n    else\n    {\n        _13084 = 0;\n    }\n    return _13084;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _6164 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6167 = _6164.x;\n    float _6169 = _6164.z;\n    vec2 e = vec2(_6167, _6169);\n    if (_6164.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_6169)) * ((_6167 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6167)) * ((_6169 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _13099 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _13107 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _13115 = fa_light_texel(param_2);\n    float _13119 = max(_13099.w, 9.9999997473787516355514526367188e-05);\n    vec3 _13127 = (fa_world_pos - _13099.xyz) / vec3(_13119);\n    int _13134 = region + int(_13115.x + 0.5);\n    int param_3 = _13134;\n    vec3 param_4 = _13127;\n    vec3 param_5 = _13107.xyz;\n    int param_6 = int(_13107.w + 0.5);\n    int _13148 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_13148 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _13162 = _13127 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _13166 = _13134 + _13148;\n    int param_7 = _13166;\n    vec4 _13168 = fa_light_texel(param_7);\n    bool _13172 = _13168.x < 0.0;\n    int _13175;\n    if (_13172)\n    {\n        _13175 = min(int(_13168.y + 0.5), 8);\n    }\n    else\n    {\n        _13175 = 1;\n    }\n    float _13189 = 0.3257350027561187744140625 * n.y;\n    float _13193 = 0.3257350027561187744140625 * n.z;\n    float _13197 = 0.3257350027561187744140625 * n.x;\n    float _13204 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _13211 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _13220 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _13227 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _13240 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _13250 = 8 + int(_13115.w);\n    int _13262;\n    float _13418;\n    float _13431;\n    float _13445;\n    for (int i = 0; i < _13175; i++)\n    {\n        if (_13172)\n        {\n            int param_8 = (_13166 + 1) + (i / 4);\n            _13262 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _13262 = _13148;\n        }\n        vec4 brick = _13168;\n        if (_13172)\n        {\n            int param_9 = _13134 + _13262;\n            brick = fa_light_texel(param_9);\n        }\n        int _13295 = int(brick.x + 0.5);\n        int _13298 = _13295 & 15;\n        float _13302 = float(1 << _13298);\n        bool _13305 = !_13172;\n        bool _13311;\n        if (_13305)\n        {\n            _13311 = (_13295 & 16) != 0;\n        }\n        else\n        {\n            _13311 = _13305;\n        }\n        bool _13315 = (_13295 & 32) != 0;\n        vec3 spot = _13127;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_13172)\n        {\n            vec3 _13324 = spot;\n            vec3 _13333 = clamp(_13324, brick.yzw, brick.yzw + vec3(3.0 * _13302));\n            float _13340 = 1.0 - (length(_13324 - _13333) / _13302);\n            within = _13340;\n            spot = _13333;\n            if (!(_13340 > 0.0))\n            {\n                continue;\n            }\n            float _13350 = 1.0 - within;\n            pull = within / max(_13350 * _13350, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _13119 * _13302;\n            info.x = float(_13298);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _13377 = (spot - brick.yzw) / vec3(_13302);\n        vec3 _13380 = floor(_13377);\n        vec3 _13381 = clamp(_13380, vec3(0.0), vec3(2.0));\n        vec3 _13386 = clamp(_13377 - _13381, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _13250; k++)\n        {\n            float _13404 = float(k & 1);\n            float _13408 = float((k >> 1) & 1);\n            float _13412 = float((k >> 2) & 1);\n            if (_13404 > 0.5)\n            {\n                _13418 = _13386.x;\n            }\n            else\n            {\n                _13418 = 1.0 - _13386.x;\n            }\n            if (_13408 > 0.5)\n            {\n                _13431 = _13386.y;\n            }\n            else\n            {\n                _13431 = 1.0 - _13386.y;\n            }\n            if (_13412 > 0.5)\n            {\n                _13445 = _13386.z;\n            }\n            else\n            {\n                _13445 = 1.0 - _13386.z;\n            }\n            float w = (_13418 * _13431) * _13445;\n            vec3 _13459 = _13381 + vec3(_13404, _13408, _13412);\n            int _13472 = int(((_13459.x + (4.0 * _13459.y)) + (16.0 * _13459.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13134 + _13262) + 1) + (_13472 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _13492 = int(blocks[_13472 & 3]);\n            if (_13492 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_13492 < 0))\n            {\n                continue;\n            }\n            vec2 _13519 = vec2(float(_13492 % 102) * 10.0, 1024.0 + (float(_13492 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_13315)\n            {\n                vec2 param_11 = _13519 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _13542 = ((_13162 - (brick.yzw + (_13459 * _13302))) * _13119) - moved;\n            float _13545 = length(_13542);\n            if (_13545 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _13554 = _13542 / vec3(_13545);\n                float _13561 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_13554, n)) * 0.5);\n                w *= (_13561 * _13561);\n                if (!_13311)\n                {\n                    vec3 param_12 = _13554;\n                    vec2 param_13 = (_13519 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _13582 = fa_gi_fetch(param_13);\n                    float _13589 = min(_13545 / _13115.y, 1.0);\n                    float _13592 = _13582.x;\n                    if (_13589 > _13592)\n                    {\n                        float _13605 = max(_13582.y - (_13592 * _13592), 0.0);\n                        float _13610 = _13589 - _13592;\n                        float _13619 = _13605 / max(_13605 + (_13610 * _13610), 9.9999999600419720025001879548654e-13);\n                        w *= ((_13619 * _13619) * _13619);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _13519 + vec2(0.5, 10.5);\n            vec4 _13639 = fa_gi_fetch(param_14);\n            vec2 param_15 = _13519 + vec2(1.5, 10.5);\n            vec4 _13644 = fa_gi_fetch(param_15);\n            vec2 param_16 = _13519 + vec2(2.5, 10.5);\n            vec4 _13649 = fa_gi_fetch(param_16);\n            vec2 param_17 = _13519 + vec2(3.5, 10.5);\n            vec4 _13654 = fa_gi_fetch(param_17);\n            vec2 param_18 = _13519 + vec2(4.5, 10.5);\n            vec4 _13659 = fa_gi_fetch(param_18);\n            vec2 param_19 = _13519 + vec2(5.5, 10.5);\n            vec4 _13664 = fa_gi_fetch(param_19);\n            vec2 param_20 = _13519 + vec2(6.5, 10.5);\n            here += ((((((((((_13639.xyz * 0.2820948064327239990234375) + (vec3(_13639.w, _13644.xy) * _13189)) + (vec3(_13644.zw, _13649.x) * _13193)) + (_13649.yzw * _13197)) + (_13654.xyz * _13204)) + (vec3(_13654.w, _13659.xy) * _13211)) + (vec3(_13659.zw, _13664.x) * _13220)) + (_13664.yzw * _13227)) + (fa_gi_fetch(param_20).xyz * _13240)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _13755 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_13755 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_13755 / total));\n        weights += _13755;\n        if (_13305 || (_13755 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13380, vec3(1.0)), 2.0);\n        }\n        if (_13172 && (_13755 > strongest))\n        {\n            strongest = _13755;\n            spacing = _13119 * _13302;\n            info.x = float(_13298);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _13115.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _13829 = !moving;\n    bool _13836;\n    if (_13829)\n    {\n        _13836 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _13836 = _13829;\n    }\n    if (_13836)\n    {\n        return;\n    }\n    vec4 _13841 = slot;\n    float _13843 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _13841;\n    spacing = _13843;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _13852 = left * layer.w;\n    bool _13855 = !(left > 0.001000000047497451305389404296875);\n    bool _13862;\n    if (!_13855)\n    {\n        _13862 = !(_13852 > 0.0);\n    }\n    else\n    {\n        _13862 = _13855;\n    }\n    if (_13862)\n    {\n        return;\n    }\n    acc += (layer.xyz * _13852);\n    left -= _13852;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _13880 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _13885 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _13885) && (i < 8); i++)\n    {\n        int param = _13880;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _13927 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _13927;\n        if (!(_13927.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_13885 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6984 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6992 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6995 = int(_6984);\n    int _6998 = int(_6992);\n    float _7008 = _6992 - float(_6998);\n    int _7062 = (_6995 * 9) + _6998;\n    int _7082 = ((_6995 + 1) * 9) + _6998;\n    return mix(mix(_7058[_7062], _7058[_7062 + 1], _7008), mix(_7058[_7082], _7058[_7082 + 1], _7008), _6984 - float(_6995));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _15834 = false;\n    float _15835 = 1.0;\n    float _15836 = 1.0;\n    float _15837 = 1.0;\n    float _15838 = 0.0;\n    float _15839 = 0.0;\n    float _15840 = 0.0;\n    float _15841 = 0.0;\n    float _15843 = 1.0;\n    bool _15844 = false;\n    vec3 _15845 = vec3(0.0);\n    float _15846 = 1.0;\n    float _15847 = 1.0;\n    float _15848 = 1.0;\n    float _15849 = 0.0;\n    float _15850 = 0.0;\n    vec3 _15851 = vec3(1.0, 0.0, 0.0);\n    vec3 _15852 = vec3(0.0, 0.0, 1.0);\n    float _15853 = 1.0;\n    float _15854 = 1.0;\n    bool _15855 = false;\n    float _15856 = 0.0;\n    vec3 _15857 = vec3(1.0, 0.0, 0.0);\n    float _15858 = 0.0;\n    float _15859 = 0.0;\n    vec3 _15860 = vec3(1.0);\n    float _15861 = 0.0;\n    float _7141 = clamp(s.specular, 0.0, 1.0);\n    float _7145 = clamp(s.ior, 1.0, 3.0);\n    bool _7150 = (_7141 != 1.0) || (_7145 != 1.5);\n    bool _7158;\n    if (!_7150)\n    {\n        _7158 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _7158 = _7150;\n    }\n    if (_7158)\n    {\n        float _7166 = (_7145 - 1.0) / (_7145 + 1.0);\n        f0 = mix(min(vec3(_7166 * _7166) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _7141, s.albedo, vec3(metallic));\n        _15835 = mix(_7141, 1.0, metallic);\n        _15834 = true;\n    }\n    float _7193 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_7193 > 0.0)\n    {\n        float _7201 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _15838 = _7193;\n        _15839 = _7201;\n        float _7208 = _7201 * _7201;\n        _15840 = _7208;\n        _15841 = _7208 * _7208;\n        float _7220 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _15843 = _7220;\n        _15836 = 1.0 - (_7193 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _7220, 0.0, 1.0), 5.0))));\n        _15834 = true;\n    }\n    vec3 _7239 = max(s.sheen_color, vec3(0.0));\n    float _7248 = max(_7239.x, max(_7239.y, _7239.z));\n    if (_7248 > 0.0)\n    {\n        float _7256 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _15844 = true;\n        _15845 = _7239;\n        _15846 = _7256;\n        _15847 = _7256 * _7256;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7256;\n        float _7273 = fa_sheen_albedo(param, param_1);\n        _15849 = _7273;\n        _15848 = 1.0 - min(_7248 * _7273, 1.0);\n        _15834 = true;\n    }\n    _15837 = _15836 * _15848;\n    float _7292 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_7292 != 0.0)\n    {\n        vec3 _7307 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _7307;\n        if (dot(_7307, _7307) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7319 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_7319.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7319.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7319.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7323 = t;\n        vec3 _7324 = normalize(_7323);\n        t = _7324;\n        vec3 _7349 = normalize((_7324 * cos(s.anisotropy_rotation)) + ((cross(n, _7324) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _15851 = _7349;\n        _15852 = cross(n, _7349);\n        float _7359 = roughness * roughness;\n        float _7365 = mix(_7359, 1.0, _7292 * _7292);\n        bool _7367 = _7292 > 0.0;\n        _15853 = _7367 ? _7365 : _7359;\n        _15854 = _7367 ? _7359 : _7365;\n        _15850 = _7292;\n        _15834 = true;\n    }\n    float _7384 = clamp(s.hair, 0.0, 1.0);\n    if (_7384 > 0.0)\n    {\n        vec3 _7399 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _7399;\n        if (dot(_7399, _7399) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7410 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_7410.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7410.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7410.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7414 = t_1;\n        vec3 _7415 = normalize(_7414);\n        t_1 = _7415;\n        vec3 _7424 = cross(n, _7415) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _15857 = normalize((t_1 * s.hair_flow.x) + (_7424 * s.hair_flow.y));\n        }\n        else\n        {\n            _15857 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7424 * sin(s.anisotropy_rotation)));\n        }\n        _15855 = true;\n        _15856 = _7384;\n        _15858 = clamp(s.hair_shift, -1.0, 1.0);\n        _15859 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _15860 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _15861 = clamp(s.hair_wrap, 0.0, 1.0) * _7384;\n        _15834 = true;\n    }\n    return FaLayers(_15834, _15835, _15836, _15837, _15838, _15839, _15840, _15841, i.world_normal, _15843, _15844, _15845, _15846, _15847, _15848, _15849, _15850, _15851, _15852, _15853, _15854, _15855, _15856, _15857, _15858, _15859, _15860, _15861);\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _6144 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _6144;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6796 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6801 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6796 > 0.0005000000237487256526947021484375)\n    {\n        if (_6801)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6796;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6796;\n        }\n    }\n    bool _6851 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6851)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6882 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6882)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6801 || _6851) || _6882)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _12359 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _12364 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _12369 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _12374 = fa_light_texel(param_3);\n    bool _12377 = _12374.z < 0.5;\n    bool _12385;\n    if (!_12377)\n    {\n        _12385 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _12385 = _12377;\n    }\n    if (_12385)\n    {\n        return vec3(0.0);\n    }\n    float _12392 = max(_12359.w, 9.9999997473787516355514526367188e-05);\n    vec3 _12395 = _12364.xyz;\n    vec3 _12399 = _12359.xyz;\n    vec3 _12403 = (fa_world_pos - _12399) / vec3(_12392);\n    vec3 _12412 = min(_12403 + vec3(0.5), (_12395 - vec3(0.5)) - _12403);\n    float _12421 = min(_12412.x, min(_12412.y, _12412.z));\n    if (!(_12421 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _12436 = _12395 - vec3(1.0);\n    vec3 _12437 = clamp(_12403, vec3(0.0), _12436);\n    vec3 _12445 = min(floor(_12437), max(_12395 - vec3(2.0), vec3(0.0)));\n    vec3 _12449 = _12437 - _12445;\n    vec3 _12460 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _12392));\n    int _12465 = int(_12369.y + 0.5);\n    float _12470 = 0.3257350027561187744140625 * n.y;\n    float _12474 = 0.3257350027561187744140625 * n.z;\n    float _12478 = 0.3257350027561187744140625 * n.x;\n    float _12485 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12492 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12501 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12508 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12521 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _12528 = 8 + int(_12374.w);\n    float _12555;\n    float _12568;\n    float _12582;\n    for (int k = 0; k < _12528; k++)\n    {\n        float _12541 = float(k & 1);\n        float _12545 = float((k >> 1) & 1);\n        float _12549 = float((k >> 2) & 1);\n        if (_12541 > 0.5)\n        {\n            _12555 = _12449.x;\n        }\n        else\n        {\n            _12555 = 1.0 - _12449.x;\n        }\n        if (_12545 > 0.5)\n        {\n            _12568 = _12449.y;\n        }\n        else\n        {\n            _12568 = 1.0 - _12449.y;\n        }\n        if (_12549 > 0.5)\n        {\n            _12582 = _12449.z;\n        }\n        else\n        {\n            _12582 = 1.0 - _12449.z;\n        }\n        float _12592 = (_12555 * _12568) * _12582;\n        if (!(_12592 > 0.0))\n        {\n            continue;\n        }\n        vec3 _12605 = min(_12445 + vec3(_12541, _12545, _12549), _12436);\n        int _12625 = int(((_12369.x + _12605.x) + (_12364.x * (_12605.y + (_12364.y * _12605.z)))) + 0.5);\n        vec2 _12639 = vec2(float(_12625 % _12465) * 10.0, 1024.0 + (float(_12625 / _12465) * 11.0));\n        vec2 param_4 = _12639 + vec2(9.5, 10.5);\n        vec4 _12647 = fa_gi_fetch(param_4);\n        bool _12650 = _12647.y < 0.5;\n        bool _12659;\n        if (!_12650)\n        {\n            _12659 = _12647.x > _12374.y;\n        }\n        else\n        {\n            _12659 = _12650;\n        }\n        if (_12659)\n        {\n            continue;\n        }\n        vec3 _12671 = _12460 - (_12399 + (_12605 * _12392));\n        float _12674 = length(_12671);\n        vec3 _12680 = _12671 / vec3(max(_12674, 9.9999997473787516355514526367188e-05));\n        float _12690 = max(9.9999997473787516355514526367188e-05, (dot(-_12680, n) + 1.0) * 0.5);\n        float w = _12592 * (_12690 * _12690);\n        vec3 param_5 = _12680;\n        vec2 param_6 = (_12639 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _12709 = fa_gi_fetch(param_6);\n        float _12716 = _12674 / max(_12369.z, 9.9999997473787516355514526367188e-05);\n        float _12719 = _12709.x;\n        if (_12716 > _12719)\n        {\n            float _12732 = max(_12709.y - (_12719 * _12719), 0.0);\n            float _12737 = _12716 - _12719;\n            float _12746 = _12732 / max(_12732 + (_12737 * _12737), 9.9999999600419720025001879548654e-13);\n            w *= ((_12746 * _12746) * _12746);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _12639 + vec2(0.5, 10.5);\n        vec2 param_8 = _12639 + vec2(1.5, 10.5);\n        vec2 param_9 = _12639 + vec2(2.5, 10.5);\n        vec2 param_10 = _12639 + vec2(3.5, 10.5);\n        vec2 param_11 = _12639 + vec2(4.5, 10.5);\n        vec2 param_12 = _12639 + vec2(5.5, 10.5);\n        vec2 param_13 = _12639 + vec2(6.5, 10.5);\n        vec2 param_14 = _12639 + vec2(7.5, 10.5);\n        vec2 param_15 = _12639 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _12470)) + (fa_gi_fetch(param_9).xyz * _12474)) + (fa_gi_fetch(param_10).xyz * _12478)) + (fa_gi_fetch(param_11).xyz * _12485)) + (fa_gi_fetch(param_12).xyz * _12492)) + (fa_gi_fetch(param_13).xyz * _12501)) + (fa_gi_fetch(param_14).xyz * _12508)) + (fa_gi_fetch(param_15).xyz * _12521)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_12421 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _12870;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _12870 = _12374.x;\n    }\n    else\n    {\n        _12870 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_12369.w * _12870);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _12890 = fa_mesh_fs_params[71].x > 0.0;\n    bool _12898;\n    if (_12890)\n    {\n        _12898 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _12898 = _12890;\n    }\n    vec4 _12899;\n    if (_12898)\n    {\n        _12899 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _12899 = fa_mesh_fs_params[0];\n    }\n    vec3 _12911 = normalize(_12899.xyz - fa_world_pos);\n    int _12916 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _12921 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _12921) && (k < 8); k++)\n    {\n        int param = _12916 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _12911;\n        vec3 _12946 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12951 = param_3 * left;\n        acc += (_12946 * _12951);\n        left -= _12951;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _14264 = 1.0 - fa_pv_cover;\n    float left = _14264;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_14264 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _14279 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _14279;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _14320 = vec4(fa_world_pos, 1.0);\n        vec2 _14339 = vec2(dot(fa_mesh_fs_params[26], _14320), dot(fa_mesh_fs_params[27], _14320)) / vec2(max(dot(fa_mesh_fs_params[28], _14320), 9.9999997473787516355514526367188e-05));\n        float _14348;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _14348 = (_14339.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _14348 = 0.5 - (_14339.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_14339.x * 0.5) + 0.5, _14348) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8970;\n    if (fa_lm.z > 0.5)\n    {\n        _8970 = 0.0;\n    }\n    else\n    {\n        _8970 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _8986 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_8970 >= 1.0) && (!_8986))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _9001 = fa_light_texel(param_1);\n    bool _9016;\n    if (_8986)\n    {\n        _9016 = (int(_9001.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _9016 = _8986;\n    }\n    if (_9016)\n    {\n        return 0.0;\n    }\n    bool _9021 = _8970 < 1.0;\n    bool _9027;\n    if (_9021)\n    {\n        _9027 = _9001.w > 0.5;\n    }\n    else\n    {\n        _9027 = _9021;\n    }\n    return _9027 ? _8970 : 1.0;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _9289 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _9295;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _9295 = normalize(_9289);\n    }\n    else\n    {\n        _9295 = normalize(_9289 - world_pos);\n    }\n    vec3 _9310;\n    if (dot(gn, _9295) < 0.0)\n    {\n        _9310 = -gn;\n    }\n    else\n    {\n        _9310 = gn;\n    }\n    return _9310;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1151 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1164 = (c - (ru * hx)) - p;\n        vec3 _1170 = ru * (2.0 * hx);\n        float _1176 = max(dot(_1170, _1170), 9.9999999392252902907785028219223e-09);\n        float _1180 = dot(_1164, _1170);\n        float t = clamp((-_1180) / _1176, 0.0, 1.0);\n        if (_1151)\n        {\n            float _1195 = dot(r, _1170);\n            float _1201 = _1176 - (_1195 * _1195);\n            if (abs(_1201) > (9.9999997473787516355514526367188e-06 * _1176))\n            {\n                t = clamp(((dot(r, _1164) * _1195) - _1180) / _1201, 0.0, 1.0);\n            }\n        }\n        return (p + _1164) + (_1170 * t);\n    }\n    vec3 q = p;\n    float _1233 = dot(r, axis);\n    bool _1241;\n    if (_1151)\n    {\n        _1241 = abs(_1233) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1241 = _1151;\n    }\n    if (_1241)\n    {\n        float _1251 = dot(c - p, axis) / _1233;\n        if (_1251 > 0.0)\n        {\n            q = p + (r * _1251);\n        }\n    }\n    vec3 _1264 = q - c;\n    vec2 xy = vec2(dot(_1264, ru), dot(_1264, uu));\n    if (shape > 0.5)\n    {\n        float _1279 = length(xy);\n        if (_1279 > hx)\n        {\n            xy *= (hx / _1279);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _837 = abs(d);\n    float _839 = _837.x;\n    float _841 = _837.y;\n    bool _842 = _839 >= _841;\n    bool _850;\n    if (_842)\n    {\n        _850 = _839 >= _837.z;\n    }\n    else\n    {\n        _850 = _842;\n    }\n    int _851;\n    if (_850)\n    {\n        _851 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _864;\n        if (_841 >= _837.z)\n        {\n            _864 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _864 = (d.z > 0.0) ? 4 : 5;\n        }\n        _851 = _864;\n    }\n    return _851;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1070 = dot(d, right);\n    float _1074 = dot(d, up);\n    float _1085;\n    if (((_1070 * _1070) + (_1074 * _1074)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1085 = atan(_1074, _1070) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1085 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1085 - floor(_1085)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1317 = fa_light_base(param);\n    bool _1321 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1317;\n    vec4 _1325 = fa_light_texel(param_1);\n    int param_2 = _1317 + 1;\n    vec4 _1330 = fa_light_texel(param_2);\n    float _1333 = _1330.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1343 = _1321 && (_1333 > 2.5);\n    fa_light_is_area = _1343;\n    bool _1345 = _1333 < 0.5;\n    vec3 l;\n    if (_1345)\n    {\n        l = normalize(_1325.xyz);\n        if (_1321)\n        {\n            int param_3 = _1317 + 6;\n            vec4 _1359 = fa_light_texel(param_3);\n            if (_1359.z > 0.5)\n            {\n                int param_4 = _1317 + 4;\n                vec4 _1369 = fa_light_texel(param_4);\n                int param_5 = _1317 + 5;\n                vec4 _1374 = fa_light_texel(param_5);\n                vec2 param_6 = _1359.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1369.xyz) * _1369.w, (-dot(world_pos, _1374.xyz)) * _1374.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1404 = _1325.xyz;\n        vec3 _1406 = _1404 - world_pos;\n        vec3 to_light = _1406;\n        float _1409 = length(_1406);\n        float reach = _1409;\n        bool front = true;\n        if (_1343)\n        {\n            int param_8 = _1317 + 7;\n            reach = max(_1409 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1317 + 4;\n            vec4 _1433 = fa_light_texel(param_9);\n            int param_10 = _1317 + 5;\n            vec4 _1438 = fa_light_texel(param_10);\n            int param_11 = _1317 + 6;\n            vec4 _1443 = fa_light_texel(param_11);\n            float _1444 = _1443.w;\n            int param_12 = _1317 + 2;\n            vec3 _1451 = normalize(fa_light_texel(param_12).xyz);\n            bool _1453 = _1444 > 1.5;\n            bool _1461;\n            if (!_1453)\n            {\n                _1461 = dot(_1451, to_light) < 0.0;\n            }\n            else\n            {\n                _1461 = _1453;\n            }\n            front = _1461;\n            vec3 r = vec3(0.0);\n            bool _1467 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1478;\n            if (_1467)\n            {\n                _1478 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1478 = _1467;\n            }\n            vec4 _1479;\n            if (_1478)\n            {\n                _1479 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1479 = fa_mesh_fs_params[0];\n            }\n            vec3 _1492 = _1479.xyz - world_pos;\n            bool _1496 = dot(n, n) > 0.5;\n            bool _1504;\n            if (_1496)\n            {\n                _1504 = dot(_1492, _1492) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1504 = _1496;\n            }\n            if (_1504)\n            {\n                r = reflect(-normalize(_1492), normalize(n));\n            }\n            vec3 param_13 = _1404;\n            vec3 param_14 = _1451;\n            vec3 param_15 = _1433.xyz;\n            vec3 param_16 = _1438.xyz;\n            float param_17 = _1433.w;\n            float param_18 = _1438.w;\n            float param_19 = _1444;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1540 = length(to_light);\n        dist = _1540;\n        l = to_light / vec3(max(_1540, 9.9999997473787516355514526367188e-05));\n        float _1554 = reach / max(_1325.w, 0.001000000047497451305389404296875);\n        float _1560 = clamp(1.0 - (_1554 * _1554), 0.0, 1.0);\n        float _1562;\n        if (front)\n        {\n            _1562 = _1560 * _1560;\n        }\n        else\n        {\n            _1562 = 0.0;\n        }\n        atten = _1562;\n        bool _1573 = _1333 < 2.5;\n        if ((_1333 > 1.5) && _1573)\n        {\n            int param_22 = _1317 + 2;\n            vec4 _1581 = fa_light_texel(param_22);\n            float _1591 = _1581.w;\n            int param_23 = _1317 + 3;\n            vec4 _1596 = fa_light_texel(param_23);\n            float _1597 = _1596.x;\n            float cos_inner = _1597;\n            if (_1597 > 1.5)\n            {\n                cos_inner = mix(_1591, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1591, cos_inner, dot(-l, normalize(_1581.xyz)));\n        }\n        if (_1321 && (_1333 < 1.5))\n        {\n            int param_24 = _1317 + 6;\n            vec4 _1621 = fa_light_texel(param_24);\n            if (_1621.z > 0.5)\n            {\n                vec3 _1629 = -to_light;\n                int param_25 = _1317 + 4;\n                int param_26 = _1317 + 5;\n                vec3 _1643 = fa_light_texel(param_25).xyz;\n                vec3 _1647 = fa_light_texel(param_26).xyz;\n                vec3 _1656 = vec3(dot(_1629, _1643), dot(_1629, _1647), dot(_1629, cross(_1643, _1647)));\n                vec3 param_27 = _1656;\n                int _1660 = fa_cube_face(param_27);\n                int param_28 = _1660;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1687 = vec2(dot(_1656, cross(param_29, param_30)), dot(_1656, param_30)) / vec2(max(dot(_1656, param_29), 9.9999997473787516355514526367188e-05));\n                int _1691 = _1660 / 3;\n                vec2 param_31 = _1621.xy + (vec2(float(_1660 - (_1691 * 3)), float(_1691)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1687.x), 0.5 - (0.5 * _1687.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1317 + 7;\n            vec4 _1721 = fa_light_texel(param_33);\n            if (_1721.z > 0.5)\n            {\n                int param_34 = _1317 + 2;\n                int param_35 = _1317 + 4;\n                int param_36 = _1317 + 5;\n                vec2 param_37 = _1721.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1321 && _1573)\n            {\n                int param_42 = _1317 + 6;\n                vec4 _1768 = fa_light_texel(param_42);\n                int param_43 = _1317 + 7;\n                vec4 _1773 = fa_light_texel(param_43);\n                bool _1776 = _1768.z > 0.5;\n                bool _1783;\n                if (!_1776)\n                {\n                    _1783 = _1773.z > 0.5;\n                }\n                else\n                {\n                    _1783 = _1776;\n                }\n                if (_1783)\n                {\n                    int param_44 = _1317 + 2;\n                    vec4 _1790 = fa_light_texel(param_44);\n                    vec3 _1794 = normalize(_1790.xyz);\n                    int param_45 = _1317 + 4;\n                    vec4 _1799 = fa_light_texel(param_45);\n                    int param_46 = _1317 + 5;\n                    vec4 _1804 = fa_light_texel(param_46);\n                    if (_1776)\n                    {\n                        vec3 _1812 = -to_light;\n                        float _1819 = _1790.w;\n                        float _1835 = 0.5 / max(dot(_1812, _1794) * (sqrt(max(1.0 - (_1819 * _1819), 0.0)) / max(_1819, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1768.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1812, _1799.xyz) * _1835), 0.5 - (dot(_1812, _1804.xyz) * _1835));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1773.z > 0.5)\n                    {\n                        vec2 param_49 = _1773.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1794;\n                        vec3 param_52 = _1799.xyz;\n                        vec3 param_53 = _1804.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _15822 = _1330.xyz * atten;\n    if (_1321)\n    {\n        _15822 *= fa_light_tint;\n    }\n    int _1904;\n    if (_1345)\n    {\n        _1904 = 0;\n    }\n    else\n    {\n        _1904 = ((_1333 > 1.5) && (_1333 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _15822, atten, 1.0, dist, _1904);\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2648;\n    if (i == 0)\n    {\n        _2648 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2666;\n        if (i == 1)\n        {\n            _2666 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2674;\n            if (i == 2)\n            {\n                _2674 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2674 = fa_shadows[24].w;\n            }\n            _2666 = _2674;\n        }\n        _2648 = _2666;\n    }\n    return _2648;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3116 = fa_vsm_texel(param);\n    int _3119 = entry & 3;\n    float _3122;\n    if (_3119 == 0)\n    {\n        _3122 = _3116.x;\n    }\n    else\n    {\n        float _3130;\n        if (_3119 == 1)\n        {\n            _3130 = _3116.y;\n        }\n        else\n        {\n            float _3138;\n            if (_3119 == 2)\n            {\n                _3138 = _3116.z;\n            }\n            else\n            {\n                _3138 = _3116.w;\n            }\n            _3130 = _3138;\n        }\n        _3122 = _3130;\n    }\n    return _3122;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3165 = 0.125 * exp2(float(level));\n    float _3171 = exp2(float(got - level));\n    float _3194 = _3165 * _3171;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3165)) + vec2(0.5))) / vec2(_3171)) * _3194), _3194, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3213 = 0.125 * exp2(float(level));\n    vec2 _3222 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3213));\n    float _3224 = _3222.x;\n    bool _3225 = _3224 < 0.0;\n    bool _3232;\n    if (!_3225)\n    {\n        _3232 = _3222.y < 0.0;\n    }\n    else\n    {\n        _3232 = _3225;\n    }\n    bool _3239;\n    if (!_3232)\n    {\n        _3239 = _3224 >= 64.0;\n    }\n    else\n    {\n        _3239 = _3232;\n    }\n    bool _3246;\n    if (!_3239)\n    {\n        _3246 = _3222.y >= 64.0;\n    }\n    else\n    {\n        _3246 = _3239;\n    }\n    if (_3246)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3262 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3222)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3262.y * 64) + _3262.x;\n    float _3274 = fa_vsm_entry(param, param_1);\n    if (_3274 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3286 = (int(_3274 + 0.5) >> 14) & 15;\n    if (_3286 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3286;\n        vec2 param_4 = _3222;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3274);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3222 * _3213), _3213, _3274);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3323 = int(found.w + 0.5);\n    int _3331 = (_3323 & 16383) - 1;\n    int _3337 = int(fa_shadows[44].w + 0.5);\n    float _3341 = found.z * 0.0078125;\n    float _3346;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3346 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3346 = found.z * 0.01171875;\n    }\n    float _3359 = _3346 * b.z;\n    int _3385 = _3331 / _3337;\n    vec2 _3396 = vec2(float(_3331 - (_3385 * _3337)), float(_3385)) * 136.0;\n    uv = ((_3396 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3359)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3396 + vec2(0.5)) / fa_shadows[46].xy, (_3396 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3430 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3435;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3435 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3435 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3359)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3435 * (1.0 + (0.5 * b.w))) / _3430), _3341, _3430, ((_3341 * min(b.w, 3.0)) * 0.5) / _3430);\n    fa_vsm_fresh = float(_3323 >> 18);\n    return (_3323 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2963 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2968 = clamp(dot(n, l), 0.0, 1.0);\n    float _2974 = sqrt(1.0 - (_2968 * _2968));\n    float _2982 = min(_2974 / max(_2968, 0.20000000298023223876953125), 4.0);\n    float _2987;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2987 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2987 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _3012 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2987 * _2974)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _3012.xy;\n    z = vec4(0.0);\n    float _3020 = _3012.x;\n    bool _3023 = _3020 < rect.x;\n    bool _3032;\n    if (!_3023)\n    {\n        _3032 = _3020 > rect.z;\n    }\n    else\n    {\n        _3032 = _3023;\n    }\n    bool _3041;\n    if (!_3032)\n    {\n        _3041 = _3012.y < rect.y;\n    }\n    else\n    {\n        _3041 = _3032;\n    }\n    bool _3050;\n    if (!_3041)\n    {\n        _3050 = _3012.y > rect.w;\n    }\n    else\n    {\n        _3050 = _3041;\n    }\n    bool _3057;\n    if (!_3050)\n    {\n        _3057 = _3012.z > 1.0;\n    }\n    else\n    {\n        _3057 = _3050;\n    }\n    if (_3057)\n    {\n        return false;\n    }\n    float _3066;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3066 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3066 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_3012.z - ((_3066 * (1.0 + (0.5 * _2982))) / _2963), fa_shadows[ci * 1 + 20].x, _2963, ((fa_shadows[ci * 1 + 20].x * min(_2982, 3.0)) * 0.5) / _2963);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2707 = fa_shadow_depth(param, param_1);\n    float _2711;\n    if (conv.x < 0.5)\n    {\n        _2711 = _2707;\n    }\n    else\n    {\n        _2711 = (conv.y * conv.z) / (conv.z - (_2707 * (conv.z - conv.y)));\n    }\n    return _2711;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2609;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2609 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2609 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2609, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2757 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2763 = vec2(cos(_2757), sin(_2757));\n    vec2 dir = _2763;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2772;\n        if (k < 0.0)\n        {\n            _2772 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2772 = k;\n        }\n        float _2794 = clamp((_2772 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2812 = sqrt((float(i) + 0.5) * 0.0625) * _2794;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2812));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2826 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2826 < (zr - (_2812 * plane)))\n            {\n                sum += _2826;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2854 = sum / cnt;\n        float _2864;\n        if (k < 0.0)\n        {\n            _2864 = (-k) / max(_2854, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2864 = k;\n        }\n        fa_shadow_want = ((max(zr - _2854, 0.0) * unit) * _2864) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2763;\n    }\n    float lit = 0.0;\n    int _2898 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2898; i_1++)\n    {\n        float _2917 = sqrt((float(i_1) + 0.5) / float(_2898)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2917));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2917 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2898);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4419 = int(fa_shadows[25].x + 0.5);\n    if (_4419 < 1)\n    {\n        return 1.0;\n    }\n    bool _4428 = fa_shadows[29].y > 0.5;\n    float _4438 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4441;\n    if (_4428)\n    {\n        _4441 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4419 - 1;\n        _4441 = fa_shadow_split_at(param);\n    }\n    if (_4438 > _4441)\n    {\n        return 1.0;\n    }\n    int _4463 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4428)\n    {\n        int _4480 = int(fa_shadows[45].w + 0.5);\n        float _4495 = log2(max(((fa_shadows[45].x * _4438) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4500 = clamp(int(floor(_4495)), 0, _4480);\n        own = _4500;\n        if (((fa_shadows[25].y > 0.0) && (_4495 > 0.0)) && (_4500 < _4480))\n        {\n            t = clamp((fract(_4495) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4525 = (_4463 == 2) && (own < _4480);\n        wide = _4525;\n        int _4527;\n        if (_4525)\n        {\n            _4527 = min((own + 2), _4480);\n        }\n        else\n        {\n            _4527 = own;\n        }\n        m = _4527;\n        end = _4480 + 1;\n        tries = _4480 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4543 = _4419 > 1;\n        bool _4550;\n        if (_4543)\n        {\n            _4550 = _4438 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4550 = _4543;\n        }\n        if (_4550)\n        {\n            m = 1;\n        }\n        bool _4554 = _4419 > 2;\n        bool _4561;\n        if (_4554)\n        {\n            _4561 = _4438 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4561 = _4554;\n        }\n        if (_4561)\n        {\n            m = 2;\n        }\n        bool _4565 = _4419 > 3;\n        bool _4572;\n        if (_4565)\n        {\n            _4572 = _4438 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4572 = _4565;\n        }\n        if (_4572)\n        {\n            m = 3;\n        }\n        int _4576 = min(_4419, 4);\n        end = _4576;\n        tries = _4576;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4428)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4612 = clamp(dot(n, l), 0.0, 1.0);\n        float _4618 = sqrt(1.0 - (_4612 * _4612));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4618, min(_4618 / max(_4612, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4711;\n    int _4782;\n    float _4810;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4428)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4665 = fa_vsm_page_at(param_1, param_2);\n            float _4667 = _4665.w;\n            bool _4668 = _4667 >= 0.0;\n            has = _4668;\n            none = (_4667 > (-1.5)) && (!_4668);\n            if (_4668)\n            {\n                vec4 param_3 = _4665;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4688 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4688;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4704 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4704;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4711 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4711 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4463;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4711;\n            float _4753 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4753;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4782 = end;\n            }\n            else\n            {\n                _4782 = m + 1;\n            }\n            m = _4782;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4428)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4810 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4810 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4829 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4810, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4438 - (fa_shadow_split_at(param_29) - _4829)) / _4829, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4428)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4428)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4878 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4438 - (fa_shadows[24].x - _4878)) / _4878, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4899;\n        if ((found + 1) < _4419)\n        {\n            _4899 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4899 = 1.0;\n        }\n        s = mix(s, _4899, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5089 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5095;\n    if (_5089)\n    {\n        _5095 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5095 = _5089;\n    }\n    if (_5095)\n    {\n        float _5109 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5117 = vec4(fa_world_pos, 1.0);\n        float _5123 = dot(fa_mesh_fs_params[28], _5117);\n        if (_5123 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5142 = vec2(dot(fa_mesh_fs_params[26], _5117), dot(fa_mesh_fs_params[27], _5117)) / vec2(_5123);\n            float _5147 = (_5142.x * 0.5) + 0.5;\n            float _5151;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5151 = (_5142.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5151 = 0.5 - (_5142.y * 0.5);\n            }\n            bool _5167 = _5147 >= 0.0;\n            bool _5173;\n            if (_5167)\n            {\n                _5173 = _5147 < 1.0;\n            }\n            else\n            {\n                _5173 = _5167;\n            }\n            bool _5179;\n            if (_5173)\n            {\n                _5179 = _5151 >= 0.0;\n            }\n            else\n            {\n                _5179 = _5173;\n            }\n            bool _5185;\n            if (_5179)\n            {\n                _5185 = _5151 < 1.0;\n            }\n            else\n            {\n                _5185 = _5179;\n            }\n            if (_5185)\n            {\n                ivec2 _5201 = clamp(ivec2(vec2(_5147, _5151) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _5209 = texelFetch(fa_screen_tex_fa_shadow_smp, _5201, 0);\n                bool _5212 = _5209.w > 0.5;\n                bool _5228;\n                if (_5212)\n                {\n                    _5228 = abs(_5109 - _5209.x) <= (((0.00200000009499490261077880859375 * _5109) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5228 = _5212;\n                }\n                if (_5228)\n                {\n                    rt_hit = true;\n                    rt_vis = _5209.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5248 = texelFetch(fa_screen_tex_fa_shadow_smp, _5201 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5249 = _5248.x;\n                        if (_5249 < 16777214.0)\n                        {\n                            float param = _5249;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5262 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5262)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5275 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5275;\n    }\n    if (rt_hit)\n    {\n        float _5280;\n        if (_5262)\n        {\n            _5280 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5280 = rt_vis;\n        }\n        return _5280;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5298 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5305 = texelFetch(fa_screen_tex_fa_shadow_smp, _5298, 0);\n    bool _5308 = _5305.w > 0.5;\n    bool _5318;\n    if (_5308)\n    {\n        _5318 = abs(d - _5305.x) <= tol;\n    }\n    else\n    {\n        _5318 = _5308;\n    }\n    if (_5318)\n    {\n        best = min(best, mod(floor(_5305.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5298;\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3494 = int(face.y + 0.5);\n    int _3505 = 32 >> _3494;\n    int _3508 = 32 >> ((want < _3494) ? _3494 : want);\n    int n = _3508;\n    vec2 _3520 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3532 = ivec2(clamp(floor(_3520 * float(_3508)), vec2(0.0), vec2(float(_3508 - 1))));\n    ivec2 page = _3532;\n    int _3550 = (((((_3505 * _3505) - (_3508 * _3508)) * 4) / 3) + (_3532.y * _3508)) + _3532.x;\n    int param = int(face.x + 0.5) + (_3550 >> 2);\n    vec4 _3560 = fa_light_texel(param);\n    int _3563 = _3550 & 3;\n    float _3567;\n    if (_3563 == 0)\n    {\n        _3567 = _3560.x;\n    }\n    else\n    {\n        float _3575;\n        if (_3563 == 1)\n        {\n            _3575 = _3560.y;\n        }\n        else\n        {\n            float _3583;\n            if (_3563 == 2)\n            {\n                _3583 = _3560.z;\n            }\n            else\n            {\n                _3583 = _3560.w;\n            }\n            _3575 = _3583;\n        }\n        _3567 = _3575;\n    }\n    if (_3567 < 0.5)\n    {\n        return -1;\n    }\n    int _3602 = int(_3567 + 0.5);\n    int _3606 = (_3602 >> 14) & 15;\n    int _3608 = 32 >> _3606;\n    n = _3608;\n    float _3611 = float(_3608);\n    page = ivec2(clamp(floor(_3520 * _3611), vec2(0.0), vec2(float(_3608 - 1))));\n    int _3623 = (_3602 & 16383) - 1;\n    int _3628 = int(fa_shadows[44].w + 0.5);\n    float _3639 = ((2.0 * face.z) * q.z) / (_3611 * 128.0);\n    float _3644;\n    if (biases.y > 0.0)\n    {\n        _3644 = biases.y;\n    }\n    else\n    {\n        _3644 = 1.5 * _3639;\n    }\n    vec3 _3658 = q + (dq * _3644);\n    float _3666 = _3658.z;\n    int _3686 = _3623 / _3628;\n    vec2 _3696 = vec2(float(_3623 - (_3686 * _3628)), float(_3686)) * 136.0;\n    uv = ((_3696 + vec2(4.0)) + clamp(((((_3658.xy / vec2((2.0 * face.z) * max(_3666, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3696 + vec2(0.5)) / fa_shadows[46].xy, (_3696 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3726;\n    if (biases.x > 0.0)\n    {\n        _3726 = biases.x;\n    }\n    else\n    {\n        _3726 = 1.5 * _3639;\n    }\n    z = vec4(_3666 - (_3726 * (1.0 + (0.5 * biases.z))), _3639, (_3639 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3602 >> 18);\n    return _3606;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3760 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3767;\n    if (!_3760)\n    {\n        _3767 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3767 = _3760;\n    }\n    if (_3767)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3780 = fa_light_texel(param);\n    float _3781 = _3780.x;\n    if (_3781 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3790 = int(_3781 + 0.5);\n    int param_1 = _3790;\n    vec4 _3794 = fa_light_texel(param_1);\n    int param_2 = _3790 + 1;\n    vec4 _3799 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3802 = _3794.y;\n    if (_3802 > 0.0)\n    {\n        float _3819 = 1.0 - smoothstep(0.75 * _3802, _3802, length(world - fa_shadows[27].xyz));\n        fade = _3819;\n        if (_3819 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3827 = _3794.x;\n    bool _3828 = _3827 > 2.5;\n    int face = 0;\n    bool _3832 = _3827 > 3.5;\n    bool _3844;\n    if (!_3832)\n    {\n        bool _3837 = !_3828;\n        bool _3843;\n        if (_3837)\n        {\n            _3843 = _3827 > 1.5;\n        }\n        else\n        {\n            _3843 = _3837;\n        }\n        _3844 = _3843;\n    }\n    else\n    {\n        _3844 = _3832;\n    }\n    if (_3844)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3858 = clamp(dot(n, l), 0.0, 1.0);\n    float _3864 = sqrt(1.0 - (_3858 * _3858));\n    int _3869 = int(_3794.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3828)\n    {\n        int param_4 = _3790 + 2;\n        vec4 _3888 = fa_light_texel(param_4);\n        int param_5 = (_3790 + 3) + face;\n        vec4 _3895 = fa_light_texel(param_5);\n        if (_3895.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3906 = world - lpos;\n        vec3 axis;\n        if (_3832)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3906;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3864;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3790 + 4;\n            vec3 _3936 = fa_light_texel(param_12).xyz;\n            int param_13 = _3790 + 5;\n            vec3 _3942 = fa_light_texel(param_13).xyz;\n            int param_14 = _3790 + 6;\n            vec3 _3948 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3906, _3936), dot(_3906, _3942), dot(_3906, _3948));\n            vec3 _3968 = vec3(dot(n, _3936), dot(n, _3942), dot(n, _3948));\n            axis = _3968;\n            dq = _3968 * _3864;\n        }\n        planes = _3888.xy;\n        bool _3978 = q.z < _3888.x;\n        bool _3987;\n        if (!_3978)\n        {\n            _3987 = q.z > planes.y;\n        }\n        else\n        {\n            _3987 = _3978;\n        }\n        bool _4000;\n        if (!_3987)\n        {\n            _4000 = abs(q.x) > (_3888.w * q.z);\n        }\n        else\n        {\n            _4000 = _3987;\n        }\n        bool _4013;\n        if (!_4000)\n        {\n            _4013 = abs(q.y) > (_3888.w * q.z);\n        }\n        else\n        {\n            _4013 = _4000;\n        }\n        if (_4013)\n        {\n            return 1.0;\n        }\n        float _4020 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3799.xy, min(sqrt(1.0 - (_4020 * _4020)) / max(abs(dot(n, _3906)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3895.xy, _3888.w, 0.0);\n        int _4093 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3888.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3799.z)), int(_3895.z + 0.5), 5);\n        own = _4093;\n        bool _4098 = (_3869 == 2) && (_4093 < 5);\n        wide = _4098;\n        tries = _4098 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4107 = (_3790 + 2) + (face * 6);\n        int param_15 = _4107;\n        int param_16 = _4107 + 1;\n        int param_17 = _4107 + 3;\n        vec4 _4121 = fa_light_texel(param_17);\n        int param_18 = _4107 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4107 + 5;\n        vec4 _4130 = fa_light_texel(param_19);\n        float _4142 = _4130.x * max(dot(_4121, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4159 = clamp(dot(n, _4121.xyz), -1.0, 1.0);\n        float _4178 = min(sqrt(1.0 - (_4159 * _4159)) / max(abs(dot(n, world - lpos)) / max(dot(_4121, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4181 = _3799.y;\n        float _4183;\n        if (_4181 > 0.0)\n        {\n            _4183 = _4181;\n        }\n        else\n        {\n            _4183 = 1.5 * _4142;\n        }\n        vec4 _4203 = vec4(world + (n * (_4183 * _3864)), 1.0);\n        float _4207 = dot(_4121, _4203);\n        if (_4207 < _4130.y)\n        {\n            return 1.0;\n        }\n        vec2 _4224 = vec2(dot(fa_light_texel(param_15), _4203), dot(fa_light_texel(param_16), _4203)) / vec2(_4207);\n        uv = _4224;\n        bool _4229 = _4224.x < rect.x;\n        bool _4238;\n        if (!_4229)\n        {\n            _4238 = uv.x > rect.z;\n        }\n        else\n        {\n            _4238 = _4229;\n        }\n        bool _4247;\n        if (!_4238)\n        {\n            _4247 = uv.y < rect.y;\n        }\n        else\n        {\n            _4247 = _4238;\n        }\n        bool _4256;\n        if (!_4247)\n        {\n            _4256 = uv.y > rect.w;\n        }\n        else\n        {\n            _4256 = _4247;\n        }\n        if (_4256)\n        {\n            return 1.0;\n        }\n        float _4262 = _3799.x;\n        float _4264;\n        if (_4262 > 0.0)\n        {\n            _4264 = _4262;\n        }\n        else\n        {\n            _4264 = 1.5 * _4142;\n        }\n        z = vec4(_4207 - (_4264 * (1.0 + (0.5 * _4178))), _4142, (_4142 * min(_4178, 3.0)) * 0.5, 0.0);\n        planes = _4130.yz;\n    }\n    float s = -1.0;\n    int _4304;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4336;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3828)\n        {\n            if (wide)\n            {\n                _4304 = min((own + 2), 5);\n            }\n            else\n            {\n                _4304 = own;\n            }\n            int param_20 = _4304;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4325 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4325;\n            if (_4325 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4336 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4336 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3869;\n        float param_37 = _3794.w;\n        float param_38 = _4336;\n        float _4379 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4379 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4379;\n        if (_3828)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4399;\n    if (s < 0.0)\n    {\n        _4399 = 1.0;\n    }\n    else\n    {\n        _4399 = mix(1.0, s, fade);\n    }\n    return _4399;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5681 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5687;\n    if (_5681)\n    {\n        _5687 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5687 = _5681;\n    }\n    bool _5693;\n    if (_5687)\n    {\n        _5693 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5693 = _5687;\n    }\n    if (_5693)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5705 = fa_light_texel(param);\n        float _5706 = _5705.z;\n        if (_5706 > 0.5)\n        {\n            traced = true;\n            float _5719 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5724 = fa_rt_slope;\n            float _5725 = ((0.00200000009499490261077880859375 * _5719) + 0.00999999977648258209228515625) + _5724;\n            vec4 _5731 = vec4(world, 1.0);\n            float _5736 = dot(fa_mesh_fs_params[28], _5731);\n            if (_5736 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5753 = vec2(dot(fa_mesh_fs_params[26], _5731), dot(fa_mesh_fs_params[27], _5731)) / vec2(_5736);\n                float _5758 = (_5753.x * 0.5) + 0.5;\n                float _5762;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5762 = (_5753.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5762 = 0.5 - (_5753.y * 0.5);\n                }\n                bool _5778 = _5758 >= 0.0;\n                bool _5784;\n                if (_5778)\n                {\n                    _5784 = _5758 < 1.0;\n                }\n                else\n                {\n                    _5784 = _5778;\n                }\n                bool _5790;\n                if (_5784)\n                {\n                    _5790 = _5762 >= 0.0;\n                }\n                else\n                {\n                    _5790 = _5784;\n                }\n                bool _5796;\n                if (_5790)\n                {\n                    _5796 = _5762 < 1.0;\n                }\n                else\n                {\n                    _5796 = _5790;\n                }\n                if (_5796)\n                {\n                    ivec2 _5803 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5814 = clamp(ivec2(vec2(_5758, _5762) * fa_mesh_fs_params[24].zw), ivec2(0), _5803 - ivec2(1));\n                    bool _5817 = _5706 < 1.5;\n                    float _5818;\n                    if (_5817)\n                    {\n                        _5818 = 1.0;\n                    }\n                    else\n                    {\n                        _5818 = (_5706 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5832 = texelFetch(fa_screen_tex_fa_shadow_smp, _5814, 0);\n                    bool _5835 = _5832.w > 0.5;\n                    bool _5845;\n                    if (_5835)\n                    {\n                        _5845 = abs(_5719 - _5832.x) <= _5725;\n                    }\n                    else\n                    {\n                        _5845 = _5835;\n                    }\n                    if (_5845)\n                    {\n                        best = mod(floor(_5832.z / _5818), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5814;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5814 + ivec2(-1);\n                        ivec2 param_2 = _5803;\n                        float param_3 = _5719;\n                        float param_4 = _5725;\n                        float param_5 = _5818;\n                        float param_6 = best;\n                        float _5870 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5870;\n                        ivec2 param_7 = _5814 + ivec2(0, -1);\n                        ivec2 param_8 = _5803;\n                        float param_9 = _5719;\n                        float param_10 = _5725;\n                        float param_11 = _5818;\n                        float param_12 = _5870;\n                        float _5884 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5884;\n                        ivec2 param_13 = _5814 + ivec2(1, -1);\n                        ivec2 param_14 = _5803;\n                        float param_15 = _5719;\n                        float param_16 = _5725;\n                        float param_17 = _5818;\n                        float param_18 = _5884;\n                        float _5898 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5898;\n                        ivec2 param_19 = _5814 + ivec2(-1, 0);\n                        ivec2 param_20 = _5803;\n                        float param_21 = _5719;\n                        float param_22 = _5725;\n                        float param_23 = _5818;\n                        float param_24 = _5898;\n                        float _5912 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5912;\n                        ivec2 param_25 = _5814 + ivec2(1, 0);\n                        ivec2 param_26 = _5803;\n                        float param_27 = _5719;\n                        float param_28 = _5725;\n                        float param_29 = _5818;\n                        float param_30 = _5912;\n                        float _5926 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5926;\n                        ivec2 param_31 = _5814 + ivec2(-1, 1);\n                        ivec2 param_32 = _5803;\n                        float param_33 = _5719;\n                        float param_34 = _5725;\n                        float param_35 = _5818;\n                        float param_36 = _5926;\n                        float _5940 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5940;\n                        ivec2 param_37 = _5814 + ivec2(0, 1);\n                        ivec2 param_38 = _5803;\n                        float param_39 = _5719;\n                        float param_40 = _5725;\n                        float param_41 = _5818;\n                        float param_42 = _5940;\n                        float _5954 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5954;\n                        ivec2 param_43 = _5814 + ivec2(1);\n                        ivec2 param_44 = _5803;\n                        float param_45 = _5719;\n                        float param_46 = _5725;\n                        float param_47 = _5818;\n                        float param_48 = _5954;\n                        float _5968 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5968;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5987 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5803.x, 0), 0);\n                        float _5991;\n                        if (_5817)\n                        {\n                            _5991 = _5987.y;\n                        }\n                        else\n                        {\n                            float _5999;\n                            if (_5706 < 2.5)\n                            {\n                                _5999 = _5987.z;\n                            }\n                            else\n                            {\n                                _5999 = _5987.w;\n                            }\n                            _5991 = _5999;\n                        }\n                        if (_5991 < 16777214.0)\n                        {\n                            float param_49 = _5991;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _6018 = !traced;\n    bool _6025;\n    if (!_6018)\n    {\n        _6025 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _6025 = _6018;\n    }\n    if (_6025)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _6038 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _6038;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _8169 = fa_mesh_fs_params[24].x < 0.5;\n    bool _8176;\n    if (!_8169)\n    {\n        _8176 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _8176 = _8169;\n    }\n    if (_8176)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _8189 = fa_light_texel(param);\n    float _8190 = _8189.y;\n    float len = _8190;\n    if (_8190 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8200 = fa_mesh_fs_params[71].x > 0.0;\n    bool _8208;\n    if (_8200)\n    {\n        _8208 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _8208 = _8200;\n    }\n    vec4 _8209;\n    if (_8208)\n    {\n        _8209 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _8209 = fa_mesh_fs_params[0];\n    }\n    float _8220 = length(world - _8209.xyz);\n    float _8229 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _8220);\n    if (_8229 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8235 = len;\n    float _8238 = min(_8235, 0.89999997615814208984375 * dist);\n    len = _8238;\n    float _8243 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8220);\n    float _8248 = _8243 + (0.5 * _8238);\n    vec3 _8254 = world + (gn * _8243);\n    float _8256 = fa_shadow_noise();\n    float occ = 0.0;\n    float _8317;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8271 = (float(k) + _8256) * 0.083333335816860198974609375;\n        vec3 _8279 = _8254 + (l * (_8271 * len));\n        vec4 _8285 = vec4(_8279, 1.0);\n        float _8290 = dot(fa_mesh_fs_params[28], _8285);\n        if (_8290 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _8308 = vec2(dot(fa_mesh_fs_params[26], _8285), dot(fa_mesh_fs_params[27], _8285)) / vec2(_8290);\n        float _8312 = _8308.x * 0.5;\n        float _8313 = _8312 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8317 = (_8308.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8317 = 0.5 - (_8308.y * 0.5);\n        }\n        bool _8333 = _8313 < 0.0;\n        bool _8340;\n        if (!_8333)\n        {\n            _8340 = _8313 >= 1.0;\n        }\n        else\n        {\n            _8340 = _8333;\n        }\n        bool _8347;\n        if (!_8340)\n        {\n            _8347 = _8317 < 0.0;\n        }\n        else\n        {\n            _8347 = _8340;\n        }\n        bool _8354;\n        if (!_8347)\n        {\n            _8354 = _8317 >= 1.0;\n        }\n        else\n        {\n            _8354 = _8347;\n        }\n        if (_8354)\n        {\n            break;\n        }\n        vec4 _8378 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_8313, _8317) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_8378.w < 0.5)\n        {\n            continue;\n        }\n        float _8396 = (dot(fa_mesh_fs_params[29].xyz, _8279) + fa_mesh_fs_params[29].w) - _8378.x;\n        if ((_8396 > _8243) && (_8396 < _8248))\n        {\n            occ = max(occ, (1.0 - (_8271 * _8271)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_8313, 0.5 - _8312), min(_8317, 1.0 - _8317))));\n        }\n    }\n    return 1.0 - (occ * _8229);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9094 = fa_baked_keep(param);\n    if (_9094 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _9120 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _15905 = _9120.color;\n    float _15906 = _9120.attenuation;\n    float _15907 = _9120.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _9124 = shadow_always || fa_light_is_area;\n    bool _9131;\n    if (!_9124)\n    {\n        _9131 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _9131 = _9124;\n    }\n    bool _9140;\n    if (!_9131)\n    {\n        _9140 = dot(seen, _9120.direction) > 0.0;\n    }\n    else\n    {\n        _9140 = _9131;\n    }\n    bool _9149;\n    if (!_9140)\n    {\n        _9149 = dot(coat, _9120.direction) > 0.0;\n    }\n    else\n    {\n        _9149 = _9140;\n    }\n    bool _9156;\n    if (_9149)\n    {\n        _9156 = _9120.type == 0;\n    }\n    else\n    {\n        _9156 = _9149;\n    }\n    if (_9156 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _9120.direction;\n        float _9167 = fa_shadow_factor(param_5, param_6);\n        _15907 = _9167;\n        _15905 = (_15905 * _9167) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9184;\n        if (_9149)\n        {\n            _9184 = _9120.type != 0;\n        }\n        else\n        {\n            _9184 = _9149;\n        }\n        bool _9190;\n        if (_9184)\n        {\n            _9190 = _15906 > 0.0;\n        }\n        else\n        {\n            _9190 = _9184;\n        }\n        if (_9190)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _9120.direction;\n            float _9209 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _15907 = _9209;\n            _15905 = (_15905 * _9209) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9228;\n    if (_9149)\n    {\n        _9228 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _9228 = _9149;\n    }\n    bool _9234;\n    if (_9228)\n    {\n        _9234 = _15906 > 0.0;\n    }\n    else\n    {\n        _9234 = _9228;\n    }\n    if (_9234)\n    {\n        float _9241;\n        if (_9120.type == 0)\n        {\n            _9241 = 1000000000.0;\n        }\n        else\n        {\n            _9241 = _9120._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _9120.direction;\n        float param_18 = _9241;\n        float _9259 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _15907 *= _9259;\n        _15905 *= _9259;\n    }\n    float _9272 = _15906;\n    float _9273 = _9272 * _9094;\n    _15906 = _9273;\n    vec3 _9277 = _15905;\n    vec3 _9278 = _9277 * _9094;\n    _15905 = _9278;\n    return LightSample(_9120.direction, _9278, _9273, _15907, _9120._distance, _9120.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _9349 = v - (n * dot(v, n));\n    vec3 t = _9349;\n    float _9353 = dot(_9349, _9349);\n    float l2 = _9353;\n    if (_9353 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _9363;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9363 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9363 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _9363;\n        l2 = dot(_9363, _9363);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9750;\n    if ((j == 0) || (j == 7))\n    {\n        _9750 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9760;\n        if ((j == 3) || (j == 4))\n        {\n            _9760 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9760 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9750 = _9760;\n    }\n    float _9781;\n    if ((j == 1) || (j == 2))\n    {\n        _9781 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9790;\n        if ((j == 5) || (j == 6))\n        {\n            _9790 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9790 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9781 = _9790;\n    }\n    return (pc + (ex * _9750)) + (ey * _9781);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _9398 = dot(a, a);\n    float _9402 = dot(b, b);\n    if ((_9398 < 1.0000000195414813782625560981111e-24) || (_9402 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9416 = a * inversesqrt(_9398);\n    vec3 _9421 = b * inversesqrt(_9402);\n    float _9425 = dot(_9416, _9421);\n    float _9428 = abs(_9425);\n    float g = (((((((((((0.0416471660137176513671875 * _9428) - 0.1924748718738555908203125) * _9428) + 0.4179156124591827392578125) * _9428) - 0.616057217121124267578125) * _9428) + 0.777722418308258056640625) * _9428) - 0.999542415142059326171875) * _9428) + 1.570791721343994140625;\n    if (_9425 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_9425 * _9425), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9416, _9421) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _9485 = a.z > 0.0;\n    bool _9489 = b.z > 0.0;\n    if (_9485 && _9489)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9485 != _9489)\n        {\n            vec3 _9524 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9524.z = 0.0;\n            if (_9485)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _9524;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9524;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _9524;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9524;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9573 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9599 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9625 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9651 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9573;\n    vec3 param_1 = _9599;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9599;\n    vec3 param_7 = _9625;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9625;\n    vec3 param_13 = _9651;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9651;\n    vec3 param_19 = _9573;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9819 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9837;\n    for (int k = 0; k < (2 * _9819); k++)\n    {\n        bool _9834 = k >= _9819;\n        if (_9834)\n        {\n            _9837 = k - _9819;\n        }\n        else\n        {\n            _9837 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9819 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9883 = 2 * _9837;\n            int param_4 = _9883 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9883 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9883 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9920 = bvec4(_9834);\n        vec4 param_16 = vec4(_9920.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9920.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9920.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9920.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9931 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9834)\n        {\n            vec2 _16242 = sum;\n            _16242.y = _16242.y + _9931;\n            sum = _16242;\n        }\n        else\n        {\n            vec2 _16245 = sum;\n            _16245.x = _16245.x + _9931;\n            sum = _16245;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9955 = fa_light_base(param);\n    int param_1 = _9955;\n    int param_2 = _9955 + 1;\n    int param_3 = _9955 + 2;\n    int param_4 = _9955 + 4;\n    vec4 _9977 = fa_light_texel(param_4);\n    int param_5 = _9955 + 5;\n    vec4 _9982 = fa_light_texel(param_5);\n    int param_6 = _9955 + 6;\n    vec4 _9987 = fa_light_texel(param_6);\n    float _9988 = _9987.w;\n    vec3 _9993 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9995 = _9988 < 1.5;\n    bool _10002;\n    if (_9995)\n    {\n        _10002 = dot(normalize(fa_light_texel(param_3).xyz), _9993) >= 0.0;\n    }\n    else\n    {\n        _10002 = _9995;\n    }\n    if (_10002)\n    {\n        return vec3(0.0);\n    }\n    bool _10011 = (_9988 > 0.5) && _9995;\n    float _10015 = _10011 ? 1.0539000034332275390625 : 1.0;\n    vec3 _10018 = _9977.xyz;\n    float _10020 = _9977.w;\n    vec3 _10026 = _9982.xyz;\n    float _10028 = _9982.w;\n    vec3 up = _10026 * (_10028 * _10015);\n    float _10034;\n    if (_10011)\n    {\n        _10034 = (3.1415927410125732421875 * _10020) * _10020;\n    }\n    else\n    {\n        _10034 = (4.0 * _10020) * _10028;\n    }\n    if (_9988 > 1.5)\n    {\n        vec3 _10060 = cross(_10018, -_9993);\n        vec3 perp = _10060;\n        float _10064 = dot(_10060, _10060);\n        vec3 _10067;\n        if (_10064 > 1.0000000133514319600180897396058e-10)\n        {\n            _10067 = perp * inversesqrt(_10064);\n        }\n        else\n        {\n            _10067 = _10026;\n        }\n        perp = _10067;\n        up = _10067 * _10028;\n    }\n    float _10088 = max(_10034, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _10098 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _10098;\n    vec3 param_10 = n;\n    vec3 param_11 = _9993;\n    vec3 param_12 = _10098;\n    vec3 param_13 = n;\n    vec3 param_14 = _10018 * (_10020 * _10015);\n    vec3 param_15 = _10098;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _10129 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _10129;\n    vec2 param_21 = _10129 + vec2(64.0, 0.0);\n    vec4 _10139 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9988;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _10151 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10151.x) + (((f0 * _10139.x) + ((vec3(f90) - f0) * _10139.y)) * _10151.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9993, _9993)) + _10088) / _10088) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7780 = 1.0 / alpha;\n    return ((2.0 + _7780) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7780)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7815 = max(dot(L.nc, l), 0.0);\n    float _7821 = max(dot(L.nc, h), 0.0);\n    float _7830 = ((_7821 * _7821) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7830) * _7830)) * (0.5 / max(mix((2.0 * _7815) * L.coat_ndv, _7815 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7815)) * _7815;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _10188;\n    if (L.sheen_on)\n    {\n        _10188 = L.sheen_scale;\n    }\n    else\n    {\n        _10188 = 1.0;\n    }\n    vec3 result = base * (L.keep * _10188);\n    vec3 _10201 = normalize(l + v);\n    int param = li;\n    vec3 _10212 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10221 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10201), 0.0);\n        float param_3 = _10221;\n        float param_4 = ndv;\n        result += ((L.sheen * _10212) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10221)) * _10221) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _10201;\n        float param_8 = max(dot(v, _10201), 0.0);\n        result += (_10212 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7683 = tdh / at;\n    float _7687 = bdh / ab;\n    float _7699 = ((_7683 * _7683) + (_7687 * _7687)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7699) * _7699);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7883 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7887 = max(_7883 * 0.25, 1.0);\n    float _7909 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7913 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7909) * pow(sqrt(max(1.0 - (_7909 * _7909), 0.0)), _7883)) * (_7883 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7913) * pow(sqrt(max(1.0 - (_7913 * _7913), 0.0)), _7887)) * (_7887 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7960 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7973 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8039 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _8039) * _8039);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7973 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7960);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7973;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7973 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7960, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7960));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(ivec2 p, ivec2 size, float d)\n{\n    ivec2 _5339 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5346 = texelFetch(fa_screen_tex_fa_shadow_smp, _5339, 0);\n    float _5352 = abs(d - _5346.x);\n    if ((_5346.w > 0.5) && (_5352 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5352;\n        fa_rt_many_px = _5339;\n    }\n}\n\nvec3 fa_rt_many(vec3 world, vec3 diffuse_color, vec3 spec_color)\n{\n    vec4 _5369 = vec4(world, 1.0);\n    vec2 _5388 = vec2(dot(fa_mesh_fs_params[26], _5369), dot(fa_mesh_fs_params[27], _5369)) / vec2(max(dot(fa_mesh_fs_params[28], _5369), 9.9999997473787516355514526367188e-05));\n    float _5397;\n    if (fa_mesh_fs_params[24].y > 0.5)\n    {\n        _5397 = (_5388.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5397 = 0.5 - (_5388.y * 0.5);\n    }\n    ivec2 _5415 = ivec2(fa_mesh_fs_params[24].zw);\n    ivec2 _5426 = clamp(ivec2(vec2((_5388.x * 0.5) + 0.5, _5397) * fa_mesh_fs_params[24].zw), ivec2(0), _5415 - ivec2(1));\n    float _5435 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    ivec2 param = _5426;\n    ivec2 param_1 = _5415;\n    float param_2 = _5435;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5435)))\n    {\n        ivec2 param_3 = _5426 + ivec2(-1, 0);\n        ivec2 param_4 = _5415;\n        float param_5 = _5435;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        ivec2 param_6 = _5426 + ivec2(1, 0);\n        ivec2 param_7 = _5415;\n        float param_8 = _5435;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        ivec2 param_9 = _5426 + ivec2(0, -1);\n        ivec2 param_10 = _5415;\n        float param_11 = _5435;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        ivec2 param_12 = _5426 + ivec2(0, 1);\n        ivec2 param_13 = _5415;\n        float param_14 = _5435;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        ivec2 param_15 = _5426 + ivec2(-1);\n        ivec2 param_16 = _5415;\n        float param_17 = _5435;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        ivec2 param_18 = _5426 + ivec2(1, -1);\n        ivec2 param_19 = _5415;\n        float param_20 = _5435;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        ivec2 param_21 = _5426 + ivec2(-1, 1);\n        ivec2 param_22 = _5415;\n        float param_23 = _5435;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        ivec2 param_24 = _5426 + ivec2(1);\n        ivec2 param_25 = _5415;\n        float param_26 = _5435;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        ivec2 param_27 = _5426 + ivec2(-2, 0);\n        ivec2 param_28 = _5415;\n        float param_29 = _5435;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        ivec2 param_30 = _5426 + ivec2(2, 0);\n        ivec2 param_31 = _5415;\n        float param_32 = _5435;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        ivec2 param_33 = _5426 + ivec2(0, -2);\n        ivec2 param_34 = _5415;\n        float param_35 = _5435;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        ivec2 param_36 = _5426 + ivec2(0, 2);\n        ivec2 param_37 = _5415;\n        float param_38 = _5435;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        ivec2 param_39 = _5426 + ivec2(-2);\n        ivec2 param_40 = _5415;\n        float param_41 = _5435;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        ivec2 param_42 = _5426 + ivec2(2, -2);\n        ivec2 param_43 = _5415;\n        float param_44 = _5435;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        ivec2 param_45 = _5426 + ivec2(-2, 2);\n        ivec2 param_46 = _5415;\n        float param_47 = _5435;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        ivec2 param_48 = _5426 + ivec2(2);\n        ivec2 param_49 = _5415;\n        float param_50 = _5435;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        ivec2 param_51 = _5426 + ivec2(-3, 0);\n        ivec2 param_52 = _5415;\n        float param_53 = _5435;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        ivec2 param_54 = _5426 + ivec2(3, 0);\n        ivec2 param_55 = _5415;\n        float param_56 = _5435;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        ivec2 param_57 = _5426 + ivec2(0, -3);\n        ivec2 param_58 = _5415;\n        float param_59 = _5435;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        ivec2 param_60 = _5426 + ivec2(0, 3);\n        ivec2 param_61 = _5415;\n        float param_62 = _5435;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return vec3(0.0);\n    }\n    int _5649 = _5415.x;\n    return (diffuse_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(2 * _5649, 0), 0).xyz) + (spec_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(_5649, 0), 0).yzw);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6948 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6951 = _6948.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6951 * _6951, exp2((-9.27999973297119140625) * ndv)) * _6951) + _6948.y)) + _6948.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6383 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6390 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6397 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6403 = dot(bx.xyz, d);\n    float _6407 = dot(by.xyz, d);\n    float _6411 = dot(bz.xyz, d);\n    float _6417;\n    if (_6403 > 9.9999999747524270787835121154785e-07)\n    {\n        _6417 = (1.0 - _6383) / _6403;\n    }\n    else\n    {\n        float _6431;\n        if (_6403 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6431 = ((-1.0) - _6383) / _6403;\n        }\n        else\n        {\n            _6431 = 1000000015047466219876688855040.0;\n        }\n        _6417 = _6431;\n    }\n    float tx = _6417;\n    float _6448;\n    if (_6407 > 9.9999999747524270787835121154785e-07)\n    {\n        _6448 = (1.0 - _6390) / _6407;\n    }\n    else\n    {\n        float _6461;\n        if (_6407 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6461 = ((-1.0) - _6390) / _6407;\n        }\n        else\n        {\n            _6461 = 1000000015047466219876688855040.0;\n        }\n        _6448 = _6461;\n    }\n    float ty = _6448;\n    float _6477;\n    if (_6411 > 9.9999999747524270787835121154785e-07)\n    {\n        _6477 = (1.0 - _6397) / _6411;\n    }\n    else\n    {\n        float _6490;\n        if (_6411 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6490 = ((-1.0) - _6397) / _6411;\n        }\n        else\n        {\n            _6490 = 1000000015047466219876688855040.0;\n        }\n        _6477 = _6490;\n    }\n    float _6502 = tx;\n    float _6505 = (_6502 > 0.0) ? _6502 : 1000000015047466219876688855040.0;\n    tx = _6505;\n    float _6506 = ty;\n    float _6509 = (_6506 > 0.0) ? _6506 : 1000000015047466219876688855040.0;\n    ty = _6509;\n    float _6519 = min(_6505, min(_6509, (_6477 > 0.0) ? _6477 : 1000000015047466219876688855040.0));\n    if (_6519 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6535 = (fa_world_pos + (d * _6519)) - posw.xyz;\n    vec3 _6540;\n    if (dot(_6535, _6535) > 1.0000000133514319600180897396058e-10)\n    {\n        _6540 = normalize(_6535);\n    }\n    else\n    {\n        _6540 = d;\n    }\n    return _6540;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _6216;\n    if (lv == 0)\n    {\n        _6216 = 0.0;\n    }\n    else\n    {\n        _6216 = res + 2.0;\n    }\n    float _6226;\n    if (lv == 0)\n    {\n        _6226 = 0.0;\n    }\n    else\n    {\n        _6226 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_6216, _6226)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _6272;\n    if (res > 64.5)\n    {\n        _6272 = 5.0;\n    }\n    else\n    {\n        _6272 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6287 = clamp(rough, 0.0, 1.0) * (_6272 - 1.0);\n    int _6294 = int(min(floor(_6287), _6272 - 2.0));\n    float _6299 = _6287 - float(_6294);\n    vec3 param = d;\n    vec2 _6303 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6294;\n    vec2 param_4 = _6303;\n    vec3 _6313 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6299 < 0.00200000009499490261077880859375)\n    {\n        return _6313;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6294 + 1;\n    vec2 param_8 = _6303;\n    return mix(_6313, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_6299));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6566 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6570 = _6566 > 0.0005000000237487256526947021484375;\n    bool _6576;\n    if (_6570)\n    {\n        _6576 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6576 = _6570;\n    }\n    if (_6576)\n    {\n        float _6582 = rough * rough;\n        float _6611 = 0.60000002384185791015625 * _6582;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6582)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6611, 0.0500000007450580596923828125 + _6611, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6582 * 0.60000002384185791015625)) * _6566;\n    }\n    vec4 _6675;\n    vec4 _6696;\n    vec4 _6710;\n    vec4 _6724;\n    vec4 _6738;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6566;\n        bool _6665;\n        if (_6570)\n        {\n            _6665 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6665 = _6570;\n        }\n        bool run = _6665;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6675 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6675 = fa_mesh_fs_params[47];\n            }\n            origin = _6675.xy;\n            res = _6675.z;\n            wgt = _6675.w;\n            run = _6675.w > 0.0;\n            if (t == 1)\n            {\n                _6696 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6696 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6710 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6710 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6724 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6724 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6738 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6738 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6696;\n                vec4 param_2 = _6710;\n                vec4 param_3 = _6724;\n                vec4 param_4 = _6738;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _7503 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7503, _7503) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_7503), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7531;\n            if (L.aniso >= 0.0)\n            {\n                _7531 = L.b;\n            }\n            else\n            {\n                _7531 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7531, v), _7531), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7562 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7562.x) + (vec3(L.f90) * _7562.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7632 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7632.x) + _7632.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(vec3 n, float roughness)\n{\n    float _14161 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_14161 > 0.0))\n    {\n        return 1.0;\n    }\n    vec3 param = n;\n    return mix(1.0, clamp((dot(fa_pv_light, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / max(dot(fa_ambient_light(param), vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _14161);\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _8499 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _8503 = fa_xm_origin(param_1);\n    vec2 _8509 = (uv * _8499) - vec2(0.5);\n    vec2 _8512 = fract(_8509);\n    vec2 _8515 = floor(_8509);\n    vec2 param_2 = _8499;\n    vec2 param_3 = _8503;\n    vec2 param_4 = _8515;\n    vec2 param_5 = _8499;\n    vec2 param_6 = _8503;\n    vec2 param_7 = _8515 + vec2(1.0, 0.0);\n    vec2 param_8 = _8499;\n    vec2 param_9 = _8503;\n    vec2 param_10 = _8515 + vec2(0.0, 1.0);\n    vec2 param_11 = _8499;\n    vec2 param_12 = _8503;\n    vec2 param_13 = _8515 + vec2(1.0);\n    vec3 _8557 = vec3(_8512.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8557), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8557), vec3(_8512.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8576 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8580 = clamp(lod, 0.0, _8576);\n    int _8584 = int(floor(_8580));\n    int param = _8584;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8594 = float(_8584);\n    float _8595 = _8580 - _8594;\n    bool _8597 = _8595 > 0.001000000047497451305389404296875;\n    bool _8604;\n    if (_8597)\n    {\n        _8604 = _8594 < _8576;\n    }\n    else\n    {\n        _8604 = _8597;\n    }\n    if (_8604)\n    {\n        int param_2 = _8584 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8595));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8630 = fa_env_brdf(param, param_1);\n    vec3 _8654 = ((vec3(1.0) - clamp((f0 * _8630.x) + (vec3(f90) * _8630.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8654;\n    float _8660 = max(s.thickness, 0.0);\n    bool _8665 = _8660 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8665)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8660);\n    }\n    bool _8690 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8696;\n    if (_8690)\n    {\n        _8696 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8696 = _8690;\n    }\n    bool _8703;\n    if (!_8696)\n    {\n        _8703 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8703 = _8696;\n    }\n    if (_8703)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8718 = vec4(fa_world_pos, 1.0);\n    float _8723 = dot(fa_mesh_fs_params[28], _8718);\n    vec2 uv0 = vec2(0.5);\n    if (_8723 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8741 = vec2(dot(fa_mesh_fs_params[26], _8718), dot(fa_mesh_fs_params[27], _8718)) / vec2(_8723);\n        float _8749;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8749 = (_8741.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8749 = 0.5 - (_8741.y * 0.5);\n        }\n        uv0 = vec2((_8741.x * 0.5) + 0.5, _8749);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8770 = fa_xm_size(param_2);\n        vec2 _8778 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8770);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8778), 0).w > 0.5)\n        {\n            int _8798 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8820 = abs(dx) > _8798;\n                    bool _8828;\n                    if (!_8820)\n                    {\n                        _8828 = abs(dy) > _8798;\n                    }\n                    else\n                    {\n                        _8828 = _8820;\n                    }\n                    if (_8828)\n                    {\n                        continue;\n                    }\n                    vec4 _8849 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8778 + vec2(float(dx), float(dy)), vec2(0.0), _8770 - vec2(1.0))), 0);\n                    if (_8849.w > 0.5)\n                    {\n                        acc += _8849.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8654 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8665)\n    {\n        vec4 _8897 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8660), 1.0);\n        float _8902 = dot(fa_mesh_fs_params[28], _8897);\n        uv = vec2(0.5);\n        if (_8902 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8919 = vec2(dot(fa_mesh_fs_params[26], _8897), dot(fa_mesh_fs_params[27], _8897)) / vec2(_8902);\n            float _8927;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8927 = (_8919.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8927 = 0.5 - (_8919.y * 0.5);\n            }\n            uv = vec2((_8919.x * 0.5) + 0.5, _8927);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4943 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4946;\n            if (_4943 == 0)\n            {\n                _4946 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4954;\n                if (_4943 == 1)\n                {\n                    _4954 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4962;\n                    if (_4943 == 2)\n                    {\n                        _4962 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4970;\n                        if (_4943 == 3)\n                        {\n                            _4970 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4980 = bvec3(_4943 == 4);\n                            _4970 = vec3(_4980.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4980.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4980.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4962 = _4970;\n                    }\n                    _4954 = _4962;\n                }\n                _4946 = _4954;\n            }\n            paint = mix(_4946, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _5002 = int(fa_shadows[25].x + 0.5);\n    float _5012 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint_1 = vec3(0.3499999940395355224609375);\n    bool _5015 = _5002 > 0;\n    bool _5024;\n    if (_5015)\n    {\n        int param = _5002 - 1;\n        _5024 = _5012 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5024 = _5015;\n    }\n    if (_5024)\n    {\n        tint_1 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5028 = _5002 > 1;\n        bool _5035;\n        if (_5028)\n        {\n            _5035 = _5012 > fa_shadows[24].x;\n        }\n        else\n        {\n            _5035 = _5028;\n        }\n        if (_5035)\n        {\n            tint_1 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5039 = _5002 > 2;\n        bool _5046;\n        if (_5039)\n        {\n            _5046 = _5012 > fa_shadows[24].y;\n        }\n        else\n        {\n            _5046 = _5039;\n        }\n        if (_5046)\n        {\n            tint_1 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5050 = _5002 > 3;\n        bool _5057;\n        if (_5050)\n        {\n            _5057 = _5012 > fa_shadows[24].z;\n        }\n        else\n        {\n            _5057 = _5050;\n        }\n        if (_5057)\n        {\n            tint_1 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint_1, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _14213 = int(fa_pv_info.x + 0.5);\n    vec3 _14217;\n    if (_14213 == 0)\n    {\n        _14217 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _14224;\n        if (_14213 == 1)\n        {\n            _14224 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _14234 = bvec3(_14213 == 2);\n            _14224 = vec3(_14234.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _14234.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _14234.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _14217 = _14224;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _14217 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _10759 = ivec2(frag) & ivec2(3);\n    int _10762 = _10759.x;\n    int _10765 = _10759.y;\n    int _10766 = _10765 & 1;\n    int _10779 = _10765 >> 1;\n    return (float((4 * ((2 * ((_10762 & 1) ^ _10766)) + _10766)) + ((2 * ((_10762 >> 1) ^ _10779)) + _10779)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _10802 = fa_mesh_fs_params[55].z > 0.5;\n    if (_10802)\n    {\n        vec3 param = c;\n        vec3 _10807 = fa_linear_to_srgb(param);\n        c = _10807;\n    }\n    float _10812 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _10817;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _10827;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _10827 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _10827 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_10827, 0.0);\n        _10817 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10817 = 0.5;\n    }\n    c = floor((c * _10812) + vec3(_10817)) / vec3(_10812);\n    if (_10802)\n    {\n        vec3 param_2 = c;\n        vec3 _10857 = fa_srgb_to_linear(param_2);\n        c = _10857;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _15426 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _15426 = -_15426;\n    }\n    vec2 param = fa_uv;\n    vec2 _14466 = fa_retro_uv(param);\n    bool _14473 = fa_mesh_fs_params[71].x > 0.0;\n    bool _14481;\n    if (_14473)\n    {\n        _14481 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _14481 = _14473;\n    }\n    vec4 _14482;\n    if (_14481)\n    {\n        _14482 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _14482 = fa_mesh_fs_params[0];\n    }\n    vec3 _14494 = normalize(_14482.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _15426, fa_world_tangent, _14466, fa_vertex_color, _14494, gl_FrontFacing);\n    Surface _14502 = fa_standard_surface(param_2);\n    vec3 _15457 = _14502.albedo;\n    float _15458 = _14502.alpha;\n    vec3 _15459 = _14502.normal;\n    float _15460 = _14502.metallic;\n    float _15461 = _14502.roughness;\n    float _15462 = _14502.occlusion;\n    vec3 _15463 = _14502.emission;\n    float _15464 = _14502.clearcoat;\n    float _15465 = _14502.clearcoat_roughness;\n    vec3 _15466 = _14502.sheen_color;\n    float _15467 = _14502.sheen_roughness;\n    float _15468 = _14502.anisotropy;\n    float _15469 = _14502.anisotropy_rotation;\n    float _15470 = _14502.specular;\n    float _15471 = _14502.ior;\n    vec3 _15472 = _14502.specular_color;\n    float _15473 = _14502.transmission;\n    float _15474 = _14502.thickness;\n    vec3 _15475 = _14502.attenuation_color;\n    float _15476 = _14502.attenuation_distance;\n    float _15477 = _14502.hair;\n    float _15478 = _14502.hair_shift;\n    float _15479 = _14502.hair_secondary_shift;\n    vec3 _15480 = _14502.hair_secondary_color;\n    float _15481 = _14502.hair_wrap;\n    vec2 _15482 = _14502.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _15426, fa_world_tangent, _14466, fa_vertex_color, _14494, gl_FrontFacing);\n    Surface param_4 = _14502;\n    surface(param_3, param_4);\n    _15457 = param_4.albedo;\n    _15458 = param_4.alpha;\n    _15459 = param_4.normal;\n    _15460 = param_4.metallic;\n    _15461 = param_4.roughness;\n    _15462 = param_4.occlusion;\n    _15463 = param_4.emission;\n    _15464 = param_4.clearcoat;\n    _15465 = param_4.clearcoat_roughness;\n    _15466 = param_4.sheen_color;\n    _15467 = param_4.sheen_roughness;\n    _15468 = param_4.anisotropy;\n    _15469 = param_4.anisotropy_rotation;\n    _15470 = param_4.specular;\n    _15471 = param_4.ior;\n    _15472 = param_4.specular_color;\n    _15473 = param_4.transmission;\n    _15474 = param_4.thickness;\n    _15475 = param_4.attenuation_color;\n    _15476 = param_4.attenuation_distance;\n    _15477 = param_4.hair;\n    _15478 = param_4.hair_shift;\n    _15479 = param_4.hair_secondary_shift;\n    _15480 = param_4.hair_secondary_color;\n    _15481 = param_4.hair_wrap;\n    _15482 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _15426;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _15457 = param_7;\n    _15459 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_15457, _15458, _15459, _15460, _15461, _15462, _15463, _15464, _15465, _15466, _15467, _15468, _15469, _15470, _15471, _15472, _15473, _15474, _15475, _15476, _15477, _15478, _15479, _15480, _15481, _15482);\n        vec3 param_10 = _15426;\n        fa_apply_weather(param_9, param_10);\n        _15457 = param_9.albedo;\n        _15458 = param_9.alpha;\n        _15459 = param_9.normal;\n        _15460 = param_9.metallic;\n        _15461 = param_9.roughness;\n        _15462 = param_9.occlusion;\n        _15463 = param_9.emission;\n        _15464 = param_9.clearcoat;\n        _15465 = param_9.clearcoat_roughness;\n        _15466 = param_9.sheen_color;\n        _15467 = param_9.sheen_roughness;\n        _15468 = param_9.anisotropy;\n        _15469 = param_9.anisotropy_rotation;\n        _15470 = param_9.specular;\n        _15471 = param_9.ior;\n        _15472 = param_9.specular_color;\n        _15473 = param_9.transmission;\n        _15474 = param_9.thickness;\n        _15475 = param_9.attenuation_color;\n        _15476 = param_9.attenuation_distance;\n        _15477 = param_9.hair;\n        _15478 = param_9.hair_shift;\n        _15479 = param_9.hair_secondary_shift;\n        _15480 = param_9.hair_secondary_color;\n        _15481 = param_9.hair_wrap;\n        _15482 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _15457;\n    }\n    else\n    {\n        vec3 _14554 = normalize(_15459);\n        bool _14560 = fa_mesh_fs_params[54].y > 0.5;\n        bool _14566;\n        if (_14560)\n        {\n            _14566 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _14566 = _14560;\n        }\n        if (_14566)\n        {\n            vec3 param_11 = _14554;\n            vec3 param_12 = _14494;\n            fa_pv_apply(param_11, param_12);\n        }\n        float _14577 = clamp(_15460, 0.0, 1.0);\n        float _14581 = clamp(_15461, 0.0500000007450580596923828125, 1.0);\n        float _14585 = _14581 * _14581;\n        float _14589 = _14585 * _14585;\n        float _14594 = max(dot(_14554, _14494), 9.9999997473787516355514526367188e-05);\n        float _14600 = 1.0 - _14577;\n        float _14601 = clamp(_15473, 0.0, 1.0) * _14600;\n        vec3 _14610 = (_15457 * _14600) * (1.0 - _14601);\n        vec3 _14617 = mix(vec3(0.039999999105930328369140625), _15457, vec3(_14577));\n        vec3 f0 = _14617;\n        SurfaceInput param_13 = SurfaceInput(fa_world_pos, _15426, fa_world_tangent, _14466, fa_vertex_color, _14494, gl_FrontFacing);\n        Surface param_14 = Surface(_15457, _15458, _15459, _15460, _15461, _15462, _15463, _15464, _15465, _15466, _15467, _15468, _15469, _15470, _15471, _15472, _15473, _15474, _15475, _15476, _15477, _15478, _15479, _15480, _15481, _15482);\n        vec3 param_15 = _14554;\n        vec3 param_16 = _14494;\n        float param_17 = _14577;\n        float param_18 = _14581;\n        vec3 param_19 = _14617;\n        FaLayers _14633 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        vec3 param_20 = _14554;\n        vec3 lit = (fa_indirect_diffuse(param_20) * _14610) * _15462;\n        if (_14633.on)\n        {\n            lit *= _14633.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (fa_mesh_fs_params[53].z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        vec3 _14731;\n        float _14802;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_21 = ln;\n            int _14674 = fa_cl_light(param_21);\n            int param_22 = _14674;\n            if (fa_baked_keep(param_22) <= 0.0)\n            {\n                continue;\n            }\n            bool _14688 = (fa_mesh_fs_params[53].z > 0.5) && (ln >= fa_cl_ndir);\n            bool _14695;\n            if (_14688)\n            {\n                int param_23 = _14674;\n                _14695 = !fa_light_looped(param_23);\n            }\n            else\n            {\n                _14695 = _14688;\n            }\n            if (_14695)\n            {\n                continue;\n            }\n            vec3 sgn = _15426;\n            bool _14704 = fa_mesh_fs_params[59].x > 0.0;\n            bool _14711;\n            if (_14704)\n            {\n                int param_24 = _14674;\n                _14711 = fa_light_type(param_24) < 2.5;\n            }\n            else\n            {\n                _14711 = _14704;\n            }\n            if (_14711)\n            {\n                int param_25 = _14674;\n                vec3 param_26 = fa_world_pos;\n                vec3 param_27 = _15426;\n                sgn = fa_leaf_shadow_normal(param_25, param_26, param_27);\n            }\n            bool _14730;\n            if (_14633.on)\n            {\n                _14730 = _14633.coat > 0.0;\n            }\n            else\n            {\n                _14730 = _14633.on;\n            }\n            if (_14730)\n            {\n                _14731 = _14633.nc;\n            }\n            else\n            {\n                _14731 = _14554;\n            }\n            bool _14751;\n            if (!_14704)\n            {\n                _14751 = _14633.on && _14633.hair_on;\n            }\n            else\n            {\n                _14751 = _14704;\n            }\n            int param_28 = _14674;\n            vec3 param_29 = fa_world_pos;\n            vec3 param_30 = sgn;\n            vec3 param_31 = _14554;\n            vec3 param_32 = _14731;\n            bool param_33 = _14751;\n            LightSample _14766 = fa_light_shadowed(param_28, param_29, param_30, param_31, param_32, param_33);\n            float _14773 = dot(_14554, _14766.direction);\n            float _14774 = max(_14773, 0.0);\n            float _14780 = _14766.attenuation * _14766.shadow;\n            vec3 _14785 = normalize(_14766.direction + _14494);\n            float _14790 = max(dot(_14554, _14785), 0.0);\n            float _14795 = max(dot(_14494, _14785), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_14633.on)\n                {\n                    _14802 = _14633.f90;\n                }\n                else\n                {\n                    _14802 = 1.0;\n                }\n                int param_34 = _14674;\n                vec3 param_35 = fa_world_pos;\n                vec3 param_36 = _14554;\n                vec3 param_37 = _14494;\n                vec3 param_38 = _14610;\n                vec3 param_39 = f0;\n                float param_40 = _14802;\n                float param_41 = _14581;\n                float param_42 = _14594;\n                float param_43 = _14780;\n                vec3 area = fa_area_shade(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43);\n                if (_14633.on)\n                {\n                    FaLayers param_44 = _14633;\n                    vec3 param_45 = area;\n                    int param_46 = _14674;\n                    vec3 param_47 = _14554;\n                    vec3 param_48 = _14494;\n                    vec3 param_49 = _14766.direction;\n                    float param_50 = _14594;\n                    float param_51 = _14780;\n                    area = fa_area_layers(param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_14633.on)\n                {\n                    FaLayers param_52 = _14633;\n                    vec3 param_53 = _14610;\n                    vec3 param_54 = f0;\n                    vec3 param_55 = _14554;\n                    vec3 param_56 = _14494;\n                    vec3 param_57 = _14766.direction;\n                    vec3 param_58 = _14785;\n                    float param_59 = _14774;\n                    float param_60 = _14594;\n                    float param_61 = _14790;\n                    float param_62 = _14795;\n                    float param_63 = _14585;\n                    float param_64 = _14589;\n                    int param_65 = _14674;\n                    lit += (fa_layers_light(param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64) * ((fa_light_rgb(param_65) * fa_light_tint) * _14780));\n                }\n                else\n                {\n                    float _14906 = ((_14790 * _14790) * (_14589 - 1.0)) + 1.0;\n                    int param_66 = _14674;\n                    lit += (((_14610 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _14795, 5.0))) * (((_14589 / ((3.1415927410125732421875 * _14906) * _14906)) * (0.5 / max(mix((2.0 * _14774) * _14594, _14774 + _14594, _14585), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _14774))) * (fa_light_rgb(param_66) * fa_light_tint)) * (_14774 * _14780));\n                }\n            }\n            if (_14704 && (!fa_light_is_area))\n            {\n                float _14974 = clamp(-_14773, 0.0, 1.0);\n                if (_14974 > 0.0)\n                {\n                    int param_67 = _14674;\n                    lit += (((_14610 * fa_mesh_fs_params[60].xyz) * (fa_light_rgb(param_67) * fa_light_tint)) * (((_14780 * _14974) * pow(clamp(dot(_14494, -_14766.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[59].y)) * fa_mesh_fs_params[59].x));\n                }\n            }\n        }\n        if (fa_mesh_fs_params[53].z > 0.5)\n        {\n            vec3 param_68 = fa_world_pos;\n            vec3 param_69 = _14610;\n            vec3 param_70 = max(f0, vec3(0.039999999105930328369140625));\n            vec3 _15026 = fa_rt_many(param_68, param_69, param_70);\n            lit += _15026;\n        }\n        FaLayers param_71 = _14633;\n        vec3 param_72 = _14554;\n        vec3 param_73 = _14494;\n        vec3 param_74 = f0;\n        float param_75 = _14581;\n        float param_76 = _15462;\n        vec3 param_77 = _14554;\n        float param_78 = _14581;\n        lit += (fa_layers_ibl(param_71, param_72, param_73, param_74, param_75, param_76) * fa_pv_reflect(param_77, param_78));\n        if (_14601 > 0.0)\n        {\n            float _15057;\n            if (_14633.on)\n            {\n                _15057 = _14633.f90;\n            }\n            else\n            {\n                _15057 = 1.0;\n            }\n            float _15065;\n            if (_14633.on)\n            {\n                _15065 = _14633.base_scale;\n            }\n            else\n            {\n                _15065 = 1.0;\n            }\n            Surface param_79 = Surface(_15457, _15458, _15459, _15460, _15461, _15462, _15463, _15464, _15465, _15466, _15467, _15468, _15469, _15470, _15471, _15472, _15473, _15474, _15475, _15476, _15477, _15478, _15479, _15480, _15481, _15482);\n            vec3 param_80 = _14554;\n            vec3 param_81 = _14494;\n            float param_82 = _14581;\n            vec3 param_83 = f0;\n            float param_84 = _15057;\n            float param_85 = _15065;\n            float param_86 = _14601;\n            float param_87 = fa_tr_blend;\n            vec3 _15089 = fa_transmitted(param_79, param_80, param_81, param_82, param_83, param_84, param_85, param_86, param_87);\n            fa_tr_blend = param_87;\n            lit += _15089;\n        }\n        result = lit;\n    }\n    vec3 _15096 = result;\n    vec3 _15097 = _15096 + _15463;\n    result = _15097;\n    vec3 param_88 = _15097;\n    vec3 param_89 = fa_world_pos;\n    vec3 _15103 = fa_shadow_debug(param_88, param_89);\n    result = _15103;\n    vec3 param_90 = _15103;\n    result = fa_pv_debug(param_90);\n    bool _15109 = fa_mesh_fs_params[7].w > 0.0;\n    bool _15116;\n    if (!_15109)\n    {\n        _15116 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _15116 = _15109;\n    }\n    if (_15116)\n    {\n        bool _15132;\n        if (_14473)\n        {\n            _15132 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _15132 = _14473;\n        }\n        vec4 _15133;\n        if (_15132)\n        {\n            _15133 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _15133 = fa_mesh_fs_params[0];\n        }\n        vec3 _15143 = fa_world_pos - _15133.xyz;\n        float _15149 = dot(_15143, fa_mesh_fs_params[9].xyz);\n        bool _15153 = fa_mesh_fs_params[9].w > 0.5;\n        float _15154;\n        if (_15153)\n        {\n            _15154 = _15149;\n        }\n        else\n        {\n            _15154 = length(_15143);\n        }\n        float _15166 = _15154 - fa_mesh_fs_params[8].x;\n        if (_15166 > 0.0)\n        {\n            float _15175 = fa_mesh_fs_params[7].w * _15166;\n            float tau = _15175 * _15175;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _15191;\n                if (_15153)\n                {\n                    _15191 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _15149);\n                }\n                else\n                {\n                    bool _15211;\n                    if (_14473)\n                    {\n                        _15211 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _15211 = _14473;\n                    }\n                    vec4 _15212;\n                    if (_15211)\n                    {\n                        _15212 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _15212 = fa_mesh_fs_params[0];\n                    }\n                    _15191 = _15212.y;\n                }\n                float _15231 = mix(_15191, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _15154, 0.0, 1.0));\n                float _15235 = fa_world_pos.y - _15231;\n                float _15240 = _15231 - fa_mesh_fs_params[8].z;\n                float _15245 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _15248 = _15240 <= 0.0;\n                bool _15249 = !_15248;\n                bool _15255;\n                if (_15249)\n                {\n                    _15255 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15255 = _15248;\n                }\n                float _15256;\n                if (_15255)\n                {\n                    _15256 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _15256 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _15240, 80.0));\n                }\n                bool _15283;\n                if (_15249)\n                {\n                    _15283 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15283 = _15248;\n                }\n                float _15284;\n                if (_15283)\n                {\n                    _15284 = fa_mesh_fs_params[8].y * _15240;\n                }\n                else\n                {\n                    _15284 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _15240, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _15309 = _15245 <= 0.0;\n                bool _15316;\n                if (!_15309)\n                {\n                    _15316 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15316 = _15309;\n                }\n                float _15317;\n                if (_15316)\n                {\n                    _15317 = fa_mesh_fs_params[8].y * _15245;\n                }\n                else\n                {\n                    _15317 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _15245, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _15344;\n                if (abs(_15235) < 0.001000000047497451305389404296875)\n                {\n                    _15344 = _15256;\n                }\n                else\n                {\n                    _15344 = (_15317 - _15284) / _15235;\n                }\n                tau += (_15166 * max(_15344, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_15154 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _15397 = 1.0 - fa_tr_blend;\n        result /= vec3(_15397);\n        _15458 *= _15397;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_91 = result;\n        vec3 _15414 = fa_retro_depth(param_91);\n        result = _15414;\n    }\n    fa_frag_color = vec4(result, _15458);\n}\n\n",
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
            "inst_name": "_964",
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
            "inst_name": "_2660",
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
            "inst_name": "_10289",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_964",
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
            "inst_name": "_2660",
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
            "inst_name": "_10289",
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
            "inst_name": "_964",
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
            "inst_name": "_2660",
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
            "inst_name": "_10289",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_964",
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
            "inst_name": "_2660",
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
            "inst_name": "_10289",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_material[1];\nuniform vec4 fa_mesh_fs_params[72];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 8) in vec3 fa_pre_r0;\nlayout(location = 9) in vec3 fa_pre_r1;\nlayout(location = 10) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 7) in float fa_pre_depth;\nlayout(location = 11) in vec3 fa_vel_cur;\nlayout(location = 12) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _696;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _696 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _696 = uv;\n    }\n    return _696;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _228;\n    if (info.x < 0.0)\n    {\n        _228 = (-1.0) - info.x;\n    }\n    else\n    {\n        _228 = info.x;\n    }\n    int _240 = int(_228);\n    int param = _240 + (level >> 1);\n    vec4 _247 = fa_vt_texel(param);\n    vec2 _252;\n    if ((level & 1) == 0)\n    {\n        _252 = _247.xy;\n    }\n    else\n    {\n        _252 = _247.zw;\n    }\n    vec2 _271 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _274 = fract(uv);\n    vec2 _289 = min(floor((_274 * _271) * vec2(0.0078125)), ceil(_271 * vec2(0.0078125)) - vec2(1.0));\n    int _305 = (int(_252.x) + (int(_289.y) * int(_252.y))) + int(_289.x);\n    int param_1 = (_240 + 8) + (_305 >> 2);\n    vec4 _314 = fa_vt_texel(param_1);\n    int _318 = _305 & 3;\n    float _322;\n    if (_318 == 0)\n    {\n        _322 = _314.x;\n    }\n    else\n    {\n        float _330;\n        if (_318 == 1)\n        {\n            _330 = _314.y;\n        }\n        else\n        {\n            float _338;\n            if (_318 == 2)\n            {\n                _338 = _314.z;\n            }\n            else\n            {\n                _338 = _314.w;\n            }\n            _330 = _338;\n        }\n        _322 = _330;\n    }\n    float _352 = max(_322 - 1.0, 0.0);\n    float _357 = floor(_352 * 0.000244140625);\n    float _362 = _352 - (_357 * 4096.0);\n    float _367 = floor(_362 * 0.015625);\n    vec2 _383 = max(floor(info.yz * exp2(-_357)), vec2(1.0));\n    return vec4((((vec2(_362 - (_367 * 64.0), _367) * 136.0) + vec2(4.0)) + clamp((_274 * _383) - (min(floor(_289 * exp2(float(level) - _357)), ceil(_383 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _383 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _440 = dx * info.yz;\n    vec2 _445 = dy * info.yz;\n    float _449 = dot(_440, _440);\n    float _453 = dot(_445, _445);\n    float _475 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _486 = clamp((0.5 * log2(max(max(min(_449, _453), max(_449, _453) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _475);\n    float _489 = floor(_486);\n    weight = _486 - _489;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_489);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_489 + 1.0, _475));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _516 = dx * tap.zw;\n    vec2 _521 = dy * tap.zw;\n    float _529 = max(length(_516), length(_521)) * side;\n    float _533;\n    if (_529 > 4.0)\n    {\n        _533 = 4.0 / _529;\n    }\n    else\n    {\n        _533 = 1.0;\n    }\n    return vec4(_516 * _533, _521 * _533);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _575 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _581 = min(_575, vec2(128.0) - _575);\n    vec3 _596 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _606 = bvec3(min(_581.x, _581.y) < 2.0);\n    return vec4(vec3(_606.x ? vec3(0.0).x : _596.x, _606.y ? vec3(0.0).y : _596.y, _606.z ? vec3(0.0).z : _596.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _673 = fa_linear_to_srgb(param);\n        c = _673;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _681 = fa_srgb_to_linear(param_1);\n            c = _681;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _114;\n    if (i.front_facing)\n    {\n        _114 = i.world_normal;\n    }\n    else\n    {\n        _114 = -i.world_normal;\n    }\n    vec3 _138 = normalize(i.world_tangent.xyz - (_114 * dot(_114, i.world_tangent.xyz)));\n    vec3 _166 = normalize(((_138 * m.x) + ((cross(_114, _138) * i.world_tangent.w) * m.y)) + (_114 * m.z));\n    vec3 _169;\n    if (i.front_facing)\n    {\n        _169 = _166;\n    }\n    else\n    {\n        _169 = -_166;\n    }\n    return _169;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _722 = dFdx(i.uv);\n    vec2 _726 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _722;\n        vec2 param_3 = _726;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _722;\n        vec2 param_9 = _726;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _768 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _722;\n        vec2 param_13 = _726;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _779 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _768.xy, _768.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _779.xy, _779.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _838 = fa_tex_fix(param_21, param_22);\n    vec4 _1940 = base_t;\n    _1940.x = _838.x;\n    _1940.y = _838.y;\n    _1940.z = _838.z;\n    base_t = _1940;\n    vec4 _853 = (_1940 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1872 = i.world_normal;\n    vec2 _1895 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _875 = dFdx(i.uv);\n        vec2 _879 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _875;\n            vec2 param_26 = _879;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _875;\n            vec2 param_32 = _879;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _918 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _875;\n            vec2 param_36 = _879;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _929 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _918.xy, _918.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _929.xy, _929.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _988 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_988 * 2.0) - vec3(1.0);\n        bool _995 = fa_mesh_fs_params[58].w > 0.5;\n        bool _1002;\n        if (_995)\n        {\n            _1002 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _1002 = _995;\n        }\n        if (_1002)\n        {\n            _1895 = m.xy;\n        }\n        else\n        {\n            vec3 _1011 = m;\n            vec2 _1013 = _1011.xy * fa_mesh_fs_params[6].x;\n            vec3 _1949 = _1011;\n            _1949.x = _1013.x;\n            _1949.y = _1013.y;\n            m = _1949;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1949;\n            _1872 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _1027 = dFdx(i.uv);\n    vec2 _1031 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _1027;\n        vec2 param_51 = _1031;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _1027;\n        vec2 param_57 = _1031;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1070 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _1027;\n        vec2 param_61 = _1031;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1081 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1070.xy, _1070.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1081.xy, _1081.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1139 = fa_tex_fix(param_69, param_70);\n    vec4 _1953 = mrt;\n    _1953.x = _1139.x;\n    _1953.y = _1139.y;\n    _1953.z = _1139.z;\n    mrt = _1953;\n    vec2 _1165 = dFdx(i.uv);\n    vec2 _1169 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1165;\n        vec2 param_74 = _1169;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1165;\n        vec2 param_80 = _1169;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1208 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1165;\n        vec2 param_84 = _1169;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1219 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1208.xy, _1208.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1219.xy, _1219.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1279 = fa_tex_fix(param_92, param_93);\n    vec2 _1291 = dFdx(i.uv);\n    vec2 _1295 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1291;\n        vec2 param_97 = _1295;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1291;\n        vec2 param_103 = _1295;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1334 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1291;\n        vec2 param_107 = _1295;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1345 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1334.xy, _1334.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1345.xy, _1345.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1409 = fa_tex_fix(param_115, param_116);\n    float _1877 = fa_mesh_fs_params[20].x;\n    float _1878 = fa_mesh_fs_params[20].y;\n    float _1881 = fa_mesh_fs_params[20].z;\n    float _1880 = fa_mesh_fs_params[21].w;\n    float _1883 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1877 *= _1279.y;\n            _1878 *= _1279.z;\n            _1880 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1881 *= mrt.x;\n            _1883 *= mrt.w;\n        }\n    }\n    return Surface(_853.xyz, _853.w, _1872, clamp(fa_mesh_fs_params[5].x * _1139.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1139.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1279.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1409), _1877, _1878, fa_mesh_fs_params[21].xyz, _1880, _1881, fa_mesh_fs_params[20].w, _1883, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1895);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1743 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1743 = -_1743;\n    }\n    vec2 param = fa_uv;\n    vec2 _1577 = fa_retro_uv(param);\n    bool _1585 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1593;\n    if (_1585)\n    {\n        _1593 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1593 = _1585;\n    }\n    vec4 _1594;\n    if (_1593)\n    {\n        _1594 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1594 = fa_mesh_fs_params[0];\n    }\n    vec3 _1607 = normalize(_1594.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1743, fa_world_tangent, _1577, fa_vertex_color, _1607, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1743, fa_world_tangent, _1577, fa_vertex_color, _1607, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1622 = normalize(param_3.normal);\n    vec3 _1637 = normalize(vec3(dot(fa_pre_r0, _1622), dot(fa_pre_r1, _1622), dot(fa_pre_r2, _1622)));\n    float _1649 = _1637.z;\n    vec2 e = _1637.xy / vec2((abs(_1637.x) + abs(_1637.y)) + abs(_1649));\n    if (_1649 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1692 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1699;\n    if (_1692)\n    {\n        _1699 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1699 = _1692;\n    }\n    if (_1699)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
