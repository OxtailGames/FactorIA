{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "1ed2972b9098bc2793666fb23bd3f888310f1fddea3e7d367ad8ec2817c16370",
  "slang": "glsl430",
  "params": [
    "lift"
  ],
  "textures": [
    "height"
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nlayout(binding = 0) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _144 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_144 >> 16) & 255), float((_144 >> 8) & 255), float(_144 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _218 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _218) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_218 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _71 = fa_mesh_vs_params[11].x > 0.0;\n    bool _78;\n    if (_71)\n    {\n        _78 = p.w > 0.0;\n    }\n    else\n    {\n        _78 = _71;\n    }\n    if (_78)\n    {\n        vec2 _92 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _93 = p;\n        float _96 = p.w;\n        float _107 = p.w;\n        vec2 _108 = (floor(((_93.xy / vec2(_96)) * _92) + vec2(0.5)) / _92) * _107;\n        p.x = _108.x;\n        p.y = _108.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _120;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _120 = uv * p.w;\n    }\n    else\n    {\n        _120 = uv;\n    }\n    return _120;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _306 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _448 = _306.uv;\n    VertexData param_6 = _306;\n    vertex(param_6);\n    _448 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _337 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _337;\n    vec4 param_7 = _337;\n    vec4 _340 = fa_retro_snap(param_7);\n    clip = _340;\n    vec2 param_8 = _448;\n    vec4 param_9 = _340;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _7052[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D height_height_smp;\nlayout(binding = 7) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _10722;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _10722 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10722 = uv;\n    }\n    return _10722;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1916 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1923;\n    if (!_1916)\n    {\n        _1923 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1923 = _1916;\n    }\n    bool _1931;\n    if (!_1923)\n    {\n        _1931 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1931 = _1923;\n    }\n    bool _1938;\n    if (!_1931)\n    {\n        _1938 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1938 = _1931;\n    }\n    bool _1945;\n    if (!_1938)\n    {\n        _1945 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1945 = _1938;\n    }\n    if (_1945)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1955 = vec4(world_pos, 1.0);\n    float _1961 = dot(fa_mesh_fs_params[16], _1955);\n    if (!(_1961 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1983 = vec2(dot(fa_mesh_fs_params[14], _1955), dot(fa_mesh_fs_params[15], _1955)) / vec2(_1961);\n    int _1987 = int(fa_mesh_fs_params[18].x);\n    int _1991 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1991) + clamp(int(floor(((_1983.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1991 - 1)) * _1987)) + clamp(int(floor(((_1983.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1987 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2067 = fa_cluster_texel(param);\n    return ivec2(int(_2067.x), int(_2067.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _9034 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _9037 = fwidth(_9034);\n    bool _9040 = fa_mesh_fs_params[25].y > 0.5;\n    bool _9047;\n    if (!_9040)\n    {\n        _9047 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _9047 = _9040;\n    }\n    if (_9047)\n    {\n        fa_rt_slope = min(1.5 * _9037, 0.100000001490116119384765625 * _9034);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _9062 = fa_cluster_lookup(param);\n    fa_cl_slot = _9062.x;\n    fa_cl_local = _9062.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _10300;\n    if (info.x < 0.0)\n    {\n        _10300 = (-1.0) - info.x;\n    }\n    else\n    {\n        _10300 = info.x;\n    }\n    int _10311 = int(_10300);\n    int param = _10311 + (level >> 1);\n    vec4 _10318 = fa_vt_texel(param);\n    vec2 _10323;\n    if ((level & 1) == 0)\n    {\n        _10323 = _10318.xy;\n    }\n    else\n    {\n        _10323 = _10318.zw;\n    }\n    vec2 _10341 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _10344 = fract(uv);\n    vec2 _10358 = min(floor((_10344 * _10341) * vec2(0.0078125)), ceil(_10341 * vec2(0.0078125)) - vec2(1.0));\n    int _10374 = (int(_10323.x) + (int(_10358.y) * int(_10323.y))) + int(_10358.x);\n    int param_1 = (_10311 + 8) + (_10374 >> 2);\n    vec4 _10382 = fa_vt_texel(param_1);\n    int _10385 = _10374 & 3;\n    float _10389;\n    if (_10385 == 0)\n    {\n        _10389 = _10382.x;\n    }\n    else\n    {\n        float _10397;\n        if (_10385 == 1)\n        {\n            _10397 = _10382.y;\n        }\n        else\n        {\n            float _10405;\n            if (_10385 == 2)\n            {\n                _10405 = _10382.z;\n            }\n            else\n            {\n                _10405 = _10382.w;\n            }\n            _10397 = _10405;\n        }\n        _10389 = _10397;\n    }\n    float _10419 = max(_10389 - 1.0, 0.0);\n    float _10424 = floor(_10419 * 0.000244140625);\n    float _10429 = _10419 - (_10424 * 4096.0);\n    float _10433 = floor(_10429 * 0.015625);\n    vec2 _10449 = max(floor(info.yz * exp2(-_10424)), vec2(1.0));\n    return vec4((((vec2(_10429 - (_10433 * 64.0), _10433) * 136.0) + vec2(4.0)) + clamp((_10344 * _10449) - (min(floor(_10358 * exp2(float(level) - _10424)), ceil(_10449 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _10449 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _10502 = dx * info.yz;\n    vec2 _10507 = dy * info.yz;\n    float _10511 = dot(_10502, _10502);\n    float _10515 = dot(_10507, _10507);\n    float _10536 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10545 = clamp((0.5 * log2(max(max(min(_10511, _10515), max(_10511, _10515) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _10536);\n    float _10548 = floor(_10545);\n    weight = _10545 - _10548;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_10548);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_10548 + 1.0, _10536));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _10575 = dx * tap.zw;\n    vec2 _10580 = dy * tap.zw;\n    float _10588 = max(length(_10575), length(_10580)) * side;\n    float _10592;\n    if (_10588 > 4.0)\n    {\n        _10592 = 4.0 / _10588;\n    }\n    else\n    {\n        _10592 = 1.0;\n    }\n    return vec4(_10575 * _10592, _10580 * _10592);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _10634 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _10640 = min(_10634, vec2(128.0) - _10634);\n    vec3 _10653 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _10661 = bvec3(min(_10640.x, _10640.y) < 2.0);\n    return vec4(vec3(_10661.x ? vec3(0.0).x : _10653.x, _10661.y ? vec3(0.0).y : _10653.y, _10661.z ? vec3(0.0).z : _10653.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _10706 = fa_linear_to_srgb(param);\n        c = _10706;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _10714 = fa_srgb_to_linear(param_1);\n            c = _10714;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _765;\n    if (i.front_facing)\n    {\n        _765 = i.world_normal;\n    }\n    else\n    {\n        _765 = -i.world_normal;\n    }\n    vec3 _789 = normalize(i.world_tangent.xyz - (_765 * dot(_765, i.world_tangent.xyz)));\n    vec3 _816 = normalize(((_789 * m.x) + ((cross(_765, _789) * i.world_tangent.w) * m.y)) + (_765 * m.z));\n    vec3 _819;\n    if (i.front_facing)\n    {\n        _819 = _816;\n    }\n    else\n    {\n        _819 = -_816;\n    }\n    return _819;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _10851 = dFdx(i.uv);\n    vec2 _10855 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _10851;\n        vec2 param_3 = _10855;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _10851;\n        vec2 param_9 = _10855;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _10895 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _10851;\n        vec2 param_13 = _10855;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _10906 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _10895.xy, _10895.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _10906.xy, _10906.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _10965 = fa_tex_fix(param_21, param_22);\n    vec4 _16258 = base_t;\n    _16258.x = _10965.x;\n    _16258.y = _10965.y;\n    _16258.z = _10965.z;\n    base_t = _16258;\n    vec4 _10979 = (_16258 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _15907 = i.world_normal;\n    vec2 _15930 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _10999 = dFdx(i.uv);\n        vec2 _11003 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _10999;\n            vec2 param_26 = _11003;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _10999;\n            vec2 param_32 = _11003;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _11042 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _10999;\n            vec2 param_36 = _11003;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _11053 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _11042.xy, _11042.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _11053.xy, _11053.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _11112 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_11112 * 2.0) - vec3(1.0);\n        bool _11119 = fa_mesh_fs_params[58].w > 0.5;\n        bool _11126;\n        if (_11119)\n        {\n            _11126 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _11126 = _11119;\n        }\n        if (_11126)\n        {\n            _15930 = m.xy;\n        }\n        else\n        {\n            vec3 _11135 = m;\n            vec2 _11137 = _11135.xy * fa_mesh_fs_params[6].x;\n            vec3 _16267 = _11135;\n            _16267.x = _11137.x;\n            _16267.y = _11137.y;\n            m = _16267;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _16267;\n            _15907 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _11151 = dFdx(i.uv);\n    vec2 _11155 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _11151;\n        vec2 param_51 = _11155;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _11151;\n        vec2 param_57 = _11155;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _11194 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _11151;\n        vec2 param_61 = _11155;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _11205 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _11194.xy, _11194.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _11205.xy, _11205.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _11263 = fa_tex_fix(param_69, param_70);\n    vec4 _16271 = mrt;\n    _16271.x = _11263.x;\n    _16271.y = _11263.y;\n    _16271.z = _11263.z;\n    mrt = _16271;\n    vec2 _11287 = dFdx(i.uv);\n    vec2 _11291 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _11287;\n        vec2 param_74 = _11291;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _11287;\n        vec2 param_80 = _11291;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _11330 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _11287;\n        vec2 param_84 = _11291;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _11341 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _11330.xy, _11330.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _11341.xy, _11341.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _11400 = fa_tex_fix(param_92, param_93);\n    vec2 _11412 = dFdx(i.uv);\n    vec2 _11416 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _11412;\n        vec2 param_97 = _11416;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _11412;\n        vec2 param_103 = _11416;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _11455 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _11412;\n        vec2 param_107 = _11416;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _11466 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _11455.xy, _11455.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _11466.xy, _11466.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _11530 = fa_tex_fix(param_115, param_116);\n    float _15912 = fa_mesh_fs_params[20].x;\n    float _15913 = fa_mesh_fs_params[20].y;\n    float _15916 = fa_mesh_fs_params[20].z;\n    float _15915 = fa_mesh_fs_params[21].w;\n    float _15918 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _15912 *= _11400.y;\n            _15913 *= _11400.z;\n            _15915 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _15916 *= mrt.x;\n            _15918 *= mrt.w;\n        }\n    }\n    return Surface(_10979.xyz, _10979.w, _15907, clamp(fa_mesh_fs_params[5].x * _11263.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _11263.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_11400.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _11530), _15912, _15913, fa_mesh_fs_params[21].xyz, _15915, _15916, fa_mesh_fs_params[20].w, _15918, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _15930);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= mix(0.5, 1.0, texture(height_height_smp, i.uv).x);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2147 = rect.zw - rect.xy;\n    vec2 _2151 = _2147 * atlas;\n    vec2 _2155 = ddx * _2151;\n    vec2 _2159 = ddy * _2151;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2147), clamp(0.5 * log2(max(max(dot(_2155, _2155), dot(_2159, _2159)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2192 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2199;\n    if (!_2192)\n    {\n        _2199 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2199 = _2192;\n    }\n    if (_2199)\n    {\n        return;\n    }\n    vec3 _2205 = dFdx(world_pos);\n    vec3 _2208 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2212 = fa_cluster_texel(param);\n    int _2216 = int(_2212.w);\n    if (_2216 < 1)\n    {\n        return;\n    }\n    int _2226 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2226;\n    vec4 _2230 = fa_light_texel(param_1);\n    vec2 _2233 = _2230.yz;\n    int _2237 = int(_2230.w);\n    int param_2 = _2226 + 1;\n    vec4 _2242 = fa_light_texel(param_2);\n    float _2243 = _2242.x;\n    int _2249 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2253 = int(_2212.z);\n    vec3 _2518;\n    for (int k = 0; k < _2216; k++)\n    {\n        int _2266 = _2253 + k;\n        int param_3 = _2237 + (_2266 >> 2);\n        int _2283 = (_2226 + 2) + (int(fa_light_texel(param_3)[_2266 & 3]) * 7);\n        int param_4 = _2283 + 6;\n        vec4 _2288 = fa_light_texel(param_4);\n        if (((int(_2288.w + 0.5) >> _2249) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2283;\n        vec4 _2303 = fa_light_texel(param_5);\n        int param_6 = _2283 + 1;\n        vec4 _2308 = fa_light_texel(param_6);\n        int param_7 = _2283 + 2;\n        vec4 _2313 = fa_light_texel(param_7);\n        vec3 _2316 = _2303.xyz;\n        float _2321 = dot(_2316, world_pos) + _2303.w;\n        vec3 _2323 = _2308.xyz;\n        float _2328 = dot(_2323, world_pos) + _2308.w;\n        vec3 _2330 = _2313.xyz;\n        float _2335 = dot(_2330, world_pos) + _2313.w;\n        bool _2340 = abs(_2321) > 0.5;\n        bool _2348;\n        if (!_2340)\n        {\n            _2348 = abs(_2328) > 0.5;\n        }\n        else\n        {\n            _2348 = _2340;\n        }\n        bool _2356;\n        if (!_2348)\n        {\n            _2356 = abs(_2335) > 0.5;\n        }\n        else\n        {\n            _2356 = _2348;\n        }\n        if (_2356)\n        {\n            continue;\n        }\n        float _2371 = clamp(dot(geo_normal, normalize(_2330)) * _2288.z, 0.0, 1.0);\n        if (_2371 <= 0.0)\n        {\n            continue;\n        }\n        float _2391 = (clamp((0.5 - abs(_2335)) * 10.0, 0.0, 1.0) * _2371) * _2288.x;\n        vec2 _2399 = vec2(_2321 + 0.5, 0.5 - _2328);\n        vec2 _2409 = vec2(dot(_2316, _2205), dot(_2323, _2205));\n        vec2 _2419 = vec2(dot(_2316, _2208), dot(_2323, _2208));\n        int param_8 = _2283 + 5;\n        vec4 _2424 = fa_light_texel(param_8);\n        int param_9 = _2283 + 3;\n        vec4 _2429 = fa_light_texel(param_9);\n        int param_10 = _2283 + 4;\n        vec4 _2434 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2424.xyz;\n        bool _2444 = _2429.z > _2429.x;\n        if (_2444)\n        {\n            vec4 param_11 = _2429;\n            vec2 param_12 = _2399;\n            vec2 param_13 = _2233;\n            vec2 param_14 = _2409;\n            vec2 param_15 = _2419;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2243 > 0.5) && (_2243 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2470 = fa_dc_to_linear(param_16);\n                vec4 _16008 = tx;\n                _16008.x = _2470.x;\n                _16008.y = _2470.y;\n                _16008.z = _2470.z;\n                tx = _16008;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2391 * tex_a) * _2424.w, 0.0, 1.0)));\n        if (_2434.z > _2434.x)\n        {\n            vec4 param_17 = _2434;\n            vec2 param_18 = _2399;\n            vec2 param_19 = _2233;\n            vec2 param_20 = _2409;\n            vec2 param_21 = _2419;\n            vec4 _2514 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2243 > 1.5)\n            {\n                vec3 param_22 = _2514.xyz;\n                vec3 _2524 = fa_dc_to_srgb(param_22);\n                _2518 = _2524;\n            }\n            else\n            {\n                _2518 = _2514.xyz;\n            }\n            vec3 _2533 = (_2518 * 2.0) - vec3(1.0);\n            vec2 _2538 = _2533.xy * _2288.y;\n            vec3 _2560 = (normalize(_2316) * _2538.x) + (normalize(_2323) * _2538.y);\n            vec3 _2563 = normalize(normal);\n            normal = normalize(mix(_2563, normalize((_2563 * max(_2533.z, 0.0500000007450580596923828125)) + (_2560 - (_2563 * dot(_2563, _2560)))), vec3(clamp(_2391 * (_2444 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _11859 = ix < org.x;\n    bool _11868;\n    if (!_11859)\n    {\n        _11868 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11868 = _11859;\n    }\n    bool _11876;\n    if (!_11868)\n    {\n        _11876 = iz < org.y;\n    }\n    else\n    {\n        _11876 = _11868;\n    }\n    bool _11885;\n    if (!_11876)\n    {\n        _11885 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11885 = _11876;\n    }\n    if (_11885)\n    {\n        return 0.0;\n    }\n    int _11895 = ((ix & 31) * 32) + (iz & 31);\n    int _11900 = base + (_11895 >> 2);\n    vec4 _11911 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_11900 & 1023, _11900 >> 10), 0);\n    int _11914 = _11895 & 3;\n    float _11918;\n    if (_11914 == 0)\n    {\n        _11918 = _11911.x;\n    }\n    else\n    {\n        float _11926;\n        if (_11914 == 1)\n        {\n            _11926 = _11911.y;\n        }\n        else\n        {\n            float _11934;\n            if (_11914 == 2)\n            {\n                _11934 = _11911.z;\n            }\n            else\n            {\n                _11934 = _11911.w;\n            }\n            _11926 = _11934;\n        }\n        _11918 = _11926;\n    }\n    return float(y < (_11918 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _11964 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _11969 = _11964.xz - vec2(0.5);\n    vec2 _11972 = floor(_11969);\n    vec2 _11976 = _11969 - _11972;\n    int _11980 = int(_11972.x);\n    int _11984 = int(_11972.y);\n    int _11988 = int(fa_mesh_fs_params[68].x);\n    ivec2 _11996 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _11980;\n    int param_1 = _11984;\n    float _12004 = _11964.y;\n    float param_2 = _12004;\n    int param_3 = _11988;\n    ivec2 param_4 = _11996;\n    int _12012 = _11980 + 1;\n    int param_5 = _12012;\n    int param_6 = _11984;\n    float param_7 = _12004;\n    int param_8 = _11988;\n    ivec2 param_9 = _11996;\n    int _12026 = _11984 + 1;\n    int param_10 = _11980;\n    int param_11 = _12026;\n    float param_12 = _12004;\n    int param_13 = _11988;\n    ivec2 param_14 = _11996;\n    int param_15 = _12012;\n    int param_16 = _12026;\n    float param_17 = _12004;\n    int param_18 = _11988;\n    ivec2 param_19 = _11996;\n    float _12056 = _11976.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _12056), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _12056), _11976.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _11646 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _11656 = _11646 + vec3(dot(_11646, _11646.yzx + vec3(33.3300018310546875)));\n    return fract((_11656.x + _11656.y) * _11656.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _11670 = floor(p);\n    vec2 _11673 = fract(p);\n    vec2 _11681 = (_11673 * _11673) * (vec2(3.0) - (_11673 * 2.0));\n    vec2 _11686 = mod(_11670, vec2(period));\n    vec2 _11693 = mod(_11670 + vec2(1.0), vec2(period));\n    vec2 param = _11686;\n    vec2 param_1 = vec2(_11693.x, _11686.y);\n    float _11705 = _11681.x;\n    vec2 param_2 = vec2(_11686.x, _11693.y);\n    vec2 param_3 = _11693;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _11705), mix(fa_hash21(param_2), fa_hash21(param_3), _11705), _11681.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _11748 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_11748 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _11756 = xz * 3.0;\n    vec2 _11762 = mod(floor(_11756), vec2(3840.0));\n    vec2 param = _11762 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _11780 = fract(_11756) - vec2(0.5);\n    vec2 param_1 = _11762 + vec2(3.0);\n    vec2 param_2 = _11762 + vec2(29.0);\n    vec2 _11798 = _11780 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _11762 + vec2(17.0);\n    float _11810 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _11813 = length(_11798);\n    float _11818 = _11813 - (_11810 * 0.3499999940395355224609375);\n    return (_11798 / vec2(max(_11813, 9.9999997473787516355514526367188e-05))) * ((sin(_11818 * 70.0) * (((1.0 - _11810) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_11818)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_11780.x), abs(_11780.y))))) * _11748);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _12072 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _12072;\n    float _12076 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _12076;\n    float _12080 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _12080;\n    if (((_12072 <= 0.0) && (_12076 <= 0.0)) && (_12080 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _12098 = 1.0 - fa_shelter(param);\n    float _12100 = wet;\n    float _12101 = _12100 * _12098;\n    wet = _12101;\n    float _12103 = snow;\n    float _12104 = _12103 * _12098;\n    snow = _12104;\n    float _12106 = pud;\n    float _12107 = _12106 * _12098;\n    pud = _12107;\n    if (((_12101 <= 0.0) && (_12104 <= 0.0)) && (_12107 <= 0.0))\n    {\n        return;\n    }\n    vec3 _12122 = s.normal;\n    float _12126 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_12122).y);\n    float _12129 = s.metallic;\n    float _12131 = 1.0 - clamp(_12129, 0.0, 1.0);\n    float _12135 = 1.0 - _12126;\n    float _12136 = wet * _12135;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _12136) * _12131));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _12136);\n    float _12159 = (0.300000011920928955078125 * _12136) * _12131;\n    if (_12159 > s.clearcoat)\n    {\n        s.clearcoat = _12159;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _12172;\n    if (pud > 0.0)\n    {\n        _12172 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _12172 = 0.0;\n    }\n    if (_12172 > 0.0)\n    {\n        vec2 _12190 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _12190 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_12190 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _12223 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _12172) * _12135;\n        if (_12223 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_12223));\n            float _12238 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_12238 > 0.0)\n            {\n                vec2 param_5 = _12190;\n                float param_6 = _12238;\n                float param_7 = fa_footprint;\n                vec2 _12250 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_12250.x, 0.0, _12250.y) * _12223);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _12223));\n            s.metallic *= (1.0 - _12223);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _12223);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _12223);\n            s.clearcoat = max(s.clearcoat, _12223);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_12126 * 0.949999988079071044921875));\n    s.metallic *= _12135;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _12126);\n    s.clearcoat *= _12135;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _12952 = float(3 << rootLevel);\n    float span = _12952;\n    vec3 _12958 = floor(rel / vec3(_12952));\n    bool _12961 = any(lessThan(_12958, vec3(0.0)));\n    bool _12969;\n    if (!_12961)\n    {\n        _12969 = any(greaterThanEqual(_12958, dims));\n    }\n    else\n    {\n        _12969 = _12961;\n    }\n    if (_12969)\n    {\n        return 0;\n    }\n    int _12989 = int((_12958.x + (dims.x * (_12958.y + (dims.y * _12958.z)))) + 0.5);\n    int param = base + (_12989 / 4);\n    int code = int(fa_light_texel(param)[_12989 & 3]);\n    vec3 org = _12958 * span;\n    int _13007 = rootLevel + 2;\n    for (int k = 0; (k < _13007) && (code > 0); k++)\n    {\n        float _13020 = span;\n        float _13021 = _13020 * 0.5;\n        span = _13021;\n        vec3 _13023 = org;\n        vec3 _13028 = step(_13023 + vec3(_13021), rel);\n        org = _13023 + (_13028 * _13021);\n        int _13046 = int(((_13028.x + (2.0 * _13028.y)) + (4.0 * _13028.z)) + 0.5);\n        int param_1 = (base + code) + (_13046 / 4);\n        code = int(fa_light_texel(param_1)[_13046 & 3]);\n    }\n    int _13063;\n    if (code < 0)\n    {\n        _13063 = -code;\n    }\n    else\n    {\n        _13063 = 0;\n    }\n    return _13063;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _6158 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6161 = _6158.x;\n    float _6163 = _6158.z;\n    vec2 e = vec2(_6161, _6163);\n    if (_6158.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_6163)) * ((_6161 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6161)) * ((_6163 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _13078 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _13086 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _13094 = fa_light_texel(param_2);\n    float _13098 = max(_13078.w, 9.9999997473787516355514526367188e-05);\n    vec3 _13106 = (fa_world_pos - _13078.xyz) / vec3(_13098);\n    int _13113 = region + int(_13094.x + 0.5);\n    int param_3 = _13113;\n    vec3 param_4 = _13106;\n    vec3 param_5 = _13086.xyz;\n    int param_6 = int(_13086.w + 0.5);\n    int _13127 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_13127 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _13141 = _13106 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _13145 = _13113 + _13127;\n    int param_7 = _13145;\n    vec4 _13147 = fa_light_texel(param_7);\n    bool _13151 = _13147.x < 0.0;\n    int _13154;\n    if (_13151)\n    {\n        _13154 = min(int(_13147.y + 0.5), 8);\n    }\n    else\n    {\n        _13154 = 1;\n    }\n    float _13168 = 0.3257350027561187744140625 * n.y;\n    float _13172 = 0.3257350027561187744140625 * n.z;\n    float _13176 = 0.3257350027561187744140625 * n.x;\n    float _13183 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _13190 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _13199 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _13206 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _13219 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _13229 = 8 + int(_13094.w);\n    int _13241;\n    float _13397;\n    float _13410;\n    float _13424;\n    for (int i = 0; i < _13154; i++)\n    {\n        if (_13151)\n        {\n            int param_8 = (_13145 + 1) + (i / 4);\n            _13241 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _13241 = _13127;\n        }\n        vec4 brick = _13147;\n        if (_13151)\n        {\n            int param_9 = _13113 + _13241;\n            brick = fa_light_texel(param_9);\n        }\n        int _13274 = int(brick.x + 0.5);\n        int _13277 = _13274 & 15;\n        float _13281 = float(1 << _13277);\n        bool _13284 = !_13151;\n        bool _13290;\n        if (_13284)\n        {\n            _13290 = (_13274 & 16) != 0;\n        }\n        else\n        {\n            _13290 = _13284;\n        }\n        bool _13294 = (_13274 & 32) != 0;\n        vec3 spot = _13106;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_13151)\n        {\n            vec3 _13303 = spot;\n            vec3 _13312 = clamp(_13303, brick.yzw, brick.yzw + vec3(3.0 * _13281));\n            float _13319 = 1.0 - (length(_13303 - _13312) / _13281);\n            within = _13319;\n            spot = _13312;\n            if (!(_13319 > 0.0))\n            {\n                continue;\n            }\n            float _13329 = 1.0 - within;\n            pull = within / max(_13329 * _13329, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _13098 * _13281;\n            info.x = float(_13277);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _13356 = (spot - brick.yzw) / vec3(_13281);\n        vec3 _13359 = floor(_13356);\n        vec3 _13360 = clamp(_13359, vec3(0.0), vec3(2.0));\n        vec3 _13365 = clamp(_13356 - _13360, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _13229; k++)\n        {\n            float _13383 = float(k & 1);\n            float _13387 = float((k >> 1) & 1);\n            float _13391 = float((k >> 2) & 1);\n            if (_13383 > 0.5)\n            {\n                _13397 = _13365.x;\n            }\n            else\n            {\n                _13397 = 1.0 - _13365.x;\n            }\n            if (_13387 > 0.5)\n            {\n                _13410 = _13365.y;\n            }\n            else\n            {\n                _13410 = 1.0 - _13365.y;\n            }\n            if (_13391 > 0.5)\n            {\n                _13424 = _13365.z;\n            }\n            else\n            {\n                _13424 = 1.0 - _13365.z;\n            }\n            float w = (_13397 * _13410) * _13424;\n            vec3 _13438 = _13360 + vec3(_13383, _13387, _13391);\n            int _13451 = int(((_13438.x + (4.0 * _13438.y)) + (16.0 * _13438.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13113 + _13241) + 1) + (_13451 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _13471 = int(blocks[_13451 & 3]);\n            if (_13471 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_13471 < 0))\n            {\n                continue;\n            }\n            vec2 _13498 = vec2(float(_13471 % 102) * 10.0, 1024.0 + (float(_13471 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_13294)\n            {\n                vec2 param_11 = _13498 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _13521 = ((_13141 - (brick.yzw + (_13438 * _13281))) * _13098) - moved;\n            float _13524 = length(_13521);\n            if (_13524 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _13533 = _13521 / vec3(_13524);\n                float _13540 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_13533, n)) * 0.5);\n                w *= (_13540 * _13540);\n                if (!_13290)\n                {\n                    vec3 param_12 = _13533;\n                    vec2 param_13 = (_13498 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _13561 = fa_gi_fetch(param_13);\n                    float _13568 = min(_13524 / _13094.y, 1.0);\n                    float _13571 = _13561.x;\n                    if (_13568 > _13571)\n                    {\n                        float _13584 = max(_13561.y - (_13571 * _13571), 0.0);\n                        float _13589 = _13568 - _13571;\n                        float _13598 = _13584 / max(_13584 + (_13589 * _13589), 9.9999999600419720025001879548654e-13);\n                        w *= ((_13598 * _13598) * _13598);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _13498 + vec2(0.5, 10.5);\n            vec4 _13618 = fa_gi_fetch(param_14);\n            vec2 param_15 = _13498 + vec2(1.5, 10.5);\n            vec4 _13623 = fa_gi_fetch(param_15);\n            vec2 param_16 = _13498 + vec2(2.5, 10.5);\n            vec4 _13628 = fa_gi_fetch(param_16);\n            vec2 param_17 = _13498 + vec2(3.5, 10.5);\n            vec4 _13633 = fa_gi_fetch(param_17);\n            vec2 param_18 = _13498 + vec2(4.5, 10.5);\n            vec4 _13638 = fa_gi_fetch(param_18);\n            vec2 param_19 = _13498 + vec2(5.5, 10.5);\n            vec4 _13643 = fa_gi_fetch(param_19);\n            vec2 param_20 = _13498 + vec2(6.5, 10.5);\n            here += ((((((((((_13618.xyz * 0.2820948064327239990234375) + (vec3(_13618.w, _13623.xy) * _13168)) + (vec3(_13623.zw, _13628.x) * _13172)) + (_13628.yzw * _13176)) + (_13633.xyz * _13183)) + (vec3(_13633.w, _13638.xy) * _13190)) + (vec3(_13638.zw, _13643.x) * _13199)) + (_13643.yzw * _13206)) + (fa_gi_fetch(param_20).xyz * _13219)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _13734 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_13734 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_13734 / total));\n        weights += _13734;\n        if (_13284 || (_13734 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13359, vec3(1.0)), 2.0);\n        }\n        if (_13151 && (_13734 > strongest))\n        {\n            strongest = _13734;\n            spacing = _13098 * _13281;\n            info.x = float(_13277);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _13094.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _13808 = !moving;\n    bool _13815;\n    if (_13808)\n    {\n        _13815 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _13815 = _13808;\n    }\n    if (_13815)\n    {\n        return;\n    }\n    vec4 _13820 = slot;\n    float _13822 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _13820;\n    spacing = _13822;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _13831 = left * layer.w;\n    bool _13834 = !(left > 0.001000000047497451305389404296875);\n    bool _13841;\n    if (!_13834)\n    {\n        _13841 = !(_13831 > 0.0);\n    }\n    else\n    {\n        _13841 = _13834;\n    }\n    if (_13841)\n    {\n        return;\n    }\n    acc += (layer.xyz * _13831);\n    left -= _13831;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _13859 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _13864 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _13864) && (i < 8); i++)\n    {\n        int param = _13859;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _13906 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _13906;\n        if (!(_13906.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_13864 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6978 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6986 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6989 = int(_6978);\n    int _6992 = int(_6986);\n    float _7002 = _6986 - float(_6992);\n    int _7056 = (_6989 * 9) + _6992;\n    int _7076 = ((_6989 + 1) * 9) + _6992;\n    return mix(mix(_7052[_7056], _7052[_7056 + 1], _7002), mix(_7052[_7076], _7052[_7076 + 1], _7002), _6978 - float(_6989));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _15816 = false;\n    float _15817 = 1.0;\n    float _15818 = 1.0;\n    float _15819 = 1.0;\n    float _15820 = 0.0;\n    float _15821 = 0.0;\n    float _15822 = 0.0;\n    float _15823 = 0.0;\n    float _15825 = 1.0;\n    bool _15826 = false;\n    vec3 _15827 = vec3(0.0);\n    float _15828 = 1.0;\n    float _15829 = 1.0;\n    float _15830 = 1.0;\n    float _15831 = 0.0;\n    float _15832 = 0.0;\n    vec3 _15833 = vec3(1.0, 0.0, 0.0);\n    vec3 _15834 = vec3(0.0, 0.0, 1.0);\n    float _15835 = 1.0;\n    float _15836 = 1.0;\n    bool _15837 = false;\n    float _15838 = 0.0;\n    vec3 _15839 = vec3(1.0, 0.0, 0.0);\n    float _15840 = 0.0;\n    float _15841 = 0.0;\n    vec3 _15842 = vec3(1.0);\n    float _15843 = 0.0;\n    float _7135 = clamp(s.specular, 0.0, 1.0);\n    float _7139 = clamp(s.ior, 1.0, 3.0);\n    bool _7144 = (_7135 != 1.0) || (_7139 != 1.5);\n    bool _7152;\n    if (!_7144)\n    {\n        _7152 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _7152 = _7144;\n    }\n    if (_7152)\n    {\n        float _7160 = (_7139 - 1.0) / (_7139 + 1.0);\n        f0 = mix(min(vec3(_7160 * _7160) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _7135, s.albedo, vec3(metallic));\n        _15817 = mix(_7135, 1.0, metallic);\n        _15816 = true;\n    }\n    float _7187 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_7187 > 0.0)\n    {\n        float _7195 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _15820 = _7187;\n        _15821 = _7195;\n        float _7202 = _7195 * _7195;\n        _15822 = _7202;\n        _15823 = _7202 * _7202;\n        float _7214 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _15825 = _7214;\n        _15818 = 1.0 - (_7187 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _7214, 0.0, 1.0), 5.0))));\n        _15816 = true;\n    }\n    vec3 _7233 = max(s.sheen_color, vec3(0.0));\n    float _7242 = max(_7233.x, max(_7233.y, _7233.z));\n    if (_7242 > 0.0)\n    {\n        float _7250 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _15826 = true;\n        _15827 = _7233;\n        _15828 = _7250;\n        _15829 = _7250 * _7250;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7250;\n        float _7267 = fa_sheen_albedo(param, param_1);\n        _15831 = _7267;\n        _15830 = 1.0 - min(_7242 * _7267, 1.0);\n        _15816 = true;\n    }\n    _15819 = _15818 * _15830;\n    float _7286 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_7286 != 0.0)\n    {\n        vec3 _7301 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _7301;\n        if (dot(_7301, _7301) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7313 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_7313.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7313.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7313.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7317 = t;\n        vec3 _7318 = normalize(_7317);\n        t = _7318;\n        vec3 _7343 = normalize((_7318 * cos(s.anisotropy_rotation)) + ((cross(n, _7318) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _15833 = _7343;\n        _15834 = cross(n, _7343);\n        float _7353 = roughness * roughness;\n        float _7359 = mix(_7353, 1.0, _7286 * _7286);\n        bool _7361 = _7286 > 0.0;\n        _15835 = _7361 ? _7359 : _7353;\n        _15836 = _7361 ? _7353 : _7359;\n        _15832 = _7286;\n        _15816 = true;\n    }\n    float _7378 = clamp(s.hair, 0.0, 1.0);\n    if (_7378 > 0.0)\n    {\n        vec3 _7393 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _7393;\n        if (dot(_7393, _7393) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7404 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_7404.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7404.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7404.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7408 = t_1;\n        vec3 _7409 = normalize(_7408);\n        t_1 = _7409;\n        vec3 _7418 = cross(n, _7409) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _15839 = normalize((t_1 * s.hair_flow.x) + (_7418 * s.hair_flow.y));\n        }\n        else\n        {\n            _15839 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7418 * sin(s.anisotropy_rotation)));\n        }\n        _15837 = true;\n        _15838 = _7378;\n        _15840 = clamp(s.hair_shift, -1.0, 1.0);\n        _15841 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _15842 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _15843 = clamp(s.hair_wrap, 0.0, 1.0) * _7378;\n        _15816 = true;\n    }\n    return FaLayers(_15816, _15817, _15818, _15819, _15820, _15821, _15822, _15823, i.world_normal, _15825, _15826, _15827, _15828, _15829, _15830, _15831, _15832, _15833, _15834, _15835, _15836, _15837, _15838, _15839, _15840, _15841, _15842, _15843);\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _6138 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _6138;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6790 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6795 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6790 > 0.0005000000237487256526947021484375)\n    {\n        if (_6795)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6790;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6790;\n        }\n    }\n    bool _6845 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6845)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6876 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6876)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6795 || _6845) || _6876)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _12338 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _12343 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _12348 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _12353 = fa_light_texel(param_3);\n    bool _12356 = _12353.z < 0.5;\n    bool _12364;\n    if (!_12356)\n    {\n        _12364 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _12364 = _12356;\n    }\n    if (_12364)\n    {\n        return vec3(0.0);\n    }\n    float _12371 = max(_12338.w, 9.9999997473787516355514526367188e-05);\n    vec3 _12374 = _12343.xyz;\n    vec3 _12378 = _12338.xyz;\n    vec3 _12382 = (fa_world_pos - _12378) / vec3(_12371);\n    vec3 _12391 = min(_12382 + vec3(0.5), (_12374 - vec3(0.5)) - _12382);\n    float _12400 = min(_12391.x, min(_12391.y, _12391.z));\n    if (!(_12400 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _12415 = _12374 - vec3(1.0);\n    vec3 _12416 = clamp(_12382, vec3(0.0), _12415);\n    vec3 _12424 = min(floor(_12416), max(_12374 - vec3(2.0), vec3(0.0)));\n    vec3 _12428 = _12416 - _12424;\n    vec3 _12439 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _12371));\n    int _12444 = int(_12348.y + 0.5);\n    float _12449 = 0.3257350027561187744140625 * n.y;\n    float _12453 = 0.3257350027561187744140625 * n.z;\n    float _12457 = 0.3257350027561187744140625 * n.x;\n    float _12464 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12471 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12480 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12487 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12500 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _12507 = 8 + int(_12353.w);\n    float _12534;\n    float _12547;\n    float _12561;\n    for (int k = 0; k < _12507; k++)\n    {\n        float _12520 = float(k & 1);\n        float _12524 = float((k >> 1) & 1);\n        float _12528 = float((k >> 2) & 1);\n        if (_12520 > 0.5)\n        {\n            _12534 = _12428.x;\n        }\n        else\n        {\n            _12534 = 1.0 - _12428.x;\n        }\n        if (_12524 > 0.5)\n        {\n            _12547 = _12428.y;\n        }\n        else\n        {\n            _12547 = 1.0 - _12428.y;\n        }\n        if (_12528 > 0.5)\n        {\n            _12561 = _12428.z;\n        }\n        else\n        {\n            _12561 = 1.0 - _12428.z;\n        }\n        float _12571 = (_12534 * _12547) * _12561;\n        if (!(_12571 > 0.0))\n        {\n            continue;\n        }\n        vec3 _12584 = min(_12424 + vec3(_12520, _12524, _12528), _12415);\n        int _12604 = int(((_12348.x + _12584.x) + (_12343.x * (_12584.y + (_12343.y * _12584.z)))) + 0.5);\n        vec2 _12618 = vec2(float(_12604 % _12444) * 10.0, 1024.0 + (float(_12604 / _12444) * 11.0));\n        vec2 param_4 = _12618 + vec2(9.5, 10.5);\n        vec4 _12626 = fa_gi_fetch(param_4);\n        bool _12629 = _12626.y < 0.5;\n        bool _12638;\n        if (!_12629)\n        {\n            _12638 = _12626.x > _12353.y;\n        }\n        else\n        {\n            _12638 = _12629;\n        }\n        if (_12638)\n        {\n            continue;\n        }\n        vec3 _12650 = _12439 - (_12378 + (_12584 * _12371));\n        float _12653 = length(_12650);\n        vec3 _12659 = _12650 / vec3(max(_12653, 9.9999997473787516355514526367188e-05));\n        float _12669 = max(9.9999997473787516355514526367188e-05, (dot(-_12659, n) + 1.0) * 0.5);\n        float w = _12571 * (_12669 * _12669);\n        vec3 param_5 = _12659;\n        vec2 param_6 = (_12618 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _12688 = fa_gi_fetch(param_6);\n        float _12695 = _12653 / max(_12348.z, 9.9999997473787516355514526367188e-05);\n        float _12698 = _12688.x;\n        if (_12695 > _12698)\n        {\n            float _12711 = max(_12688.y - (_12698 * _12698), 0.0);\n            float _12716 = _12695 - _12698;\n            float _12725 = _12711 / max(_12711 + (_12716 * _12716), 9.9999999600419720025001879548654e-13);\n            w *= ((_12725 * _12725) * _12725);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _12618 + vec2(0.5, 10.5);\n        vec2 param_8 = _12618 + vec2(1.5, 10.5);\n        vec2 param_9 = _12618 + vec2(2.5, 10.5);\n        vec2 param_10 = _12618 + vec2(3.5, 10.5);\n        vec2 param_11 = _12618 + vec2(4.5, 10.5);\n        vec2 param_12 = _12618 + vec2(5.5, 10.5);\n        vec2 param_13 = _12618 + vec2(6.5, 10.5);\n        vec2 param_14 = _12618 + vec2(7.5, 10.5);\n        vec2 param_15 = _12618 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _12449)) + (fa_gi_fetch(param_9).xyz * _12453)) + (fa_gi_fetch(param_10).xyz * _12457)) + (fa_gi_fetch(param_11).xyz * _12464)) + (fa_gi_fetch(param_12).xyz * _12471)) + (fa_gi_fetch(param_13).xyz * _12480)) + (fa_gi_fetch(param_14).xyz * _12487)) + (fa_gi_fetch(param_15).xyz * _12500)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_12400 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _12849;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _12849 = _12353.x;\n    }\n    else\n    {\n        _12849 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_12348.w * _12849);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _12869 = fa_mesh_fs_params[71].x > 0.0;\n    bool _12877;\n    if (_12869)\n    {\n        _12877 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _12877 = _12869;\n    }\n    vec4 _12878;\n    if (_12877)\n    {\n        _12878 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _12878 = fa_mesh_fs_params[0];\n    }\n    vec3 _12890 = normalize(_12878.xyz - fa_world_pos);\n    int _12895 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _12900 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _12900) && (k < 8); k++)\n    {\n        int param = _12895 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _12890;\n        vec3 _12925 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12930 = param_3 * left;\n        acc += (_12925 * _12930);\n        left -= _12930;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _14243 = 1.0 - fa_pv_cover;\n    float left = _14243;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_14243 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _14258 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _14258;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _14299 = vec4(fa_world_pos, 1.0);\n        vec2 _14318 = vec2(dot(fa_mesh_fs_params[26], _14299), dot(fa_mesh_fs_params[27], _14299)) / vec2(max(dot(fa_mesh_fs_params[28], _14299), 9.9999997473787516355514526367188e-05));\n        float _14327;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _14327 = (_14318.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _14327 = 0.5 - (_14318.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_14318.x * 0.5) + 0.5, _14327) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8964;\n    if (fa_lm.z > 0.5)\n    {\n        _8964 = 0.0;\n    }\n    else\n    {\n        _8964 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _8980 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_8964 >= 1.0) && (!_8980))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _8995 = fa_light_texel(param_1);\n    bool _9010;\n    if (_8980)\n    {\n        _9010 = (int(_8995.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _9010 = _8980;\n    }\n    if (_9010)\n    {\n        return 0.0;\n    }\n    bool _9015 = _8964 < 1.0;\n    bool _9021;\n    if (_9015)\n    {\n        _9021 = _8995.w > 0.5;\n    }\n    else\n    {\n        _9021 = _9015;\n    }\n    return _9021 ? _8964 : 1.0;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _9283 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _9289;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _9289 = normalize(_9283);\n    }\n    else\n    {\n        _9289 = normalize(_9283 - world_pos);\n    }\n    vec3 _9304;\n    if (dot(gn, _9289) < 0.0)\n    {\n        _9304 = -gn;\n    }\n    else\n    {\n        _9304 = gn;\n    }\n    return _9304;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1145 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1158 = (c - (ru * hx)) - p;\n        vec3 _1164 = ru * (2.0 * hx);\n        float _1170 = max(dot(_1164, _1164), 9.9999999392252902907785028219223e-09);\n        float _1174 = dot(_1158, _1164);\n        float t = clamp((-_1174) / _1170, 0.0, 1.0);\n        if (_1145)\n        {\n            float _1189 = dot(r, _1164);\n            float _1195 = _1170 - (_1189 * _1189);\n            if (abs(_1195) > (9.9999997473787516355514526367188e-06 * _1170))\n            {\n                t = clamp(((dot(r, _1158) * _1189) - _1174) / _1195, 0.0, 1.0);\n            }\n        }\n        return (p + _1158) + (_1164 * t);\n    }\n    vec3 q = p;\n    float _1227 = dot(r, axis);\n    bool _1235;\n    if (_1145)\n    {\n        _1235 = abs(_1227) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1235 = _1145;\n    }\n    if (_1235)\n    {\n        float _1245 = dot(c - p, axis) / _1227;\n        if (_1245 > 0.0)\n        {\n            q = p + (r * _1245);\n        }\n    }\n    vec3 _1258 = q - c;\n    vec2 xy = vec2(dot(_1258, ru), dot(_1258, uu));\n    if (shape > 0.5)\n    {\n        float _1273 = length(xy);\n        if (_1273 > hx)\n        {\n            xy *= (hx / _1273);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _831 = abs(d);\n    float _833 = _831.x;\n    float _835 = _831.y;\n    bool _836 = _833 >= _835;\n    bool _844;\n    if (_836)\n    {\n        _844 = _833 >= _831.z;\n    }\n    else\n    {\n        _844 = _836;\n    }\n    int _845;\n    if (_844)\n    {\n        _845 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _858;\n        if (_835 >= _831.z)\n        {\n            _858 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _858 = (d.z > 0.0) ? 4 : 5;\n        }\n        _845 = _858;\n    }\n    return _845;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1064 = dot(d, right);\n    float _1068 = dot(d, up);\n    float _1079;\n    if (((_1064 * _1064) + (_1068 * _1068)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1079 = atan(_1068, _1064) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1079 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1079 - floor(_1079)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1311 = fa_light_base(param);\n    bool _1315 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1311;\n    vec4 _1319 = fa_light_texel(param_1);\n    int param_2 = _1311 + 1;\n    vec4 _1324 = fa_light_texel(param_2);\n    float _1327 = _1324.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1337 = _1315 && (_1327 > 2.5);\n    fa_light_is_area = _1337;\n    bool _1339 = _1327 < 0.5;\n    vec3 l;\n    if (_1339)\n    {\n        l = normalize(_1319.xyz);\n        if (_1315)\n        {\n            int param_3 = _1311 + 6;\n            vec4 _1353 = fa_light_texel(param_3);\n            if (_1353.z > 0.5)\n            {\n                int param_4 = _1311 + 4;\n                vec4 _1363 = fa_light_texel(param_4);\n                int param_5 = _1311 + 5;\n                vec4 _1368 = fa_light_texel(param_5);\n                vec2 param_6 = _1353.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1363.xyz) * _1363.w, (-dot(world_pos, _1368.xyz)) * _1368.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1398 = _1319.xyz;\n        vec3 _1400 = _1398 - world_pos;\n        vec3 to_light = _1400;\n        float _1403 = length(_1400);\n        float reach = _1403;\n        bool front = true;\n        if (_1337)\n        {\n            int param_8 = _1311 + 7;\n            reach = max(_1403 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1311 + 4;\n            vec4 _1427 = fa_light_texel(param_9);\n            int param_10 = _1311 + 5;\n            vec4 _1432 = fa_light_texel(param_10);\n            int param_11 = _1311 + 6;\n            vec4 _1437 = fa_light_texel(param_11);\n            float _1438 = _1437.w;\n            int param_12 = _1311 + 2;\n            vec3 _1445 = normalize(fa_light_texel(param_12).xyz);\n            bool _1447 = _1438 > 1.5;\n            bool _1455;\n            if (!_1447)\n            {\n                _1455 = dot(_1445, to_light) < 0.0;\n            }\n            else\n            {\n                _1455 = _1447;\n            }\n            front = _1455;\n            vec3 r = vec3(0.0);\n            bool _1461 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1472;\n            if (_1461)\n            {\n                _1472 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1472 = _1461;\n            }\n            vec4 _1473;\n            if (_1472)\n            {\n                _1473 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1473 = fa_mesh_fs_params[0];\n            }\n            vec3 _1486 = _1473.xyz - world_pos;\n            bool _1490 = dot(n, n) > 0.5;\n            bool _1498;\n            if (_1490)\n            {\n                _1498 = dot(_1486, _1486) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1498 = _1490;\n            }\n            if (_1498)\n            {\n                r = reflect(-normalize(_1486), normalize(n));\n            }\n            vec3 param_13 = _1398;\n            vec3 param_14 = _1445;\n            vec3 param_15 = _1427.xyz;\n            vec3 param_16 = _1432.xyz;\n            float param_17 = _1427.w;\n            float param_18 = _1432.w;\n            float param_19 = _1438;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1534 = length(to_light);\n        dist = _1534;\n        l = to_light / vec3(max(_1534, 9.9999997473787516355514526367188e-05));\n        float _1548 = reach / max(_1319.w, 0.001000000047497451305389404296875);\n        float _1554 = clamp(1.0 - (_1548 * _1548), 0.0, 1.0);\n        float _1556;\n        if (front)\n        {\n            _1556 = _1554 * _1554;\n        }\n        else\n        {\n            _1556 = 0.0;\n        }\n        atten = _1556;\n        bool _1567 = _1327 < 2.5;\n        if ((_1327 > 1.5) && _1567)\n        {\n            int param_22 = _1311 + 2;\n            vec4 _1575 = fa_light_texel(param_22);\n            float _1585 = _1575.w;\n            int param_23 = _1311 + 3;\n            vec4 _1590 = fa_light_texel(param_23);\n            float _1591 = _1590.x;\n            float cos_inner = _1591;\n            if (_1591 > 1.5)\n            {\n                cos_inner = mix(_1585, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1585, cos_inner, dot(-l, normalize(_1575.xyz)));\n        }\n        if (_1315 && (_1327 < 1.5))\n        {\n            int param_24 = _1311 + 6;\n            vec4 _1615 = fa_light_texel(param_24);\n            if (_1615.z > 0.5)\n            {\n                vec3 _1623 = -to_light;\n                int param_25 = _1311 + 4;\n                int param_26 = _1311 + 5;\n                vec3 _1637 = fa_light_texel(param_25).xyz;\n                vec3 _1641 = fa_light_texel(param_26).xyz;\n                vec3 _1650 = vec3(dot(_1623, _1637), dot(_1623, _1641), dot(_1623, cross(_1637, _1641)));\n                vec3 param_27 = _1650;\n                int _1654 = fa_cube_face(param_27);\n                int param_28 = _1654;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1681 = vec2(dot(_1650, cross(param_29, param_30)), dot(_1650, param_30)) / vec2(max(dot(_1650, param_29), 9.9999997473787516355514526367188e-05));\n                int _1685 = _1654 / 3;\n                vec2 param_31 = _1615.xy + (vec2(float(_1654 - (_1685 * 3)), float(_1685)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1681.x), 0.5 - (0.5 * _1681.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1311 + 7;\n            vec4 _1715 = fa_light_texel(param_33);\n            if (_1715.z > 0.5)\n            {\n                int param_34 = _1311 + 2;\n                int param_35 = _1311 + 4;\n                int param_36 = _1311 + 5;\n                vec2 param_37 = _1715.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1315 && _1567)\n            {\n                int param_42 = _1311 + 6;\n                vec4 _1762 = fa_light_texel(param_42);\n                int param_43 = _1311 + 7;\n                vec4 _1767 = fa_light_texel(param_43);\n                bool _1770 = _1762.z > 0.5;\n                bool _1777;\n                if (!_1770)\n                {\n                    _1777 = _1767.z > 0.5;\n                }\n                else\n                {\n                    _1777 = _1770;\n                }\n                if (_1777)\n                {\n                    int param_44 = _1311 + 2;\n                    vec4 _1784 = fa_light_texel(param_44);\n                    vec3 _1788 = normalize(_1784.xyz);\n                    int param_45 = _1311 + 4;\n                    vec4 _1793 = fa_light_texel(param_45);\n                    int param_46 = _1311 + 5;\n                    vec4 _1798 = fa_light_texel(param_46);\n                    if (_1770)\n                    {\n                        vec3 _1806 = -to_light;\n                        float _1813 = _1784.w;\n                        float _1829 = 0.5 / max(dot(_1806, _1788) * (sqrt(max(1.0 - (_1813 * _1813), 0.0)) / max(_1813, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1762.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1806, _1793.xyz) * _1829), 0.5 - (dot(_1806, _1798.xyz) * _1829));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1767.z > 0.5)\n                    {\n                        vec2 param_49 = _1767.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1788;\n                        vec3 param_52 = _1793.xyz;\n                        vec3 param_53 = _1798.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _15804 = _1324.xyz * atten;\n    if (_1315)\n    {\n        _15804 *= fa_light_tint;\n    }\n    int _1898;\n    if (_1339)\n    {\n        _1898 = 0;\n    }\n    else\n    {\n        _1898 = ((_1327 > 1.5) && (_1327 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _15804, atten, 1.0, dist, _1898);\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2642;\n    if (i == 0)\n    {\n        _2642 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2660;\n        if (i == 1)\n        {\n            _2660 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2668;\n            if (i == 2)\n            {\n                _2668 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2668 = fa_shadows[24].w;\n            }\n            _2660 = _2668;\n        }\n        _2642 = _2660;\n    }\n    return _2642;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3110 = fa_vsm_texel(param);\n    int _3113 = entry & 3;\n    float _3116;\n    if (_3113 == 0)\n    {\n        _3116 = _3110.x;\n    }\n    else\n    {\n        float _3124;\n        if (_3113 == 1)\n        {\n            _3124 = _3110.y;\n        }\n        else\n        {\n            float _3132;\n            if (_3113 == 2)\n            {\n                _3132 = _3110.z;\n            }\n            else\n            {\n                _3132 = _3110.w;\n            }\n            _3124 = _3132;\n        }\n        _3116 = _3124;\n    }\n    return _3116;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3159 = 0.125 * exp2(float(level));\n    float _3165 = exp2(float(got - level));\n    float _3188 = _3159 * _3165;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3159)) + vec2(0.5))) / vec2(_3165)) * _3188), _3188, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3207 = 0.125 * exp2(float(level));\n    vec2 _3216 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3207));\n    float _3218 = _3216.x;\n    bool _3219 = _3218 < 0.0;\n    bool _3226;\n    if (!_3219)\n    {\n        _3226 = _3216.y < 0.0;\n    }\n    else\n    {\n        _3226 = _3219;\n    }\n    bool _3233;\n    if (!_3226)\n    {\n        _3233 = _3218 >= 64.0;\n    }\n    else\n    {\n        _3233 = _3226;\n    }\n    bool _3240;\n    if (!_3233)\n    {\n        _3240 = _3216.y >= 64.0;\n    }\n    else\n    {\n        _3240 = _3233;\n    }\n    if (_3240)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3256 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3216)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3256.y * 64) + _3256.x;\n    float _3268 = fa_vsm_entry(param, param_1);\n    if (_3268 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3280 = (int(_3268 + 0.5) >> 14) & 15;\n    if (_3280 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3280;\n        vec2 param_4 = _3216;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3268);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3216 * _3207), _3207, _3268);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3317 = int(found.w + 0.5);\n    int _3325 = (_3317 & 16383) - 1;\n    int _3331 = int(fa_shadows[44].w + 0.5);\n    float _3335 = found.z * 0.0078125;\n    float _3340;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3340 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3340 = found.z * 0.01171875;\n    }\n    float _3353 = _3340 * b.z;\n    int _3379 = _3325 / _3331;\n    vec2 _3390 = vec2(float(_3325 - (_3379 * _3331)), float(_3379)) * 136.0;\n    uv = ((_3390 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3353)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3390 + vec2(0.5)) / fa_shadows[46].xy, (_3390 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3424 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3429;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3429 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3429 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3353)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3429 * (1.0 + (0.5 * b.w))) / _3424), _3335, _3424, ((_3335 * min(b.w, 3.0)) * 0.5) / _3424);\n    fa_vsm_fresh = float(_3317 >> 18);\n    return (_3317 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2957 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2962 = clamp(dot(n, l), 0.0, 1.0);\n    float _2968 = sqrt(1.0 - (_2962 * _2962));\n    float _2976 = min(_2968 / max(_2962, 0.20000000298023223876953125), 4.0);\n    float _2981;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2981 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2981 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _3006 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2981 * _2968)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _3006.xy;\n    z = vec4(0.0);\n    float _3014 = _3006.x;\n    bool _3017 = _3014 < rect.x;\n    bool _3026;\n    if (!_3017)\n    {\n        _3026 = _3014 > rect.z;\n    }\n    else\n    {\n        _3026 = _3017;\n    }\n    bool _3035;\n    if (!_3026)\n    {\n        _3035 = _3006.y < rect.y;\n    }\n    else\n    {\n        _3035 = _3026;\n    }\n    bool _3044;\n    if (!_3035)\n    {\n        _3044 = _3006.y > rect.w;\n    }\n    else\n    {\n        _3044 = _3035;\n    }\n    bool _3051;\n    if (!_3044)\n    {\n        _3051 = _3006.z > 1.0;\n    }\n    else\n    {\n        _3051 = _3044;\n    }\n    if (_3051)\n    {\n        return false;\n    }\n    float _3060;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3060 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3060 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_3006.z - ((_3060 * (1.0 + (0.5 * _2976))) / _2957), fa_shadows[ci * 1 + 20].x, _2957, ((fa_shadows[ci * 1 + 20].x * min(_2976, 3.0)) * 0.5) / _2957);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2701 = fa_shadow_depth(param, param_1);\n    float _2705;\n    if (conv.x < 0.5)\n    {\n        _2705 = _2701;\n    }\n    else\n    {\n        _2705 = (conv.y * conv.z) / (conv.z - (_2701 * (conv.z - conv.y)));\n    }\n    return _2705;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2603;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2603 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2603 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2603, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2751 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2757 = vec2(cos(_2751), sin(_2751));\n    vec2 dir = _2757;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2766;\n        if (k < 0.0)\n        {\n            _2766 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2766 = k;\n        }\n        float _2788 = clamp((_2766 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2806 = sqrt((float(i) + 0.5) * 0.0625) * _2788;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2806));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2820 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2820 < (zr - (_2806 * plane)))\n            {\n                sum += _2820;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2848 = sum / cnt;\n        float _2858;\n        if (k < 0.0)\n        {\n            _2858 = (-k) / max(_2848, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2858 = k;\n        }\n        fa_shadow_want = ((max(zr - _2848, 0.0) * unit) * _2858) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2757;\n    }\n    float lit = 0.0;\n    int _2892 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2892; i_1++)\n    {\n        float _2911 = sqrt((float(i_1) + 0.5) / float(_2892)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2911));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2911 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2892);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4413 = int(fa_shadows[25].x + 0.5);\n    if (_4413 < 1)\n    {\n        return 1.0;\n    }\n    bool _4422 = fa_shadows[29].y > 0.5;\n    float _4432 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4435;\n    if (_4422)\n    {\n        _4435 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4413 - 1;\n        _4435 = fa_shadow_split_at(param);\n    }\n    if (_4432 > _4435)\n    {\n        return 1.0;\n    }\n    int _4457 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4422)\n    {\n        int _4474 = int(fa_shadows[45].w + 0.5);\n        float _4489 = log2(max(((fa_shadows[45].x * _4432) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4494 = clamp(int(floor(_4489)), 0, _4474);\n        own = _4494;\n        if (((fa_shadows[25].y > 0.0) && (_4489 > 0.0)) && (_4494 < _4474))\n        {\n            t = clamp((fract(_4489) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4519 = (_4457 == 2) && (own < _4474);\n        wide = _4519;\n        int _4521;\n        if (_4519)\n        {\n            _4521 = min((own + 2), _4474);\n        }\n        else\n        {\n            _4521 = own;\n        }\n        m = _4521;\n        end = _4474 + 1;\n        tries = _4474 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4537 = _4413 > 1;\n        bool _4544;\n        if (_4537)\n        {\n            _4544 = _4432 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4544 = _4537;\n        }\n        if (_4544)\n        {\n            m = 1;\n        }\n        bool _4548 = _4413 > 2;\n        bool _4555;\n        if (_4548)\n        {\n            _4555 = _4432 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4555 = _4548;\n        }\n        if (_4555)\n        {\n            m = 2;\n        }\n        bool _4559 = _4413 > 3;\n        bool _4566;\n        if (_4559)\n        {\n            _4566 = _4432 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4566 = _4559;\n        }\n        if (_4566)\n        {\n            m = 3;\n        }\n        int _4570 = min(_4413, 4);\n        end = _4570;\n        tries = _4570;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4422)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4606 = clamp(dot(n, l), 0.0, 1.0);\n        float _4612 = sqrt(1.0 - (_4606 * _4606));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4612, min(_4612 / max(_4606, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4705;\n    int _4776;\n    float _4804;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4422)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4659 = fa_vsm_page_at(param_1, param_2);\n            float _4661 = _4659.w;\n            bool _4662 = _4661 >= 0.0;\n            has = _4662;\n            none = (_4661 > (-1.5)) && (!_4662);\n            if (_4662)\n            {\n                vec4 param_3 = _4659;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4682 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4682;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4698 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4698;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4705 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4705 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4457;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4705;\n            float _4747 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4747;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4776 = end;\n            }\n            else\n            {\n                _4776 = m + 1;\n            }\n            m = _4776;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4422)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4804 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4804 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4823 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4804, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4432 - (fa_shadow_split_at(param_29) - _4823)) / _4823, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4422)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4422)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4872 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4432 - (fa_shadows[24].x - _4872)) / _4872, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4893;\n        if ((found + 1) < _4413)\n        {\n            _4893 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4893 = 1.0;\n        }\n        s = mix(s, _4893, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5083 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5089;\n    if (_5083)\n    {\n        _5089 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5089 = _5083;\n    }\n    if (_5089)\n    {\n        float _5103 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5111 = vec4(fa_world_pos, 1.0);\n        float _5117 = dot(fa_mesh_fs_params[28], _5111);\n        if (_5117 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5136 = vec2(dot(fa_mesh_fs_params[26], _5111), dot(fa_mesh_fs_params[27], _5111)) / vec2(_5117);\n            float _5141 = (_5136.x * 0.5) + 0.5;\n            float _5145;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5145 = (_5136.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5145 = 0.5 - (_5136.y * 0.5);\n            }\n            bool _5161 = _5141 >= 0.0;\n            bool _5167;\n            if (_5161)\n            {\n                _5167 = _5141 < 1.0;\n            }\n            else\n            {\n                _5167 = _5161;\n            }\n            bool _5173;\n            if (_5167)\n            {\n                _5173 = _5145 >= 0.0;\n            }\n            else\n            {\n                _5173 = _5167;\n            }\n            bool _5179;\n            if (_5173)\n            {\n                _5179 = _5145 < 1.0;\n            }\n            else\n            {\n                _5179 = _5173;\n            }\n            if (_5179)\n            {\n                ivec2 _5195 = clamp(ivec2(vec2(_5141, _5145) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _5203 = texelFetch(fa_screen_tex_fa_shadow_smp, _5195, 0);\n                bool _5206 = _5203.w > 0.5;\n                bool _5222;\n                if (_5206)\n                {\n                    _5222 = abs(_5103 - _5203.x) <= (((0.00200000009499490261077880859375 * _5103) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5222 = _5206;\n                }\n                if (_5222)\n                {\n                    rt_hit = true;\n                    rt_vis = _5203.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5242 = texelFetch(fa_screen_tex_fa_shadow_smp, _5195 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5243 = _5242.x;\n                        if (_5243 < 16777214.0)\n                        {\n                            float param = _5243;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5256 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5256)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5269 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5269;\n    }\n    if (rt_hit)\n    {\n        float _5274;\n        if (_5256)\n        {\n            _5274 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5274 = rt_vis;\n        }\n        return _5274;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5292 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5299 = texelFetch(fa_screen_tex_fa_shadow_smp, _5292, 0);\n    bool _5302 = _5299.w > 0.5;\n    bool _5312;\n    if (_5302)\n    {\n        _5312 = abs(d - _5299.x) <= tol;\n    }\n    else\n    {\n        _5312 = _5302;\n    }\n    if (_5312)\n    {\n        best = min(best, mod(floor(_5299.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5292;\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3488 = int(face.y + 0.5);\n    int _3499 = 32 >> _3488;\n    int _3502 = 32 >> ((want < _3488) ? _3488 : want);\n    int n = _3502;\n    vec2 _3514 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3526 = ivec2(clamp(floor(_3514 * float(_3502)), vec2(0.0), vec2(float(_3502 - 1))));\n    ivec2 page = _3526;\n    int _3544 = (((((_3499 * _3499) - (_3502 * _3502)) * 4) / 3) + (_3526.y * _3502)) + _3526.x;\n    int param = int(face.x + 0.5) + (_3544 >> 2);\n    vec4 _3554 = fa_light_texel(param);\n    int _3557 = _3544 & 3;\n    float _3561;\n    if (_3557 == 0)\n    {\n        _3561 = _3554.x;\n    }\n    else\n    {\n        float _3569;\n        if (_3557 == 1)\n        {\n            _3569 = _3554.y;\n        }\n        else\n        {\n            float _3577;\n            if (_3557 == 2)\n            {\n                _3577 = _3554.z;\n            }\n            else\n            {\n                _3577 = _3554.w;\n            }\n            _3569 = _3577;\n        }\n        _3561 = _3569;\n    }\n    if (_3561 < 0.5)\n    {\n        return -1;\n    }\n    int _3596 = int(_3561 + 0.5);\n    int _3600 = (_3596 >> 14) & 15;\n    int _3602 = 32 >> _3600;\n    n = _3602;\n    float _3605 = float(_3602);\n    page = ivec2(clamp(floor(_3514 * _3605), vec2(0.0), vec2(float(_3602 - 1))));\n    int _3617 = (_3596 & 16383) - 1;\n    int _3622 = int(fa_shadows[44].w + 0.5);\n    float _3633 = ((2.0 * face.z) * q.z) / (_3605 * 128.0);\n    float _3638;\n    if (biases.y > 0.0)\n    {\n        _3638 = biases.y;\n    }\n    else\n    {\n        _3638 = 1.5 * _3633;\n    }\n    vec3 _3652 = q + (dq * _3638);\n    float _3660 = _3652.z;\n    int _3680 = _3617 / _3622;\n    vec2 _3690 = vec2(float(_3617 - (_3680 * _3622)), float(_3680)) * 136.0;\n    uv = ((_3690 + vec2(4.0)) + clamp(((((_3652.xy / vec2((2.0 * face.z) * max(_3660, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3690 + vec2(0.5)) / fa_shadows[46].xy, (_3690 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3720;\n    if (biases.x > 0.0)\n    {\n        _3720 = biases.x;\n    }\n    else\n    {\n        _3720 = 1.5 * _3633;\n    }\n    z = vec4(_3660 - (_3720 * (1.0 + (0.5 * biases.z))), _3633, (_3633 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3596 >> 18);\n    return _3600;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3754 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3761;\n    if (!_3754)\n    {\n        _3761 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3761 = _3754;\n    }\n    if (_3761)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3774 = fa_light_texel(param);\n    float _3775 = _3774.x;\n    if (_3775 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3784 = int(_3775 + 0.5);\n    int param_1 = _3784;\n    vec4 _3788 = fa_light_texel(param_1);\n    int param_2 = _3784 + 1;\n    vec4 _3793 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3796 = _3788.y;\n    if (_3796 > 0.0)\n    {\n        float _3813 = 1.0 - smoothstep(0.75 * _3796, _3796, length(world - fa_shadows[27].xyz));\n        fade = _3813;\n        if (_3813 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3821 = _3788.x;\n    bool _3822 = _3821 > 2.5;\n    int face = 0;\n    bool _3826 = _3821 > 3.5;\n    bool _3838;\n    if (!_3826)\n    {\n        bool _3831 = !_3822;\n        bool _3837;\n        if (_3831)\n        {\n            _3837 = _3821 > 1.5;\n        }\n        else\n        {\n            _3837 = _3831;\n        }\n        _3838 = _3837;\n    }\n    else\n    {\n        _3838 = _3826;\n    }\n    if (_3838)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3852 = clamp(dot(n, l), 0.0, 1.0);\n    float _3858 = sqrt(1.0 - (_3852 * _3852));\n    int _3863 = int(_3788.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3822)\n    {\n        int param_4 = _3784 + 2;\n        vec4 _3882 = fa_light_texel(param_4);\n        int param_5 = (_3784 + 3) + face;\n        vec4 _3889 = fa_light_texel(param_5);\n        if (_3889.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3900 = world - lpos;\n        vec3 axis;\n        if (_3826)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3900;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3858;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3784 + 4;\n            vec3 _3930 = fa_light_texel(param_12).xyz;\n            int param_13 = _3784 + 5;\n            vec3 _3936 = fa_light_texel(param_13).xyz;\n            int param_14 = _3784 + 6;\n            vec3 _3942 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3900, _3930), dot(_3900, _3936), dot(_3900, _3942));\n            vec3 _3962 = vec3(dot(n, _3930), dot(n, _3936), dot(n, _3942));\n            axis = _3962;\n            dq = _3962 * _3858;\n        }\n        planes = _3882.xy;\n        bool _3972 = q.z < _3882.x;\n        bool _3981;\n        if (!_3972)\n        {\n            _3981 = q.z > planes.y;\n        }\n        else\n        {\n            _3981 = _3972;\n        }\n        bool _3994;\n        if (!_3981)\n        {\n            _3994 = abs(q.x) > (_3882.w * q.z);\n        }\n        else\n        {\n            _3994 = _3981;\n        }\n        bool _4007;\n        if (!_3994)\n        {\n            _4007 = abs(q.y) > (_3882.w * q.z);\n        }\n        else\n        {\n            _4007 = _3994;\n        }\n        if (_4007)\n        {\n            return 1.0;\n        }\n        float _4014 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3793.xy, min(sqrt(1.0 - (_4014 * _4014)) / max(abs(dot(n, _3900)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3889.xy, _3882.w, 0.0);\n        int _4087 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3882.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3793.z)), int(_3889.z + 0.5), 5);\n        own = _4087;\n        bool _4092 = (_3863 == 2) && (_4087 < 5);\n        wide = _4092;\n        tries = _4092 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4101 = (_3784 + 2) + (face * 6);\n        int param_15 = _4101;\n        int param_16 = _4101 + 1;\n        int param_17 = _4101 + 3;\n        vec4 _4115 = fa_light_texel(param_17);\n        int param_18 = _4101 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4101 + 5;\n        vec4 _4124 = fa_light_texel(param_19);\n        float _4136 = _4124.x * max(dot(_4115, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4153 = clamp(dot(n, _4115.xyz), -1.0, 1.0);\n        float _4172 = min(sqrt(1.0 - (_4153 * _4153)) / max(abs(dot(n, world - lpos)) / max(dot(_4115, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4175 = _3793.y;\n        float _4177;\n        if (_4175 > 0.0)\n        {\n            _4177 = _4175;\n        }\n        else\n        {\n            _4177 = 1.5 * _4136;\n        }\n        vec4 _4197 = vec4(world + (n * (_4177 * _3858)), 1.0);\n        float _4201 = dot(_4115, _4197);\n        if (_4201 < _4124.y)\n        {\n            return 1.0;\n        }\n        vec2 _4218 = vec2(dot(fa_light_texel(param_15), _4197), dot(fa_light_texel(param_16), _4197)) / vec2(_4201);\n        uv = _4218;\n        bool _4223 = _4218.x < rect.x;\n        bool _4232;\n        if (!_4223)\n        {\n            _4232 = uv.x > rect.z;\n        }\n        else\n        {\n            _4232 = _4223;\n        }\n        bool _4241;\n        if (!_4232)\n        {\n            _4241 = uv.y < rect.y;\n        }\n        else\n        {\n            _4241 = _4232;\n        }\n        bool _4250;\n        if (!_4241)\n        {\n            _4250 = uv.y > rect.w;\n        }\n        else\n        {\n            _4250 = _4241;\n        }\n        if (_4250)\n        {\n            return 1.0;\n        }\n        float _4256 = _3793.x;\n        float _4258;\n        if (_4256 > 0.0)\n        {\n            _4258 = _4256;\n        }\n        else\n        {\n            _4258 = 1.5 * _4136;\n        }\n        z = vec4(_4201 - (_4258 * (1.0 + (0.5 * _4172))), _4136, (_4136 * min(_4172, 3.0)) * 0.5, 0.0);\n        planes = _4124.yz;\n    }\n    float s = -1.0;\n    int _4298;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4330;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3822)\n        {\n            if (wide)\n            {\n                _4298 = min((own + 2), 5);\n            }\n            else\n            {\n                _4298 = own;\n            }\n            int param_20 = _4298;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4319 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4319;\n            if (_4319 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4330 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4330 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3863;\n        float param_37 = _3788.w;\n        float param_38 = _4330;\n        float _4373 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4373 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4373;\n        if (_3822)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4393;\n    if (s < 0.0)\n    {\n        _4393 = 1.0;\n    }\n    else\n    {\n        _4393 = mix(1.0, s, fade);\n    }\n    return _4393;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5675 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5681;\n    if (_5675)\n    {\n        _5681 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5681 = _5675;\n    }\n    bool _5687;\n    if (_5681)\n    {\n        _5687 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5687 = _5681;\n    }\n    if (_5687)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5699 = fa_light_texel(param);\n        float _5700 = _5699.z;\n        if (_5700 > 0.5)\n        {\n            traced = true;\n            float _5713 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5718 = fa_rt_slope;\n            float _5719 = ((0.00200000009499490261077880859375 * _5713) + 0.00999999977648258209228515625) + _5718;\n            vec4 _5725 = vec4(world, 1.0);\n            float _5730 = dot(fa_mesh_fs_params[28], _5725);\n            if (_5730 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5747 = vec2(dot(fa_mesh_fs_params[26], _5725), dot(fa_mesh_fs_params[27], _5725)) / vec2(_5730);\n                float _5752 = (_5747.x * 0.5) + 0.5;\n                float _5756;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5756 = (_5747.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5756 = 0.5 - (_5747.y * 0.5);\n                }\n                bool _5772 = _5752 >= 0.0;\n                bool _5778;\n                if (_5772)\n                {\n                    _5778 = _5752 < 1.0;\n                }\n                else\n                {\n                    _5778 = _5772;\n                }\n                bool _5784;\n                if (_5778)\n                {\n                    _5784 = _5756 >= 0.0;\n                }\n                else\n                {\n                    _5784 = _5778;\n                }\n                bool _5790;\n                if (_5784)\n                {\n                    _5790 = _5756 < 1.0;\n                }\n                else\n                {\n                    _5790 = _5784;\n                }\n                if (_5790)\n                {\n                    ivec2 _5797 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5808 = clamp(ivec2(vec2(_5752, _5756) * fa_mesh_fs_params[24].zw), ivec2(0), _5797 - ivec2(1));\n                    bool _5811 = _5700 < 1.5;\n                    float _5812;\n                    if (_5811)\n                    {\n                        _5812 = 1.0;\n                    }\n                    else\n                    {\n                        _5812 = (_5700 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5826 = texelFetch(fa_screen_tex_fa_shadow_smp, _5808, 0);\n                    bool _5829 = _5826.w > 0.5;\n                    bool _5839;\n                    if (_5829)\n                    {\n                        _5839 = abs(_5713 - _5826.x) <= _5719;\n                    }\n                    else\n                    {\n                        _5839 = _5829;\n                    }\n                    if (_5839)\n                    {\n                        best = mod(floor(_5826.z / _5812), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5808;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5808 + ivec2(-1);\n                        ivec2 param_2 = _5797;\n                        float param_3 = _5713;\n                        float param_4 = _5719;\n                        float param_5 = _5812;\n                        float param_6 = best;\n                        float _5864 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5864;\n                        ivec2 param_7 = _5808 + ivec2(0, -1);\n                        ivec2 param_8 = _5797;\n                        float param_9 = _5713;\n                        float param_10 = _5719;\n                        float param_11 = _5812;\n                        float param_12 = _5864;\n                        float _5878 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5878;\n                        ivec2 param_13 = _5808 + ivec2(1, -1);\n                        ivec2 param_14 = _5797;\n                        float param_15 = _5713;\n                        float param_16 = _5719;\n                        float param_17 = _5812;\n                        float param_18 = _5878;\n                        float _5892 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5892;\n                        ivec2 param_19 = _5808 + ivec2(-1, 0);\n                        ivec2 param_20 = _5797;\n                        float param_21 = _5713;\n                        float param_22 = _5719;\n                        float param_23 = _5812;\n                        float param_24 = _5892;\n                        float _5906 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5906;\n                        ivec2 param_25 = _5808 + ivec2(1, 0);\n                        ivec2 param_26 = _5797;\n                        float param_27 = _5713;\n                        float param_28 = _5719;\n                        float param_29 = _5812;\n                        float param_30 = _5906;\n                        float _5920 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5920;\n                        ivec2 param_31 = _5808 + ivec2(-1, 1);\n                        ivec2 param_32 = _5797;\n                        float param_33 = _5713;\n                        float param_34 = _5719;\n                        float param_35 = _5812;\n                        float param_36 = _5920;\n                        float _5934 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5934;\n                        ivec2 param_37 = _5808 + ivec2(0, 1);\n                        ivec2 param_38 = _5797;\n                        float param_39 = _5713;\n                        float param_40 = _5719;\n                        float param_41 = _5812;\n                        float param_42 = _5934;\n                        float _5948 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5948;\n                        ivec2 param_43 = _5808 + ivec2(1);\n                        ivec2 param_44 = _5797;\n                        float param_45 = _5713;\n                        float param_46 = _5719;\n                        float param_47 = _5812;\n                        float param_48 = _5948;\n                        float _5962 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5962;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5981 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5797.x, 0), 0);\n                        float _5985;\n                        if (_5811)\n                        {\n                            _5985 = _5981.y;\n                        }\n                        else\n                        {\n                            float _5993;\n                            if (_5700 < 2.5)\n                            {\n                                _5993 = _5981.z;\n                            }\n                            else\n                            {\n                                _5993 = _5981.w;\n                            }\n                            _5985 = _5993;\n                        }\n                        if (_5985 < 16777214.0)\n                        {\n                            float param_49 = _5985;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _6012 = !traced;\n    bool _6019;\n    if (!_6012)\n    {\n        _6019 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _6019 = _6012;\n    }\n    if (_6019)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _6032 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _6032;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _8163 = fa_mesh_fs_params[24].x < 0.5;\n    bool _8170;\n    if (!_8163)\n    {\n        _8170 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _8170 = _8163;\n    }\n    if (_8170)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _8183 = fa_light_texel(param);\n    float _8184 = _8183.y;\n    float len = _8184;\n    if (_8184 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8194 = fa_mesh_fs_params[71].x > 0.0;\n    bool _8202;\n    if (_8194)\n    {\n        _8202 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _8202 = _8194;\n    }\n    vec4 _8203;\n    if (_8202)\n    {\n        _8203 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _8203 = fa_mesh_fs_params[0];\n    }\n    float _8214 = length(world - _8203.xyz);\n    float _8223 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _8214);\n    if (_8223 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8229 = len;\n    float _8232 = min(_8229, 0.89999997615814208984375 * dist);\n    len = _8232;\n    float _8237 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8214);\n    float _8242 = _8237 + (0.5 * _8232);\n    vec3 _8248 = world + (gn * _8237);\n    float _8250 = fa_shadow_noise();\n    float occ = 0.0;\n    float _8311;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8265 = (float(k) + _8250) * 0.083333335816860198974609375;\n        vec3 _8273 = _8248 + (l * (_8265 * len));\n        vec4 _8279 = vec4(_8273, 1.0);\n        float _8284 = dot(fa_mesh_fs_params[28], _8279);\n        if (_8284 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _8302 = vec2(dot(fa_mesh_fs_params[26], _8279), dot(fa_mesh_fs_params[27], _8279)) / vec2(_8284);\n        float _8306 = _8302.x * 0.5;\n        float _8307 = _8306 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8311 = (_8302.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8311 = 0.5 - (_8302.y * 0.5);\n        }\n        bool _8327 = _8307 < 0.0;\n        bool _8334;\n        if (!_8327)\n        {\n            _8334 = _8307 >= 1.0;\n        }\n        else\n        {\n            _8334 = _8327;\n        }\n        bool _8341;\n        if (!_8334)\n        {\n            _8341 = _8311 < 0.0;\n        }\n        else\n        {\n            _8341 = _8334;\n        }\n        bool _8348;\n        if (!_8341)\n        {\n            _8348 = _8311 >= 1.0;\n        }\n        else\n        {\n            _8348 = _8341;\n        }\n        if (_8348)\n        {\n            break;\n        }\n        vec4 _8372 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_8307, _8311) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_8372.w < 0.5)\n        {\n            continue;\n        }\n        float _8390 = (dot(fa_mesh_fs_params[29].xyz, _8273) + fa_mesh_fs_params[29].w) - _8372.x;\n        if ((_8390 > _8237) && (_8390 < _8242))\n        {\n            occ = max(occ, (1.0 - (_8265 * _8265)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_8307, 0.5 - _8306), min(_8311, 1.0 - _8311))));\n        }\n    }\n    return 1.0 - (occ * _8223);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9088 = fa_baked_keep(param);\n    if (_9088 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _9114 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _15887 = _9114.color;\n    float _15888 = _9114.attenuation;\n    float _15889 = _9114.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _9118 = shadow_always || fa_light_is_area;\n    bool _9125;\n    if (!_9118)\n    {\n        _9125 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _9125 = _9118;\n    }\n    bool _9134;\n    if (!_9125)\n    {\n        _9134 = dot(seen, _9114.direction) > 0.0;\n    }\n    else\n    {\n        _9134 = _9125;\n    }\n    bool _9143;\n    if (!_9134)\n    {\n        _9143 = dot(coat, _9114.direction) > 0.0;\n    }\n    else\n    {\n        _9143 = _9134;\n    }\n    bool _9150;\n    if (_9143)\n    {\n        _9150 = _9114.type == 0;\n    }\n    else\n    {\n        _9150 = _9143;\n    }\n    if (_9150 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _9114.direction;\n        float _9161 = fa_shadow_factor(param_5, param_6);\n        _15889 = _9161;\n        _15887 = (_15887 * _9161) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9178;\n        if (_9143)\n        {\n            _9178 = _9114.type != 0;\n        }\n        else\n        {\n            _9178 = _9143;\n        }\n        bool _9184;\n        if (_9178)\n        {\n            _9184 = _15888 > 0.0;\n        }\n        else\n        {\n            _9184 = _9178;\n        }\n        if (_9184)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _9114.direction;\n            float _9203 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _15889 = _9203;\n            _15887 = (_15887 * _9203) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9222;\n    if (_9143)\n    {\n        _9222 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _9222 = _9143;\n    }\n    bool _9228;\n    if (_9222)\n    {\n        _9228 = _15888 > 0.0;\n    }\n    else\n    {\n        _9228 = _9222;\n    }\n    if (_9228)\n    {\n        float _9235;\n        if (_9114.type == 0)\n        {\n            _9235 = 1000000000.0;\n        }\n        else\n        {\n            _9235 = _9114._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _9114.direction;\n        float param_18 = _9235;\n        float _9253 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _15889 *= _9253;\n        _15887 *= _9253;\n    }\n    float _9266 = _15888;\n    float _9267 = _9266 * _9088;\n    _15888 = _9267;\n    vec3 _9271 = _15887;\n    vec3 _9272 = _9271 * _9088;\n    _15887 = _9272;\n    return LightSample(_9114.direction, _9272, _9267, _15889, _9114._distance, _9114.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _9343 = v - (n * dot(v, n));\n    vec3 t = _9343;\n    float _9347 = dot(_9343, _9343);\n    float l2 = _9347;\n    if (_9347 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _9357;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9357 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9357 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _9357;\n        l2 = dot(_9357, _9357);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9744;\n    if ((j == 0) || (j == 7))\n    {\n        _9744 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9754;\n        if ((j == 3) || (j == 4))\n        {\n            _9754 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9754 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9744 = _9754;\n    }\n    float _9775;\n    if ((j == 1) || (j == 2))\n    {\n        _9775 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9784;\n        if ((j == 5) || (j == 6))\n        {\n            _9784 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9784 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9775 = _9784;\n    }\n    return (pc + (ex * _9744)) + (ey * _9775);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _9392 = dot(a, a);\n    float _9396 = dot(b, b);\n    if ((_9392 < 1.0000000195414813782625560981111e-24) || (_9396 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9410 = a * inversesqrt(_9392);\n    vec3 _9415 = b * inversesqrt(_9396);\n    float _9419 = dot(_9410, _9415);\n    float _9422 = abs(_9419);\n    float g = (((((((((((0.0416471660137176513671875 * _9422) - 0.1924748718738555908203125) * _9422) + 0.4179156124591827392578125) * _9422) - 0.616057217121124267578125) * _9422) + 0.777722418308258056640625) * _9422) - 0.999542415142059326171875) * _9422) + 1.570791721343994140625;\n    if (_9419 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_9419 * _9419), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9410, _9415) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _9479 = a.z > 0.0;\n    bool _9483 = b.z > 0.0;\n    if (_9479 && _9483)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9479 != _9483)\n        {\n            vec3 _9518 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9518.z = 0.0;\n            if (_9479)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _9518;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9518;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _9518;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9518;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9567 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9593 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9619 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9645 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9567;\n    vec3 param_1 = _9593;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9593;\n    vec3 param_7 = _9619;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9619;\n    vec3 param_13 = _9645;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9645;\n    vec3 param_19 = _9567;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9813 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9831;\n    for (int k = 0; k < (2 * _9813); k++)\n    {\n        bool _9828 = k >= _9813;\n        if (_9828)\n        {\n            _9831 = k - _9813;\n        }\n        else\n        {\n            _9831 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9813 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9877 = 2 * _9831;\n            int param_4 = _9877 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9877 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9877 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9914 = bvec4(_9828);\n        vec4 param_16 = vec4(_9914.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9914.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9914.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9914.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9925 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9828)\n        {\n            vec2 _16224 = sum;\n            _16224.y = _16224.y + _9925;\n            sum = _16224;\n        }\n        else\n        {\n            vec2 _16227 = sum;\n            _16227.x = _16227.x + _9925;\n            sum = _16227;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9949 = fa_light_base(param);\n    int param_1 = _9949;\n    int param_2 = _9949 + 1;\n    int param_3 = _9949 + 2;\n    int param_4 = _9949 + 4;\n    vec4 _9971 = fa_light_texel(param_4);\n    int param_5 = _9949 + 5;\n    vec4 _9976 = fa_light_texel(param_5);\n    int param_6 = _9949 + 6;\n    vec4 _9981 = fa_light_texel(param_6);\n    float _9982 = _9981.w;\n    vec3 _9987 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9989 = _9982 < 1.5;\n    bool _9996;\n    if (_9989)\n    {\n        _9996 = dot(normalize(fa_light_texel(param_3).xyz), _9987) >= 0.0;\n    }\n    else\n    {\n        _9996 = _9989;\n    }\n    if (_9996)\n    {\n        return vec3(0.0);\n    }\n    bool _10005 = (_9982 > 0.5) && _9989;\n    float _10009 = _10005 ? 1.0539000034332275390625 : 1.0;\n    vec3 _10012 = _9971.xyz;\n    float _10014 = _9971.w;\n    vec3 _10020 = _9976.xyz;\n    float _10022 = _9976.w;\n    vec3 up = _10020 * (_10022 * _10009);\n    float _10028;\n    if (_10005)\n    {\n        _10028 = (3.1415927410125732421875 * _10014) * _10014;\n    }\n    else\n    {\n        _10028 = (4.0 * _10014) * _10022;\n    }\n    if (_9982 > 1.5)\n    {\n        vec3 _10054 = cross(_10012, -_9987);\n        vec3 perp = _10054;\n        float _10058 = dot(_10054, _10054);\n        vec3 _10061;\n        if (_10058 > 1.0000000133514319600180897396058e-10)\n        {\n            _10061 = perp * inversesqrt(_10058);\n        }\n        else\n        {\n            _10061 = _10020;\n        }\n        perp = _10061;\n        up = _10061 * _10022;\n    }\n    float _10082 = max(_10028, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _10092 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _10092;\n    vec3 param_10 = n;\n    vec3 param_11 = _9987;\n    vec3 param_12 = _10092;\n    vec3 param_13 = n;\n    vec3 param_14 = _10012 * (_10014 * _10009);\n    vec3 param_15 = _10092;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _10123 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _10123;\n    vec2 param_21 = _10123 + vec2(64.0, 0.0);\n    vec4 _10133 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9982;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _10145 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10145.x) + (((f0 * _10133.x) + ((vec3(f90) - f0) * _10133.y)) * _10145.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9987, _9987)) + _10082) / _10082) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7774 = 1.0 / alpha;\n    return ((2.0 + _7774) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7774)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7809 = max(dot(L.nc, l), 0.0);\n    float _7815 = max(dot(L.nc, h), 0.0);\n    float _7824 = ((_7815 * _7815) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7824) * _7824)) * (0.5 / max(mix((2.0 * _7809) * L.coat_ndv, _7809 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7809)) * _7809;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _10182;\n    if (L.sheen_on)\n    {\n        _10182 = L.sheen_scale;\n    }\n    else\n    {\n        _10182 = 1.0;\n    }\n    vec3 result = base * (L.keep * _10182);\n    vec3 _10195 = normalize(l + v);\n    int param = li;\n    vec3 _10206 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10215 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10195), 0.0);\n        float param_3 = _10215;\n        float param_4 = ndv;\n        result += ((L.sheen * _10206) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10215)) * _10215) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _10195;\n        float param_8 = max(dot(v, _10195), 0.0);\n        result += (_10206 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7677 = tdh / at;\n    float _7681 = bdh / ab;\n    float _7693 = ((_7677 * _7677) + (_7681 * _7681)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7693) * _7693);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7877 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7881 = max(_7877 * 0.25, 1.0);\n    float _7903 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7907 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7903) * pow(sqrt(max(1.0 - (_7903 * _7903), 0.0)), _7877)) * (_7877 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7907) * pow(sqrt(max(1.0 - (_7907 * _7907), 0.0)), _7881)) * (_7881 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7954 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7967 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8033 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _8033) * _8033);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7967 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7954);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7967;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7967 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7954, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7954));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(ivec2 p, ivec2 size, float d)\n{\n    ivec2 _5333 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5340 = texelFetch(fa_screen_tex_fa_shadow_smp, _5333, 0);\n    float _5346 = abs(d - _5340.x);\n    if ((_5340.w > 0.5) && (_5346 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5346;\n        fa_rt_many_px = _5333;\n    }\n}\n\nvec3 fa_rt_many(vec3 world, vec3 diffuse_color, vec3 spec_color)\n{\n    vec4 _5363 = vec4(world, 1.0);\n    vec2 _5382 = vec2(dot(fa_mesh_fs_params[26], _5363), dot(fa_mesh_fs_params[27], _5363)) / vec2(max(dot(fa_mesh_fs_params[28], _5363), 9.9999997473787516355514526367188e-05));\n    float _5391;\n    if (fa_mesh_fs_params[24].y > 0.5)\n    {\n        _5391 = (_5382.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5391 = 0.5 - (_5382.y * 0.5);\n    }\n    ivec2 _5409 = ivec2(fa_mesh_fs_params[24].zw);\n    ivec2 _5420 = clamp(ivec2(vec2((_5382.x * 0.5) + 0.5, _5391) * fa_mesh_fs_params[24].zw), ivec2(0), _5409 - ivec2(1));\n    float _5429 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    ivec2 param = _5420;\n    ivec2 param_1 = _5409;\n    float param_2 = _5429;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5429)))\n    {\n        ivec2 param_3 = _5420 + ivec2(-1, 0);\n        ivec2 param_4 = _5409;\n        float param_5 = _5429;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        ivec2 param_6 = _5420 + ivec2(1, 0);\n        ivec2 param_7 = _5409;\n        float param_8 = _5429;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        ivec2 param_9 = _5420 + ivec2(0, -1);\n        ivec2 param_10 = _5409;\n        float param_11 = _5429;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        ivec2 param_12 = _5420 + ivec2(0, 1);\n        ivec2 param_13 = _5409;\n        float param_14 = _5429;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        ivec2 param_15 = _5420 + ivec2(-1);\n        ivec2 param_16 = _5409;\n        float param_17 = _5429;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        ivec2 param_18 = _5420 + ivec2(1, -1);\n        ivec2 param_19 = _5409;\n        float param_20 = _5429;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        ivec2 param_21 = _5420 + ivec2(-1, 1);\n        ivec2 param_22 = _5409;\n        float param_23 = _5429;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        ivec2 param_24 = _5420 + ivec2(1);\n        ivec2 param_25 = _5409;\n        float param_26 = _5429;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        ivec2 param_27 = _5420 + ivec2(-2, 0);\n        ivec2 param_28 = _5409;\n        float param_29 = _5429;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        ivec2 param_30 = _5420 + ivec2(2, 0);\n        ivec2 param_31 = _5409;\n        float param_32 = _5429;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        ivec2 param_33 = _5420 + ivec2(0, -2);\n        ivec2 param_34 = _5409;\n        float param_35 = _5429;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        ivec2 param_36 = _5420 + ivec2(0, 2);\n        ivec2 param_37 = _5409;\n        float param_38 = _5429;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        ivec2 param_39 = _5420 + ivec2(-2);\n        ivec2 param_40 = _5409;\n        float param_41 = _5429;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        ivec2 param_42 = _5420 + ivec2(2, -2);\n        ivec2 param_43 = _5409;\n        float param_44 = _5429;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        ivec2 param_45 = _5420 + ivec2(-2, 2);\n        ivec2 param_46 = _5409;\n        float param_47 = _5429;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        ivec2 param_48 = _5420 + ivec2(2);\n        ivec2 param_49 = _5409;\n        float param_50 = _5429;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        ivec2 param_51 = _5420 + ivec2(-3, 0);\n        ivec2 param_52 = _5409;\n        float param_53 = _5429;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        ivec2 param_54 = _5420 + ivec2(3, 0);\n        ivec2 param_55 = _5409;\n        float param_56 = _5429;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        ivec2 param_57 = _5420 + ivec2(0, -3);\n        ivec2 param_58 = _5409;\n        float param_59 = _5429;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        ivec2 param_60 = _5420 + ivec2(0, 3);\n        ivec2 param_61 = _5409;\n        float param_62 = _5429;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return vec3(0.0);\n    }\n    int _5643 = _5409.x;\n    return (diffuse_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(2 * _5643, 0), 0).xyz) + (spec_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(_5643, 0), 0).yzw);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6942 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6945 = _6942.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6945 * _6945, exp2((-9.27999973297119140625) * ndv)) * _6945) + _6942.y)) + _6942.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6377 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6384 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6391 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6397 = dot(bx.xyz, d);\n    float _6401 = dot(by.xyz, d);\n    float _6405 = dot(bz.xyz, d);\n    float _6411;\n    if (_6397 > 9.9999999747524270787835121154785e-07)\n    {\n        _6411 = (1.0 - _6377) / _6397;\n    }\n    else\n    {\n        float _6425;\n        if (_6397 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6425 = ((-1.0) - _6377) / _6397;\n        }\n        else\n        {\n            _6425 = 1000000015047466219876688855040.0;\n        }\n        _6411 = _6425;\n    }\n    float tx = _6411;\n    float _6442;\n    if (_6401 > 9.9999999747524270787835121154785e-07)\n    {\n        _6442 = (1.0 - _6384) / _6401;\n    }\n    else\n    {\n        float _6455;\n        if (_6401 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6455 = ((-1.0) - _6384) / _6401;\n        }\n        else\n        {\n            _6455 = 1000000015047466219876688855040.0;\n        }\n        _6442 = _6455;\n    }\n    float ty = _6442;\n    float _6471;\n    if (_6405 > 9.9999999747524270787835121154785e-07)\n    {\n        _6471 = (1.0 - _6391) / _6405;\n    }\n    else\n    {\n        float _6484;\n        if (_6405 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6484 = ((-1.0) - _6391) / _6405;\n        }\n        else\n        {\n            _6484 = 1000000015047466219876688855040.0;\n        }\n        _6471 = _6484;\n    }\n    float _6496 = tx;\n    float _6499 = (_6496 > 0.0) ? _6496 : 1000000015047466219876688855040.0;\n    tx = _6499;\n    float _6500 = ty;\n    float _6503 = (_6500 > 0.0) ? _6500 : 1000000015047466219876688855040.0;\n    ty = _6503;\n    float _6513 = min(_6499, min(_6503, (_6471 > 0.0) ? _6471 : 1000000015047466219876688855040.0));\n    if (_6513 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6529 = (fa_world_pos + (d * _6513)) - posw.xyz;\n    vec3 _6534;\n    if (dot(_6529, _6529) > 1.0000000133514319600180897396058e-10)\n    {\n        _6534 = normalize(_6529);\n    }\n    else\n    {\n        _6534 = d;\n    }\n    return _6534;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _6210;\n    if (lv == 0)\n    {\n        _6210 = 0.0;\n    }\n    else\n    {\n        _6210 = res + 2.0;\n    }\n    float _6220;\n    if (lv == 0)\n    {\n        _6220 = 0.0;\n    }\n    else\n    {\n        _6220 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_6210, _6220)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _6266;\n    if (res > 64.5)\n    {\n        _6266 = 5.0;\n    }\n    else\n    {\n        _6266 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6281 = clamp(rough, 0.0, 1.0) * (_6266 - 1.0);\n    int _6288 = int(min(floor(_6281), _6266 - 2.0));\n    float _6293 = _6281 - float(_6288);\n    vec3 param = d;\n    vec2 _6297 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6288;\n    vec2 param_4 = _6297;\n    vec3 _6307 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6293 < 0.00200000009499490261077880859375)\n    {\n        return _6307;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6288 + 1;\n    vec2 param_8 = _6297;\n    return mix(_6307, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_6293));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6560 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6564 = _6560 > 0.0005000000237487256526947021484375;\n    bool _6570;\n    if (_6564)\n    {\n        _6570 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6570 = _6564;\n    }\n    if (_6570)\n    {\n        float _6576 = rough * rough;\n        float _6605 = 0.60000002384185791015625 * _6576;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6576)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6605, 0.0500000007450580596923828125 + _6605, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6576 * 0.60000002384185791015625)) * _6560;\n    }\n    vec4 _6669;\n    vec4 _6690;\n    vec4 _6704;\n    vec4 _6718;\n    vec4 _6732;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6560;\n        bool _6659;\n        if (_6564)\n        {\n            _6659 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6659 = _6564;\n        }\n        bool run = _6659;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6669 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6669 = fa_mesh_fs_params[47];\n            }\n            origin = _6669.xy;\n            res = _6669.z;\n            wgt = _6669.w;\n            run = _6669.w > 0.0;\n            if (t == 1)\n            {\n                _6690 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6690 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6704 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6704 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6718 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6718 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6732 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6732 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6690;\n                vec4 param_2 = _6704;\n                vec4 param_3 = _6718;\n                vec4 param_4 = _6732;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _7497 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7497, _7497) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_7497), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7525;\n            if (L.aniso >= 0.0)\n            {\n                _7525 = L.b;\n            }\n            else\n            {\n                _7525 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7525, v), _7525), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7556 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7556.x) + (vec3(L.f90) * _7556.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7626 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7626.x) + _7626.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(vec3 n, float roughness)\n{\n    float _14140 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_14140 > 0.0))\n    {\n        return 1.0;\n    }\n    vec3 param = n;\n    return mix(1.0, clamp((dot(fa_pv_light, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / max(dot(fa_ambient_light(param), vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _14140);\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _8493 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _8497 = fa_xm_origin(param_1);\n    vec2 _8503 = (uv * _8493) - vec2(0.5);\n    vec2 _8506 = fract(_8503);\n    vec2 _8509 = floor(_8503);\n    vec2 param_2 = _8493;\n    vec2 param_3 = _8497;\n    vec2 param_4 = _8509;\n    vec2 param_5 = _8493;\n    vec2 param_6 = _8497;\n    vec2 param_7 = _8509 + vec2(1.0, 0.0);\n    vec2 param_8 = _8493;\n    vec2 param_9 = _8497;\n    vec2 param_10 = _8509 + vec2(0.0, 1.0);\n    vec2 param_11 = _8493;\n    vec2 param_12 = _8497;\n    vec2 param_13 = _8509 + vec2(1.0);\n    vec3 _8551 = vec3(_8506.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8551), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8551), vec3(_8506.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8570 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8574 = clamp(lod, 0.0, _8570);\n    int _8578 = int(floor(_8574));\n    int param = _8578;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8588 = float(_8578);\n    float _8589 = _8574 - _8588;\n    bool _8591 = _8589 > 0.001000000047497451305389404296875;\n    bool _8598;\n    if (_8591)\n    {\n        _8598 = _8588 < _8570;\n    }\n    else\n    {\n        _8598 = _8591;\n    }\n    if (_8598)\n    {\n        int param_2 = _8578 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8589));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8624 = fa_env_brdf(param, param_1);\n    vec3 _8648 = ((vec3(1.0) - clamp((f0 * _8624.x) + (vec3(f90) * _8624.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8648;\n    float _8654 = max(s.thickness, 0.0);\n    bool _8659 = _8654 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8659)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8654);\n    }\n    bool _8684 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8690;\n    if (_8684)\n    {\n        _8690 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8690 = _8684;\n    }\n    bool _8697;\n    if (!_8690)\n    {\n        _8697 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8697 = _8690;\n    }\n    if (_8697)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8712 = vec4(fa_world_pos, 1.0);\n    float _8717 = dot(fa_mesh_fs_params[28], _8712);\n    vec2 uv0 = vec2(0.5);\n    if (_8717 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8735 = vec2(dot(fa_mesh_fs_params[26], _8712), dot(fa_mesh_fs_params[27], _8712)) / vec2(_8717);\n        float _8743;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8743 = (_8735.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8743 = 0.5 - (_8735.y * 0.5);\n        }\n        uv0 = vec2((_8735.x * 0.5) + 0.5, _8743);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8764 = fa_xm_size(param_2);\n        vec2 _8772 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8764);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8772), 0).w > 0.5)\n        {\n            int _8792 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8814 = abs(dx) > _8792;\n                    bool _8822;\n                    if (!_8814)\n                    {\n                        _8822 = abs(dy) > _8792;\n                    }\n                    else\n                    {\n                        _8822 = _8814;\n                    }\n                    if (_8822)\n                    {\n                        continue;\n                    }\n                    vec4 _8843 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8772 + vec2(float(dx), float(dy)), vec2(0.0), _8764 - vec2(1.0))), 0);\n                    if (_8843.w > 0.5)\n                    {\n                        acc += _8843.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8648 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8659)\n    {\n        vec4 _8891 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8654), 1.0);\n        float _8896 = dot(fa_mesh_fs_params[28], _8891);\n        uv = vec2(0.5);\n        if (_8896 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8913 = vec2(dot(fa_mesh_fs_params[26], _8891), dot(fa_mesh_fs_params[27], _8891)) / vec2(_8896);\n            float _8921;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8921 = (_8913.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8921 = 0.5 - (_8913.y * 0.5);\n            }\n            uv = vec2((_8913.x * 0.5) + 0.5, _8921);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4937 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4940;\n            if (_4937 == 0)\n            {\n                _4940 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4948;\n                if (_4937 == 1)\n                {\n                    _4948 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4956;\n                    if (_4937 == 2)\n                    {\n                        _4956 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4964;\n                        if (_4937 == 3)\n                        {\n                            _4964 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4974 = bvec3(_4937 == 4);\n                            _4964 = vec3(_4974.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4974.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4974.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4956 = _4964;\n                    }\n                    _4948 = _4956;\n                }\n                _4940 = _4948;\n            }\n            paint = mix(_4940, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4996 = int(fa_shadows[25].x + 0.5);\n    float _5006 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _5009 = _4996 > 0;\n    bool _5018;\n    if (_5009)\n    {\n        int param = _4996 - 1;\n        _5018 = _5006 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5018 = _5009;\n    }\n    if (_5018)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5022 = _4996 > 1;\n        bool _5029;\n        if (_5022)\n        {\n            _5029 = _5006 > fa_shadows[24].x;\n        }\n        else\n        {\n            _5029 = _5022;\n        }\n        if (_5029)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5033 = _4996 > 2;\n        bool _5040;\n        if (_5033)\n        {\n            _5040 = _5006 > fa_shadows[24].y;\n        }\n        else\n        {\n            _5040 = _5033;\n        }\n        if (_5040)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5044 = _4996 > 3;\n        bool _5051;\n        if (_5044)\n        {\n            _5051 = _5006 > fa_shadows[24].z;\n        }\n        else\n        {\n            _5051 = _5044;\n        }\n        if (_5051)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _14192 = int(fa_pv_info.x + 0.5);\n    vec3 _14196;\n    if (_14192 == 0)\n    {\n        _14196 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _14203;\n        if (_14192 == 1)\n        {\n            _14203 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _14213 = bvec3(_14192 == 2);\n            _14203 = vec3(_14213.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _14213.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _14213.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _14196 = _14203;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _14196 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _10738 = ivec2(frag) & ivec2(3);\n    int _10741 = _10738.x;\n    int _10744 = _10738.y;\n    int _10745 = _10744 & 1;\n    int _10758 = _10744 >> 1;\n    return (float((4 * ((2 * ((_10741 & 1) ^ _10745)) + _10745)) + ((2 * ((_10741 >> 1) ^ _10758)) + _10758)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _10781 = fa_mesh_fs_params[55].z > 0.5;\n    if (_10781)\n    {\n        vec3 param = c;\n        vec3 _10786 = fa_linear_to_srgb(param);\n        c = _10786;\n    }\n    float _10791 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _10796;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _10806;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _10806 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _10806 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_10806, 0.0);\n        _10796 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10796 = 0.5;\n    }\n    c = floor((c * _10791) + vec3(_10796)) / vec3(_10791);\n    if (_10781)\n    {\n        vec3 param_2 = c;\n        vec3 _10836 = fa_srgb_to_linear(param_2);\n        c = _10836;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _15408 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _15408 = -_15408;\n    }\n    vec2 param = fa_uv;\n    vec2 _14445 = fa_retro_uv(param);\n    bool _14452 = fa_mesh_fs_params[71].x > 0.0;\n    bool _14460;\n    if (_14452)\n    {\n        _14460 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _14460 = _14452;\n    }\n    vec4 _14461;\n    if (_14460)\n    {\n        _14461 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _14461 = fa_mesh_fs_params[0];\n    }\n    vec3 _14473 = normalize(_14461.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _15408, fa_world_tangent, _14445, fa_vertex_color, _14473, gl_FrontFacing);\n    Surface _14481 = fa_standard_surface(param_2);\n    vec3 _15439 = _14481.albedo;\n    float _15440 = _14481.alpha;\n    vec3 _15441 = _14481.normal;\n    float _15442 = _14481.metallic;\n    float _15443 = _14481.roughness;\n    float _15444 = _14481.occlusion;\n    vec3 _15445 = _14481.emission;\n    float _15446 = _14481.clearcoat;\n    float _15447 = _14481.clearcoat_roughness;\n    vec3 _15448 = _14481.sheen_color;\n    float _15449 = _14481.sheen_roughness;\n    float _15450 = _14481.anisotropy;\n    float _15451 = _14481.anisotropy_rotation;\n    float _15452 = _14481.specular;\n    float _15453 = _14481.ior;\n    vec3 _15454 = _14481.specular_color;\n    float _15455 = _14481.transmission;\n    float _15456 = _14481.thickness;\n    vec3 _15457 = _14481.attenuation_color;\n    float _15458 = _14481.attenuation_distance;\n    float _15459 = _14481.hair;\n    float _15460 = _14481.hair_shift;\n    float _15461 = _14481.hair_secondary_shift;\n    vec3 _15462 = _14481.hair_secondary_color;\n    float _15463 = _14481.hair_wrap;\n    vec2 _15464 = _14481.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _15408, fa_world_tangent, _14445, fa_vertex_color, _14473, gl_FrontFacing);\n    Surface param_4 = _14481;\n    surface(param_3, param_4);\n    _15439 = param_4.albedo;\n    _15440 = param_4.alpha;\n    _15441 = param_4.normal;\n    _15442 = param_4.metallic;\n    _15443 = param_4.roughness;\n    _15444 = param_4.occlusion;\n    _15445 = param_4.emission;\n    _15446 = param_4.clearcoat;\n    _15447 = param_4.clearcoat_roughness;\n    _15448 = param_4.sheen_color;\n    _15449 = param_4.sheen_roughness;\n    _15450 = param_4.anisotropy;\n    _15451 = param_4.anisotropy_rotation;\n    _15452 = param_4.specular;\n    _15453 = param_4.ior;\n    _15454 = param_4.specular_color;\n    _15455 = param_4.transmission;\n    _15456 = param_4.thickness;\n    _15457 = param_4.attenuation_color;\n    _15458 = param_4.attenuation_distance;\n    _15459 = param_4.hair;\n    _15460 = param_4.hair_shift;\n    _15461 = param_4.hair_secondary_shift;\n    _15462 = param_4.hair_secondary_color;\n    _15463 = param_4.hair_wrap;\n    _15464 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _15408;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _15439 = param_7;\n    _15441 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_15439, _15440, _15441, _15442, _15443, _15444, _15445, _15446, _15447, _15448, _15449, _15450, _15451, _15452, _15453, _15454, _15455, _15456, _15457, _15458, _15459, _15460, _15461, _15462, _15463, _15464);\n        vec3 param_10 = _15408;\n        fa_apply_weather(param_9, param_10);\n        _15439 = param_9.albedo;\n        _15440 = param_9.alpha;\n        _15441 = param_9.normal;\n        _15442 = param_9.metallic;\n        _15443 = param_9.roughness;\n        _15444 = param_9.occlusion;\n        _15445 = param_9.emission;\n        _15446 = param_9.clearcoat;\n        _15447 = param_9.clearcoat_roughness;\n        _15448 = param_9.sheen_color;\n        _15449 = param_9.sheen_roughness;\n        _15450 = param_9.anisotropy;\n        _15451 = param_9.anisotropy_rotation;\n        _15452 = param_9.specular;\n        _15453 = param_9.ior;\n        _15454 = param_9.specular_color;\n        _15455 = param_9.transmission;\n        _15456 = param_9.thickness;\n        _15457 = param_9.attenuation_color;\n        _15458 = param_9.attenuation_distance;\n        _15459 = param_9.hair;\n        _15460 = param_9.hair_shift;\n        _15461 = param_9.hair_secondary_shift;\n        _15462 = param_9.hair_secondary_color;\n        _15463 = param_9.hair_wrap;\n        _15464 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _15439;\n    }\n    else\n    {\n        vec3 _14533 = normalize(_15441);\n        bool _14539 = fa_mesh_fs_params[54].y > 0.5;\n        bool _14545;\n        if (_14539)\n        {\n            _14545 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _14545 = _14539;\n        }\n        if (_14545)\n        {\n            vec3 param_11 = _14533;\n            vec3 param_12 = _14473;\n            fa_pv_apply(param_11, param_12);\n        }\n        float _14556 = clamp(_15442, 0.0, 1.0);\n        float _14560 = clamp(_15443, 0.0500000007450580596923828125, 1.0);\n        float _14564 = _14560 * _14560;\n        float _14568 = _14564 * _14564;\n        float _14573 = max(dot(_14533, _14473), 9.9999997473787516355514526367188e-05);\n        float _14579 = 1.0 - _14556;\n        float _14580 = clamp(_15455, 0.0, 1.0) * _14579;\n        vec3 _14589 = (_15439 * _14579) * (1.0 - _14580);\n        vec3 _14596 = mix(vec3(0.039999999105930328369140625), _15439, vec3(_14556));\n        vec3 f0 = _14596;\n        SurfaceInput param_13 = SurfaceInput(fa_world_pos, _15408, fa_world_tangent, _14445, fa_vertex_color, _14473, gl_FrontFacing);\n        Surface param_14 = Surface(_15439, _15440, _15441, _15442, _15443, _15444, _15445, _15446, _15447, _15448, _15449, _15450, _15451, _15452, _15453, _15454, _15455, _15456, _15457, _15458, _15459, _15460, _15461, _15462, _15463, _15464);\n        vec3 param_15 = _14533;\n        vec3 param_16 = _14473;\n        float param_17 = _14556;\n        float param_18 = _14560;\n        vec3 param_19 = _14596;\n        FaLayers _14612 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        vec3 param_20 = _14533;\n        vec3 lit = (fa_indirect_diffuse(param_20) * _14589) * _15444;\n        if (_14612.on)\n        {\n            lit *= _14612.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (fa_mesh_fs_params[53].z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        vec3 _14710;\n        float _14781;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_21 = ln;\n            int _14653 = fa_cl_light(param_21);\n            int param_22 = _14653;\n            if (fa_baked_keep(param_22) <= 0.0)\n            {\n                continue;\n            }\n            bool _14667 = (fa_mesh_fs_params[53].z > 0.5) && (ln >= fa_cl_ndir);\n            bool _14674;\n            if (_14667)\n            {\n                int param_23 = _14653;\n                _14674 = !fa_light_looped(param_23);\n            }\n            else\n            {\n                _14674 = _14667;\n            }\n            if (_14674)\n            {\n                continue;\n            }\n            vec3 sgn = _15408;\n            bool _14683 = fa_mesh_fs_params[59].x > 0.0;\n            bool _14690;\n            if (_14683)\n            {\n                int param_24 = _14653;\n                _14690 = fa_light_type(param_24) < 2.5;\n            }\n            else\n            {\n                _14690 = _14683;\n            }\n            if (_14690)\n            {\n                int param_25 = _14653;\n                vec3 param_26 = fa_world_pos;\n                vec3 param_27 = _15408;\n                sgn = fa_leaf_shadow_normal(param_25, param_26, param_27);\n            }\n            bool _14709;\n            if (_14612.on)\n            {\n                _14709 = _14612.coat > 0.0;\n            }\n            else\n            {\n                _14709 = _14612.on;\n            }\n            if (_14709)\n            {\n                _14710 = _14612.nc;\n            }\n            else\n            {\n                _14710 = _14533;\n            }\n            bool _14730;\n            if (!_14683)\n            {\n                _14730 = _14612.on && _14612.hair_on;\n            }\n            else\n            {\n                _14730 = _14683;\n            }\n            int param_28 = _14653;\n            vec3 param_29 = fa_world_pos;\n            vec3 param_30 = sgn;\n            vec3 param_31 = _14533;\n            vec3 param_32 = _14710;\n            bool param_33 = _14730;\n            LightSample _14745 = fa_light_shadowed(param_28, param_29, param_30, param_31, param_32, param_33);\n            float _14752 = dot(_14533, _14745.direction);\n            float _14753 = max(_14752, 0.0);\n            float _14759 = _14745.attenuation * _14745.shadow;\n            vec3 _14764 = normalize(_14745.direction + _14473);\n            float _14769 = max(dot(_14533, _14764), 0.0);\n            float _14774 = max(dot(_14473, _14764), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_14612.on)\n                {\n                    _14781 = _14612.f90;\n                }\n                else\n                {\n                    _14781 = 1.0;\n                }\n                int param_34 = _14653;\n                vec3 param_35 = fa_world_pos;\n                vec3 param_36 = _14533;\n                vec3 param_37 = _14473;\n                vec3 param_38 = _14589;\n                vec3 param_39 = f0;\n                float param_40 = _14781;\n                float param_41 = _14560;\n                float param_42 = _14573;\n                float param_43 = _14759;\n                vec3 area = fa_area_shade(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43);\n                if (_14612.on)\n                {\n                    FaLayers param_44 = _14612;\n                    vec3 param_45 = area;\n                    int param_46 = _14653;\n                    vec3 param_47 = _14533;\n                    vec3 param_48 = _14473;\n                    vec3 param_49 = _14745.direction;\n                    float param_50 = _14573;\n                    float param_51 = _14759;\n                    area = fa_area_layers(param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_14612.on)\n                {\n                    FaLayers param_52 = _14612;\n                    vec3 param_53 = _14589;\n                    vec3 param_54 = f0;\n                    vec3 param_55 = _14533;\n                    vec3 param_56 = _14473;\n                    vec3 param_57 = _14745.direction;\n                    vec3 param_58 = _14764;\n                    float param_59 = _14753;\n                    float param_60 = _14573;\n                    float param_61 = _14769;\n                    float param_62 = _14774;\n                    float param_63 = _14564;\n                    float param_64 = _14568;\n                    int param_65 = _14653;\n                    lit += (fa_layers_light(param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64) * ((fa_light_rgb(param_65) * fa_light_tint) * _14759));\n                }\n                else\n                {\n                    float _14885 = ((_14769 * _14769) * (_14568 - 1.0)) + 1.0;\n                    int param_66 = _14653;\n                    lit += (((_14589 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _14774, 5.0))) * (((_14568 / ((3.1415927410125732421875 * _14885) * _14885)) * (0.5 / max(mix((2.0 * _14753) * _14573, _14753 + _14573, _14564), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _14753))) * (fa_light_rgb(param_66) * fa_light_tint)) * (_14753 * _14759));\n                }\n            }\n            if (_14683 && (!fa_light_is_area))\n            {\n                float _14953 = clamp(-_14752, 0.0, 1.0);\n                if (_14953 > 0.0)\n                {\n                    int param_67 = _14653;\n                    lit += (((_14589 * fa_mesh_fs_params[60].xyz) * (fa_light_rgb(param_67) * fa_light_tint)) * (((_14759 * _14953) * pow(clamp(dot(_14473, -_14745.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[59].y)) * fa_mesh_fs_params[59].x));\n                }\n            }\n        }\n        if (fa_mesh_fs_params[53].z > 0.5)\n        {\n            vec3 param_68 = fa_world_pos;\n            vec3 param_69 = _14589;\n            vec3 param_70 = max(f0, vec3(0.039999999105930328369140625));\n            vec3 _15005 = fa_rt_many(param_68, param_69, param_70);\n            lit += _15005;\n        }\n        FaLayers param_71 = _14612;\n        vec3 param_72 = _14533;\n        vec3 param_73 = _14473;\n        vec3 param_74 = f0;\n        float param_75 = _14560;\n        float param_76 = _15444;\n        vec3 param_77 = _14533;\n        float param_78 = _14560;\n        lit += (fa_layers_ibl(param_71, param_72, param_73, param_74, param_75, param_76) * fa_pv_reflect(param_77, param_78));\n        if (_14580 > 0.0)\n        {\n            float _15036;\n            if (_14612.on)\n            {\n                _15036 = _14612.f90;\n            }\n            else\n            {\n                _15036 = 1.0;\n            }\n            float _15044;\n            if (_14612.on)\n            {\n                _15044 = _14612.base_scale;\n            }\n            else\n            {\n                _15044 = 1.0;\n            }\n            Surface param_79 = Surface(_15439, _15440, _15441, _15442, _15443, _15444, _15445, _15446, _15447, _15448, _15449, _15450, _15451, _15452, _15453, _15454, _15455, _15456, _15457, _15458, _15459, _15460, _15461, _15462, _15463, _15464);\n            vec3 param_80 = _14533;\n            vec3 param_81 = _14473;\n            float param_82 = _14560;\n            vec3 param_83 = f0;\n            float param_84 = _15036;\n            float param_85 = _15044;\n            float param_86 = _14580;\n            float param_87 = fa_tr_blend;\n            vec3 _15068 = fa_transmitted(param_79, param_80, param_81, param_82, param_83, param_84, param_85, param_86, param_87);\n            fa_tr_blend = param_87;\n            lit += _15068;\n        }\n        result = lit;\n    }\n    vec3 _15075 = result;\n    vec3 _15076 = _15075 + _15445;\n    result = _15076;\n    vec3 param_88 = _15076;\n    vec3 param_89 = fa_world_pos;\n    vec3 _15082 = fa_shadow_debug(param_88, param_89);\n    result = _15082;\n    vec3 param_90 = _15082;\n    result = fa_pv_debug(param_90);\n    bool _15088 = fa_mesh_fs_params[7].w > 0.0;\n    bool _15095;\n    if (!_15088)\n    {\n        _15095 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _15095 = _15088;\n    }\n    if (_15095)\n    {\n        bool _15111;\n        if (_14452)\n        {\n            _15111 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _15111 = _14452;\n        }\n        vec4 _15112;\n        if (_15111)\n        {\n            _15112 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _15112 = fa_mesh_fs_params[0];\n        }\n        vec3 _15122 = fa_world_pos - _15112.xyz;\n        float _15128 = dot(_15122, fa_mesh_fs_params[9].xyz);\n        bool _15132 = fa_mesh_fs_params[9].w > 0.5;\n        float _15133;\n        if (_15132)\n        {\n            _15133 = _15128;\n        }\n        else\n        {\n            _15133 = length(_15122);\n        }\n        float _15145 = _15133 - fa_mesh_fs_params[8].x;\n        if (_15145 > 0.0)\n        {\n            float _15154 = fa_mesh_fs_params[7].w * _15145;\n            float tau = _15154 * _15154;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _15170;\n                if (_15132)\n                {\n                    _15170 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _15128);\n                }\n                else\n                {\n                    bool _15190;\n                    if (_14452)\n                    {\n                        _15190 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _15190 = _14452;\n                    }\n                    vec4 _15191;\n                    if (_15190)\n                    {\n                        _15191 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _15191 = fa_mesh_fs_params[0];\n                    }\n                    _15170 = _15191.y;\n                }\n                float _15210 = mix(_15170, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _15133, 0.0, 1.0));\n                float _15214 = fa_world_pos.y - _15210;\n                float _15219 = _15210 - fa_mesh_fs_params[8].z;\n                float _15224 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _15227 = _15219 <= 0.0;\n                bool _15228 = !_15227;\n                bool _15234;\n                if (_15228)\n                {\n                    _15234 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15234 = _15227;\n                }\n                float _15235;\n                if (_15234)\n                {\n                    _15235 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _15235 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _15219, 80.0));\n                }\n                bool _15262;\n                if (_15228)\n                {\n                    _15262 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15262 = _15227;\n                }\n                float _15263;\n                if (_15262)\n                {\n                    _15263 = fa_mesh_fs_params[8].y * _15219;\n                }\n                else\n                {\n                    _15263 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _15219, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _15288 = _15224 <= 0.0;\n                bool _15295;\n                if (!_15288)\n                {\n                    _15295 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15295 = _15288;\n                }\n                float _15296;\n                if (_15295)\n                {\n                    _15296 = fa_mesh_fs_params[8].y * _15224;\n                }\n                else\n                {\n                    _15296 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _15224, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _15323;\n                if (abs(_15214) < 0.001000000047497451305389404296875)\n                {\n                    _15323 = _15235;\n                }\n                else\n                {\n                    _15323 = (_15296 - _15263) / _15214;\n                }\n                tau += (_15145 * max(_15323, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_15133 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _15376 = 1.0 - fa_tr_blend;\n        result /= vec3(_15376);\n        _15440 *= _15376;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_91 = result;\n        vec3 _15393 = fa_retro_depth(param_91);\n        result = _15393;\n    }\n    fa_frag_color = vec4(result, _15440);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_182",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_958",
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
            "inst_name": "_2654",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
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
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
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
      }
    },
    "mesh_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _174 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_174 >> 16) & 255), float((_174 >> 8) & 255), float(_174 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _361 = int(fa_skin[0].y);\n    return (_361 == (-2)) ? fa_anim_header : _361;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _371 = fa_morph_header();\n    if (_371 < 0)\n    {\n        return;\n    }\n    int param = _371;\n    vec4 _380 = fa_pal_texel(param);\n    int _386 = min(int(_380.x), 64);\n    int _390 = int(_380.y);\n    int _395 = max(int(_380.z), 1);\n    int _399 = int(_380.w);\n    int _402 = _399 & 1;\n    int _403 = 1 + _402;\n    int _407 = _403 + ((_399 >> 1) & 1);\n    if (gl_VertexID >= _390)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _447;\n    for (int i = 0; i < _386; i++)\n    {\n        int param_1 = (_371 + 1) + (i >> 1);\n        vec4 _442 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _447 = _442.xy;\n        }\n        else\n        {\n            _447 = _442.zw;\n        }\n        int _465 = ((int(_447.x) * _390) + gl_VertexID) * _407;\n        int param_2 = _465;\n        int param_3 = _395;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _447.y);\n        if (shading)\n        {\n            if (_402 != 0)\n            {\n                int param_4 = _465 + 1;\n                int param_5 = _395;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _447.y);\n            }\n            if ((_399 & 2) != 0)\n            {\n                int param_6 = _465 + _403;\n                int param_7 = _395;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _447.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _524 = tangent;\n    vec3 _526 = _524.xyz + dt;\n    tangent.x = _526.x;\n    tangent.y = _526.y;\n    tangent.z = _526.z;\n    bool _540;\n    if (shading)\n    {\n        _540 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _540 = shading;\n    }\n    if (_540)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_399 & 2) != 0)\n        {\n            vec4 _556 = tangent;\n            vec4 _558 = tangent;\n            vec4 _563 = tangent;\n            vec3 _565 = _563.xyz * inversesqrt(max(dot(_556.xyz, _558.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _565.x;\n            tangent.y = _565.y;\n            tangent.z = _565.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _248 = cross(model[1].xyz, model[2].xyz);\n    float _252 = (dot(model[0].xyz, _248) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_248 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _252, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _252), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _102 = fa_mesh_vs_params[11].x > 0.0;\n    bool _109;\n    if (_102)\n    {\n        _109 = p.w > 0.0;\n    }\n    else\n    {\n        _109 = _102;\n    }\n    if (_109)\n    {\n        vec2 _123 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        vec2 _139 = (floor(((_124.xy / vec2(_127)) * _123) + vec2(0.5)) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _151;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _597 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _757 = _597.uv;\n    VertexData param_6 = _597;\n    vertex(param_6);\n    _757 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _628 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _628;\n    vec4 param_7 = _628;\n    vec4 _631 = fa_retro_snap(param_7);\n    clip = _631;\n    vec2 param_8 = _757;\n    vec4 param_9 = _631;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_94",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_212",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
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
            "inst_name": "_958",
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
            "inst_name": "_2654",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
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
            "name": "height_smp",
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
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10,
            "glsl_name": "fa_lightmap_fa_env_smp"
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 15,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _163 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_163 >> 16) & 255), float((_163 >> 8) & 255), float(_163 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _335 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _335) & 65535u);\n    return float((weights[i >> 1] >> _335) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _382 = int(fa_skin[1].x);\n    if (_382 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _399 = uintBitsToFloat(weights[i]);\n            int _412 = base + ((int(joints[i]) + ((_399 < 0.0) ? 256 : 0)) * 3);\n            float _415 = abs(_399);\n            int param = _412;\n            r0 += (fa_pal_texel(param) * _415);\n            int param_1 = _412 + 1;\n            r1 += (fa_pal_texel(param_1) * _415);\n            int param_2 = _412 + 2;\n            r2 += (fa_pal_texel(param_2) * _415);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _382)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _466 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_466 == 0.0)\n            {\n                break;\n            }\n            int _477 = base + (param_6 * 3);\n            total += _466;\n            int param_7 = _477;\n            r0 += (fa_pal_texel(param_7) * _466);\n            int param_8 = _477 + 1;\n            r1 += (fa_pal_texel(param_8) * _466);\n            int param_9 = _477 + 2;\n            r2 += (fa_pal_texel(param_9) * _466);\n        }\n        if ((_382 < 8) && (total > 0.0))\n        {\n            vec4 _515 = vec4(total);\n            r0 /= _515;\n            r1 /= _515;\n            r2 /= _515;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _237 = cross(model[1].xyz, model[2].xyz);\n    float _241 = (dot(model[0].xyz, _237) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_237 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _241, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _241), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _91 = fa_mesh_vs_params[11].x > 0.0;\n    bool _98;\n    if (_91)\n    {\n        _98 = p.w > 0.0;\n    }\n    else\n    {\n        _98 = _91;\n    }\n    if (_98)\n    {\n        vec2 _112 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _113 = p;\n        float _116 = p.w;\n        float _127 = p.w;\n        vec2 _128 = (floor(((_113.xy / vec2(_116)) * _112) + vec2(0.5)) / _112) * _127;\n        p.x = _128.x;\n        p.y = _128.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _140;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _140 = uv * p.w;\n    }\n    else\n    {\n        _140 = uv;\n    }\n    return _140;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _589 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _744 = _589.uv;\n    VertexData param_6 = _589;\n    vertex(param_6);\n    _744 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _620 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _620;\n    vec4 param_7 = _620;\n    vec4 _623 = fa_retro_snap(param_7);\n    clip = _623;\n    vec2 param_8 = _744;\n    vec4 param_9 = _623;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _705 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _705;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_201",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_369",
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
            "inst_name": "_958",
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
            "inst_name": "_2654",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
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
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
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
    "mesh_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _189 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_189 >> 16) & 255), float((_189 >> 8) & 255), float(_189 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _620 = int(fa_skin[0].y);\n    return (_620 == (-2)) ? fa_anim_header : _620;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _630 = fa_morph_header();\n    if (_630 < 0)\n    {\n        return;\n    }\n    int param = _630;\n    vec4 _639 = fa_pal_texel(param);\n    int _645 = min(int(_639.x), 64);\n    int _649 = int(_639.y);\n    int _654 = max(int(_639.z), 1);\n    int _658 = int(_639.w);\n    int _661 = _658 & 1;\n    int _662 = 1 + _661;\n    int _666 = _662 + ((_658 >> 1) & 1);\n    if (gl_VertexID >= _649)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _706;\n    for (int i = 0; i < _645; i++)\n    {\n        int param_1 = (_630 + 1) + (i >> 1);\n        vec4 _701 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _706 = _701.xy;\n        }\n        else\n        {\n            _706 = _701.zw;\n        }\n        int _724 = ((int(_706.x) * _649) + gl_VertexID) * _666;\n        int param_2 = _724;\n        int param_3 = _654;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _706.y);\n        if (shading)\n        {\n            if (_661 != 0)\n            {\n                int param_4 = _724 + 1;\n                int param_5 = _654;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _706.y);\n            }\n            if ((_658 & 2) != 0)\n            {\n                int param_6 = _724 + _662;\n                int param_7 = _654;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _706.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _783 = tangent;\n    vec3 _785 = _783.xyz + dt;\n    tangent.x = _785.x;\n    tangent.y = _785.y;\n    tangent.z = _785.z;\n    bool _799;\n    if (shading)\n    {\n        _799 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _799 = shading;\n    }\n    if (_799)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_658 & 2) != 0)\n        {\n            vec4 _815 = tangent;\n            vec4 _817 = tangent;\n            vec4 _822 = tangent;\n            vec3 _824 = _822.xyz * inversesqrt(max(dot(_815.xyz, _817.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _824.x;\n            tangent.y = _824.y;\n            tangent.z = _824.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _361 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _361) & 65535u);\n    return float((weights[i >> 1] >> _361) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _408 = int(fa_skin[1].x);\n    if (_408 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _425 = uintBitsToFloat(weights[i]);\n            int _438 = base + ((int(joints[i]) + ((_425 < 0.0) ? 256 : 0)) * 3);\n            float _441 = abs(_425);\n            int param = _438;\n            r0 += (fa_pal_texel(param) * _441);\n            int param_1 = _438 + 1;\n            r1 += (fa_pal_texel(param_1) * _441);\n            int param_2 = _438 + 2;\n            r2 += (fa_pal_texel(param_2) * _441);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _408)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _492 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_492 == 0.0)\n            {\n                break;\n            }\n            int _503 = base + (param_6 * 3);\n            total += _492;\n            int param_7 = _503;\n            r0 += (fa_pal_texel(param_7) * _492);\n            int param_8 = _503 + 1;\n            r1 += (fa_pal_texel(param_8) * _492);\n            int param_9 = _503 + 2;\n            r2 += (fa_pal_texel(param_9) * _492);\n        }\n        if ((_408 < 8) && (total > 0.0))\n        {\n            vec4 _541 = vec4(total);\n            r0 /= _541;\n            r1 /= _541;\n            r2 /= _541;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _263 = cross(model[1].xyz, model[2].xyz);\n    float _267 = (dot(model[0].xyz, _263) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_263 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _267, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _267), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _117 = fa_mesh_vs_params[11].x > 0.0;\n    bool _124;\n    if (_117)\n    {\n        _124 = p.w > 0.0;\n    }\n    else\n    {\n        _124 = _117;\n    }\n    if (_124)\n    {\n        vec2 _138 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _139 = p;\n        float _142 = p.w;\n        float _153 = p.w;\n        vec2 _154 = (floor(((_139.xy / vec2(_142)) * _138) + vec2(0.5)) / _138) * _153;\n        p.x = _154.x;\n        p.y = _154.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _166;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _166 = uv * p.w;\n    }\n    else\n    {\n        _166 = uv;\n    }\n    return _166;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _856 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1026 = _856.uv;\n    VertexData param_6 = _856;\n    vertex(param_6);\n    _1026 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _887 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _887;\n    vec4 param_7 = _887;\n    vec4 _890 = fa_retro_snap(param_7);\n    clip = _890;\n    vec2 param_8 = _1026;\n    vec4 param_9 = _890;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _992 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _992;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_227",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_395",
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
            "inst_name": "_958",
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
            "inst_name": "_2654",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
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
            "name": "height_smp",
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
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10,
            "glsl_name": "fa_lightmap_fa_env_smp"
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 15,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _88 = fa_mesh_vs_params[11].x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        vec2 _109 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        vec2 _125 = (floor(((_110.xy / vec2(_113)) * _109) + vec2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _137;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _375;\n    if (has_prev)\n    {\n        _375 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _375 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _390 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _647 = _390.uv;\n    VertexData param_6 = _390;\n    vertex(param_6);\n    _647 = param_6.uv;\n    mat4 _398 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _405 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _424 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _405;\n    vec4 clip = _424;\n    vec4 param_7 = _424;\n    vec4 _430 = fa_retro_snap(param_7);\n    clip = _430;\n    vec2 param_8 = _647;\n    vec4 param_9 = _430;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_398 * _405).z;\n    fa_pre_r0 = vec3(_398[0].x, _398[1].x, _398[2].x);\n    fa_pre_r1 = vec3(_398[0].y, _398[1].y, _398[2].y);\n    fa_pre_r2 = vec3(_398[0].z, _398[1].z, _398[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_375)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _405).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D height_height_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _673;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _673 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _673 = uv;\n    }\n    return _673;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _217;\n    if (info.x < 0.0)\n    {\n        _217 = (-1.0) - info.x;\n    }\n    else\n    {\n        _217 = info.x;\n    }\n    int _228 = int(_217);\n    int param = _228 + (level >> 1);\n    vec4 _235 = fa_vt_texel(param);\n    vec2 _240;\n    if ((level & 1) == 0)\n    {\n        _240 = _235.xy;\n    }\n    else\n    {\n        _240 = _235.zw;\n    }\n    vec2 _259 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _262 = fract(uv);\n    vec2 _277 = min(floor((_262 * _259) * vec2(0.0078125)), ceil(_259 * vec2(0.0078125)) - vec2(1.0));\n    int _293 = (int(_240.x) + (int(_277.y) * int(_240.y))) + int(_277.x);\n    int param_1 = (_228 + 8) + (_293 >> 2);\n    vec4 _302 = fa_vt_texel(param_1);\n    int _305 = _293 & 3;\n    float _309;\n    if (_305 == 0)\n    {\n        _309 = _302.x;\n    }\n    else\n    {\n        float _317;\n        if (_305 == 1)\n        {\n            _317 = _302.y;\n        }\n        else\n        {\n            float _325;\n            if (_305 == 2)\n            {\n                _325 = _302.z;\n            }\n            else\n            {\n                _325 = _302.w;\n            }\n            _317 = _325;\n        }\n        _309 = _317;\n    }\n    float _339 = max(_309 - 1.0, 0.0);\n    float _344 = floor(_339 * 0.000244140625);\n    float _349 = _339 - (_344 * 4096.0);\n    float _354 = floor(_349 * 0.015625);\n    vec2 _370 = max(floor(info.yz * exp2(-_344)), vec2(1.0));\n    return vec4((((vec2(_349 - (_354 * 64.0), _354) * 136.0) + vec2(4.0)) + clamp((_262 * _370) - (min(floor(_277 * exp2(float(level) - _344)), ceil(_370 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _370 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _427 = dx * info.yz;\n    vec2 _432 = dy * info.yz;\n    float _436 = dot(_427, _427);\n    float _440 = dot(_432, _432);\n    float _462 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _472 = clamp((0.5 * log2(max(max(min(_436, _440), max(_436, _440) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _462);\n    float _475 = floor(_472);\n    weight = _472 - _475;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_475);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_475 + 1.0, _462));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _502 = dx * tap.zw;\n    vec2 _507 = dy * tap.zw;\n    float _515 = max(length(_502), length(_507)) * side;\n    float _519;\n    if (_515 > 4.0)\n    {\n        _519 = 4.0 / _515;\n    }\n    else\n    {\n        _519 = 1.0;\n    }\n    return vec4(_502 * _519, _507 * _519);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _561 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _567 = min(_561, vec2(128.0) - _561);\n    vec3 _582 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _592 = bvec3(min(_567.x, _567.y) < 2.0);\n    return vec4(vec3(_592.x ? vec3(0.0).x : _582.x, _592.y ? vec3(0.0).y : _582.y, _592.z ? vec3(0.0).z : _582.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _649 = fa_linear_to_srgb(param);\n        c = _649;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _657 = fa_srgb_to_linear(param_1);\n            c = _657;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _108;\n    if (i.front_facing)\n    {\n        _108 = i.world_normal;\n    }\n    else\n    {\n        _108 = -i.world_normal;\n    }\n    vec3 _132 = normalize(i.world_tangent.xyz - (_108 * dot(_108, i.world_tangent.xyz)));\n    vec3 _160 = normalize(((_132 * m.x) + ((cross(_108, _132) * i.world_tangent.w) * m.y)) + (_108 * m.z));\n    vec3 _163;\n    if (i.front_facing)\n    {\n        _163 = _160;\n    }\n    else\n    {\n        _163 = -_160;\n    }\n    return _163;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _700 = dFdx(i.uv);\n    vec2 _704 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _700;\n        vec2 param_3 = _704;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _700;\n        vec2 param_9 = _704;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _746 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _700;\n        vec2 param_13 = _704;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _757 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _746.xy, _746.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _757.xy, _757.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _816 = fa_tex_fix(param_21, param_22);\n    vec4 _1921 = base_t;\n    _1921.x = _816.x;\n    _1921.y = _816.y;\n    _1921.z = _816.z;\n    base_t = _1921;\n    vec4 _831 = (_1921 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1853 = i.world_normal;\n    vec2 _1876 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _853 = dFdx(i.uv);\n        vec2 _857 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _853;\n            vec2 param_26 = _857;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _853;\n            vec2 param_32 = _857;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _896 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _853;\n            vec2 param_36 = _857;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _907 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _896.xy, _896.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _907.xy, _907.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _966 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_966 * 2.0) - vec3(1.0);\n        bool _973 = fa_mesh_fs_params[58].w > 0.5;\n        bool _980;\n        if (_973)\n        {\n            _980 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _980 = _973;\n        }\n        if (_980)\n        {\n            _1876 = m.xy;\n        }\n        else\n        {\n            vec3 _989 = m;\n            vec2 _991 = _989.xy * fa_mesh_fs_params[6].x;\n            vec3 _1930 = _989;\n            _1930.x = _991.x;\n            _1930.y = _991.y;\n            m = _1930;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1930;\n            _1853 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _1005 = dFdx(i.uv);\n    vec2 _1009 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _1005;\n        vec2 param_51 = _1009;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _1005;\n        vec2 param_57 = _1009;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1048 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _1005;\n        vec2 param_61 = _1009;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1059 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1048.xy, _1048.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1059.xy, _1059.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1117 = fa_tex_fix(param_69, param_70);\n    vec4 _1934 = mrt;\n    _1934.x = _1117.x;\n    _1934.y = _1117.y;\n    _1934.z = _1117.z;\n    mrt = _1934;\n    vec2 _1143 = dFdx(i.uv);\n    vec2 _1147 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1143;\n        vec2 param_74 = _1147;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1143;\n        vec2 param_80 = _1147;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1186 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1143;\n        vec2 param_84 = _1147;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1197 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1186.xy, _1186.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1197.xy, _1197.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1257 = fa_tex_fix(param_92, param_93);\n    vec2 _1269 = dFdx(i.uv);\n    vec2 _1273 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1269;\n        vec2 param_97 = _1273;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1269;\n        vec2 param_103 = _1273;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1312 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1269;\n        vec2 param_107 = _1273;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1323 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1312.xy, _1312.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1323.xy, _1323.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1387 = fa_tex_fix(param_115, param_116);\n    float _1858 = fa_mesh_fs_params[20].x;\n    float _1859 = fa_mesh_fs_params[20].y;\n    float _1862 = fa_mesh_fs_params[20].z;\n    float _1861 = fa_mesh_fs_params[21].w;\n    float _1864 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1858 *= _1257.y;\n            _1859 *= _1257.z;\n            _1861 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1862 *= mrt.x;\n            _1864 *= mrt.w;\n        }\n    }\n    return Surface(_831.xyz, _831.w, _1853, clamp(fa_mesh_fs_params[5].x * _1117.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1117.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1257.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1387), _1858, _1859, fa_mesh_fs_params[21].xyz, _1861, _1862, fa_mesh_fs_params[20].w, _1864, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1876);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= mix(0.5, 1.0, texture(height_height_smp, i.uv).x);\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1724 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1724 = -_1724;\n    }\n    vec2 param = fa_uv;\n    vec2 _1555 = fa_retro_uv(param);\n    bool _1563 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1571;\n    if (_1563)\n    {\n        _1571 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1571 = _1563;\n    }\n    vec4 _1572;\n    if (_1571)\n    {\n        _1572 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1572 = fa_mesh_fs_params[0];\n    }\n    vec3 _1585 = normalize(_1572.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1724, fa_world_tangent, _1555, fa_vertex_color, _1585, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1724, fa_world_tangent, _1555, fa_vertex_color, _1585, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1600 = normalize(param_3.normal);\n    vec3 _1615 = normalize(vec3(dot(fa_pre_r0, _1600), dot(fa_pre_r1, _1600), dot(fa_pre_r2, _1600)));\n    float _1627 = _1615.z;\n    vec2 e = _1615.xy / vec2((abs(_1615.x) + abs(_1615.y)) + abs(_1627));\n    if (_1627 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1670 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1677;\n    if (_1670)\n    {\n        _1677 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1677 = _1670;\n    }\n    if (_1677)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_204",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_371",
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
            "inst_name": "_667",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _196 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_196 >> 16) & 255), float((_196 >> 8) & 255), float(_196 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _387 = int(fa_skin[0].y);\n    return (_387 == (-2)) ? fa_anim_header : _387;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _397 = fa_morph_header();\n    if (_397 < 0)\n    {\n        return;\n    }\n    int param = _397;\n    vec4 _406 = fa_pal_texel(param);\n    int _412 = min(int(_406.x), 64);\n    int _416 = int(_406.y);\n    int _421 = max(int(_406.z), 1);\n    int _425 = int(_406.w);\n    int _428 = _425 & 1;\n    int _429 = 1 + _428;\n    int _433 = _429 + ((_425 >> 1) & 1);\n    if (gl_VertexID >= _416)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _473;\n    for (int i = 0; i < _412; i++)\n    {\n        int param_1 = (_397 + 1) + (i >> 1);\n        vec4 _468 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _473 = _468.xy;\n        }\n        else\n        {\n            _473 = _468.zw;\n        }\n        int _491 = ((int(_473.x) * _416) + gl_VertexID) * _433;\n        int param_2 = _491;\n        int param_3 = _421;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _473.y);\n        if (shading)\n        {\n            if (_428 != 0)\n            {\n                int param_4 = _491 + 1;\n                int param_5 = _421;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _473.y);\n            }\n            if ((_425 & 2) != 0)\n            {\n                int param_6 = _491 + _429;\n                int param_7 = _421;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _473.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _550 = tangent;\n    vec3 _552 = _550.xyz + dt;\n    tangent.x = _552.x;\n    tangent.y = _552.y;\n    tangent.z = _552.z;\n    bool _566;\n    if (shading)\n    {\n        _566 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _566 = shading;\n    }\n    if (_566)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_425 & 2) != 0)\n        {\n            vec4 _582 = tangent;\n            vec4 _584 = tangent;\n            vec4 _589 = tangent;\n            vec3 _591 = _589.xyz * inversesqrt(max(dot(_582.xyz, _584.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _591.x;\n            tangent.y = _591.y;\n            tangent.z = _591.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _275 = cross(model[1].xyz, model[2].xyz);\n    float _279 = (dot(model[0].xyz, _275) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_275 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _279, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _279), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _124 = fa_mesh_vs_params[11].x > 0.0;\n    bool _131;\n    if (_124)\n    {\n        _131 = p.w > 0.0;\n    }\n    else\n    {\n        _131 = _124;\n    }\n    if (_131)\n    {\n        vec2 _145 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        vec2 _161 = (floor(((_146.xy / vec2(_149)) * _145) + vec2(0.5)) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _173;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _618 = fa_pal_texel(param);\n    int _623 = min(int(_618.x), 64);\n    int _627 = int(_618.y);\n    int _632 = max(int(_618.z), 1);\n    int _636 = int(_618.w);\n    int _644 = (1 + (_636 & 1)) + ((_636 >> 1) & 1);\n    if (gl_VertexID >= _627)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _675;\n    for (int i = 0; i < _623; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _670 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _675 = _670.xy;\n        }\n        else\n        {\n            _675 = _670.zw;\n        }\n        int param_2 = ((int(_675.x) * _627) + gl_VertexID) * _644;\n        int param_3 = _632;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _675.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _711 = int(fa_skin[0].z);\n    int hp = _711;\n    if (_711 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _824;\n    if (has_prev)\n    {\n        _824 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _824 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _839 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1118 = _839.uv;\n    VertexData param_6 = _839;\n    vertex(param_6);\n    _1118 = param_6.uv;\n    mat4 _847 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _854 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _873 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _854;\n    vec4 clip = _873;\n    vec4 param_7 = _873;\n    vec4 _879 = fa_retro_snap(param_7);\n    clip = _879;\n    vec2 param_8 = _1118;\n    vec4 param_9 = _879;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_847 * _854).z;\n    fa_pre_r0 = vec3(_847[0].x, _847[1].x, _847[2].x);\n    fa_pre_r1 = vec3(_847[0].y, _847[1].y, _847[2].y);\n    fa_pre_r2 = vec3(_847[0].z, _847[1].z, _847[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_824)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _854).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_117",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_239",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_384",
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
            "inst_name": "_820",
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
            "inst_name": "_667",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_vs_height_fa_vs_height_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _188 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_188 >> 16) & 255), float((_188 >> 8) & 255), float(_188 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _364 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _364) & 65535u);\n    return float((weights[i >> 1] >> _364) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _410 = int(fa_skin[1].x);\n    if (_410 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _427 = uintBitsToFloat(weights[i]);\n            int _440 = base + ((int(joints[i]) + ((_427 < 0.0) ? 256 : 0)) * 3);\n            float _443 = abs(_427);\n            int param = _440;\n            r0 += (fa_pal_texel(param) * _443);\n            int param_1 = _440 + 1;\n            r1 += (fa_pal_texel(param_1) * _443);\n            int param_2 = _440 + 2;\n            r2 += (fa_pal_texel(param_2) * _443);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _410)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _494 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_494 == 0.0)\n            {\n                break;\n            }\n            int _505 = base + (param_6 * 3);\n            total += _494;\n            int param_7 = _505;\n            r0 += (fa_pal_texel(param_7) * _494);\n            int param_8 = _505 + 1;\n            r1 += (fa_pal_texel(param_8) * _494);\n            int param_9 = _505 + 2;\n            r2 += (fa_pal_texel(param_9) * _494);\n        }\n        if ((_410 < 8) && (total > 0.0))\n        {\n            vec4 _543 = vec4(total);\n            r0 /= _543;\n            r1 /= _543;\n            r2 /= _543;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _267 = cross(model[1].xyz, model[2].xyz);\n    float _271 = (dot(model[0].xyz, _267) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_267 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _271, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _271), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _116 = fa_mesh_vs_params[11].x > 0.0;\n    bool _123;\n    if (_116)\n    {\n        _123 = p.w > 0.0;\n    }\n    else\n    {\n        _123 = _116;\n    }\n    if (_123)\n    {\n        vec2 _137 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _138 = p;\n        float _141 = p.w;\n        float _152 = p.w;\n        vec2 _153 = (floor(((_138.xy / vec2(_141)) * _137) + vec2(0.5)) / _137) * _152;\n        p.x = _153.x;\n        p.y = _153.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _165;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _165 = uv * p.w;\n    }\n    else\n    {\n        _165 = uv;\n    }\n    return _165;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _628 = int(fa_skin[1].x);\n    if (_628 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _645 = uintBitsToFloat(weights[i]);\n            int _657 = base + ((int(joints[i]) + ((_645 < 0.0) ? 256 : 0)) * 3);\n            float _660 = abs(_645);\n            int param = _657;\n            r0 += (fa_prev_pal_texel(param) * _660);\n            int param_1 = _657 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _660);\n            int param_2 = _657 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _660);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _628)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _711 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_711 == 0.0)\n            {\n                break;\n            }\n            int _722 = base + (param_6 * 3);\n            total += _711;\n            int param_7 = _722;\n            r0 += (fa_prev_pal_texel(param_7) * _711);\n            int param_8 = _722 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _711);\n            int param_9 = _722 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _711);\n        }\n        if ((_628 < 8) && (total > 0.0))\n        {\n            vec4 _760 = vec4(total);\n            r0 /= _760;\n            r1 /= _760;\n            r2 /= _760;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1078 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1078;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _882;\n    if (has_prev)\n    {\n        _882 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _882 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _897 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1180 = _897.uv;\n    VertexData param_6 = _897;\n    vertex(param_6);\n    _1180 = param_6.uv;\n    mat4 _905 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _912 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _931 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _912;\n    vec4 clip = _931;\n    vec4 param_7 = _931;\n    vec4 _937 = fa_retro_snap(param_7);\n    clip = _937;\n    vec2 param_8 = _1180;\n    vec4 param_9 = _937;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_905 * _912).z;\n    fa_pre_r0 = vec3(_905[0].x, _905[1].x, _905[2].x);\n    fa_pre_r1 = vec3(_905[0].y, _905[1].y, _905[2].y);\n    fa_pre_r2 = vec3(_905[0].z, _905[1].z, _905[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_882)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _912).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1138 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1138;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_231",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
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
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_878",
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
            "inst_name": "_667",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\nlayout(binding = 3) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _219 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_219 >> 16) & 255), float((_219 >> 8) & 255), float(_219 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _870 = int(fa_skin[0].y);\n    return (_870 == (-2)) ? fa_anim_header : _870;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _880 = fa_morph_header();\n    if (_880 < 0)\n    {\n        return;\n    }\n    int param = _880;\n    vec4 _889 = fa_pal_texel(param);\n    int _895 = min(int(_889.x), 64);\n    int _899 = int(_889.y);\n    int _904 = max(int(_889.z), 1);\n    int _908 = int(_889.w);\n    int _911 = _908 & 1;\n    int _912 = 1 + _911;\n    int _916 = _912 + ((_908 >> 1) & 1);\n    if (gl_VertexID >= _899)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _956;\n    for (int i = 0; i < _895; i++)\n    {\n        int param_1 = (_880 + 1) + (i >> 1);\n        vec4 _951 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _956 = _951.xy;\n        }\n        else\n        {\n            _956 = _951.zw;\n        }\n        int _974 = ((int(_956.x) * _899) + gl_VertexID) * _916;\n        int param_2 = _974;\n        int param_3 = _904;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _956.y);\n        if (shading)\n        {\n            if (_911 != 0)\n            {\n                int param_4 = _974 + 1;\n                int param_5 = _904;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _956.y);\n            }\n            if ((_908 & 2) != 0)\n            {\n                int param_6 = _974 + _912;\n                int param_7 = _904;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _956.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1033 = tangent;\n    vec3 _1035 = _1033.xyz + dt;\n    tangent.x = _1035.x;\n    tangent.y = _1035.y;\n    tangent.z = _1035.z;\n    bool _1049;\n    if (shading)\n    {\n        _1049 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1049 = shading;\n    }\n    if (_1049)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_908 & 2) != 0)\n        {\n            vec4 _1065 = tangent;\n            vec4 _1067 = tangent;\n            vec4 _1072 = tangent;\n            vec3 _1074 = _1072.xyz * inversesqrt(max(dot(_1065.xyz, _1067.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1074.x;\n            tangent.y = _1074.y;\n            tangent.z = _1074.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _395 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _395) & 65535u);\n    return float((weights[i >> 1] >> _395) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _441 = int(fa_skin[1].x);\n    if (_441 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _458 = uintBitsToFloat(weights[i]);\n            int _471 = base + ((int(joints[i]) + ((_458 < 0.0) ? 256 : 0)) * 3);\n            float _474 = abs(_458);\n            int param = _471;\n            r0 += (fa_pal_texel(param) * _474);\n            int param_1 = _471 + 1;\n            r1 += (fa_pal_texel(param_1) * _474);\n            int param_2 = _471 + 2;\n            r2 += (fa_pal_texel(param_2) * _474);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _441)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _525 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_525 == 0.0)\n            {\n                break;\n            }\n            int _536 = base + (param_6 * 3);\n            total += _525;\n            int param_7 = _536;\n            r0 += (fa_pal_texel(param_7) * _525);\n            int param_8 = _536 + 1;\n            r1 += (fa_pal_texel(param_8) * _525);\n            int param_9 = _536 + 2;\n            r2 += (fa_pal_texel(param_9) * _525);\n        }\n        if ((_441 < 8) && (total > 0.0))\n        {\n            vec4 _574 = vec4(total);\n            r0 /= _574;\n            r1 /= _574;\n            r2 /= _574;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _298 = cross(model[1].xyz, model[2].xyz);\n    float _302 = (dot(model[0].xyz, _298) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_298 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _302, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _302), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _147 = fa_mesh_vs_params[11].x > 0.0;\n    bool _154;\n    if (_147)\n    {\n        _154 = p.w > 0.0;\n    }\n    else\n    {\n        _154 = _147;\n    }\n    if (_154)\n    {\n        vec2 _168 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _169 = p;\n        float _172 = p.w;\n        float _183 = p.w;\n        vec2 _184 = (floor(((_169.xy / vec2(_172)) * _168) + vec2(0.5)) / _168) * _183;\n        p.x = _184.x;\n        p.y = _184.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _196;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _196 = uv * p.w;\n    }\n    else\n    {\n        _196 = uv;\n    }\n    return _196;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _659 = int(fa_skin[1].x);\n    if (_659 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _676 = uintBitsToFloat(weights[i]);\n            int _688 = base + ((int(joints[i]) + ((_676 < 0.0) ? 256 : 0)) * 3);\n            float _691 = abs(_676);\n            int param = _688;\n            r0 += (fa_prev_pal_texel(param) * _691);\n            int param_1 = _688 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _691);\n            int param_2 = _688 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _691);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _659)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _742 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_742 == 0.0)\n            {\n                break;\n            }\n            int _753 = base + (param_6 * 3);\n            total += _742;\n            int param_7 = _753;\n            r0 += (fa_prev_pal_texel(param_7) * _742);\n            int param_8 = _753 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _742);\n            int param_9 = _753 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _742);\n        }\n        if ((_659 < 8) && (total > 0.0))\n        {\n            vec4 _791 = vec4(total);\n            r0 /= _791;\n            r1 /= _791;\n            r2 /= _791;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1101 = fa_pal_texel(param);\n    int _1106 = min(int(_1101.x), 64);\n    int _1110 = int(_1101.y);\n    int _1115 = max(int(_1101.z), 1);\n    int _1119 = int(_1101.w);\n    int _1127 = (1 + (_1119 & 1)) + ((_1119 >> 1) & 1);\n    if (gl_VertexID >= _1110)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1158;\n    for (int i = 0; i < _1106; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1153 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1158 = _1153.xy;\n        }\n        else\n        {\n            _1158 = _1153.zw;\n        }\n        int param_2 = ((int(_1158.x) * _1110) + gl_VertexID) * _1127;\n        int param_3 = _1115;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1158.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1194 = int(fa_skin[0].z);\n    int hp = _1194;\n    if (_1194 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1497 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1497) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1302;\n    if (has_prev)\n    {\n        _1302 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1302 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1317 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1617 = _1317.uv;\n    VertexData param_6 = _1317;\n    vertex(param_6);\n    _1617 = param_6.uv;\n    mat4 _1325 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1332 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _1351 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1332;\n    vec4 clip = _1351;\n    vec4 param_7 = _1351;\n    vec4 _1357 = fa_retro_snap(param_7);\n    clip = _1357;\n    vec2 param_8 = _1617;\n    vec4 param_9 = _1357;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_1325 * _1332).z;\n    fa_pre_r0 = vec3(_1325[0].x, _1325[1].x, _1325[2].x);\n    fa_pre_r1 = vec3(_1325[0].y, _1325[1].y, _1325[2].y);\n    fa_pre_r2 = vec3(_1325[0].z, _1325[1].z, _1325[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1302)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1332).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1579 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1579;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_141",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_262",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_429",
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
            "inst_name": "_1298",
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
            "inst_name": "_667",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
          },
          {
            "slot": 3,
            "stage": "vertex",
            "name": "fa_prev_pal_tex_fa_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 29,
            "sampler_slot": 11,
            "glsl_name": "fa_prev_pal_tex_fa_pal_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "shadow": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[21];\nlayout(binding = 0) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _135 = cross(model[1].xyz, model[2].xyz);\n    float _139 = (dot(model[0].xyz, _135) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_135 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _139, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _139), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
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
          }
        ],
        "uniform_blocks": [
          {
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_97",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_191",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _86 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_86 >> 16) & 255), float((_86 >> 8) & 255), float(_86 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _284 = int(fa_skin[0].y);\n    return (_284 == (-2)) ? fa_anim_header : _284;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _294 = fa_morph_header();\n    if (_294 < 0)\n    {\n        return;\n    }\n    int param = _294;\n    vec4 _303 = fa_pal_texel(param);\n    int _309 = min(int(_303.x), 64);\n    int _313 = int(_303.y);\n    int _318 = max(int(_303.z), 1);\n    int _322 = int(_303.w);\n    int _325 = _322 & 1;\n    int _326 = 1 + _325;\n    int _330 = _326 + ((_322 >> 1) & 1);\n    if (gl_VertexID >= _313)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _370;\n    for (int i = 0; i < _309; i++)\n    {\n        int param_1 = (_294 + 1) + (i >> 1);\n        vec4 _365 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _370 = _365.xy;\n        }\n        else\n        {\n            _370 = _365.zw;\n        }\n        int _388 = ((int(_370.x) * _313) + gl_VertexID) * _330;\n        int param_2 = _388;\n        int param_3 = _318;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _370.y);\n        if (shading)\n        {\n            if (_325 != 0)\n            {\n                int param_4 = _388 + 1;\n                int param_5 = _318;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _370.y);\n            }\n            if ((_322 & 2) != 0)\n            {\n                int param_6 = _388 + _326;\n                int param_7 = _318;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _370.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _447 = tangent;\n    vec3 _449 = _447.xyz + dt;\n    tangent.x = _449.x;\n    tangent.y = _449.y;\n    tangent.z = _449.z;\n    bool _463;\n    if (shading)\n    {\n        _463 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _463 = shading;\n    }\n    if (_463)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_322 & 2) != 0)\n        {\n            vec4 _479 = tangent;\n            vec4 _481 = tangent;\n            vec4 _486 = tangent;\n            vec3 _488 = _486.xyz * inversesqrt(max(dot(_479.xyz, _481.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _488.x;\n            tangent.y = _488.y;\n            tangent.z = _488.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _165 = cross(model[1].xyz, model[2].xyz);\n    float _169 = (dot(model[0].xyz, _165) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_165 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _169, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _169), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_127",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_221",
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
            "inst_name": "_281",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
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
          },
          {
            "slot": 2,
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _258 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _258) & 65535u);\n    return float((weights[i >> 1] >> _258) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _305 = int(fa_skin[1].x);\n    if (_305 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _322 = uintBitsToFloat(weights[i]);\n            int _335 = base + ((int(joints[i]) + ((_322 < 0.0) ? 256 : 0)) * 3);\n            float _338 = abs(_322);\n            int param = _335;\n            r0 += (fa_pal_texel(param) * _338);\n            int param_1 = _335 + 1;\n            r1 += (fa_pal_texel(param_1) * _338);\n            int param_2 = _335 + 2;\n            r2 += (fa_pal_texel(param_2) * _338);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _305)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _389 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_389 == 0.0)\n            {\n                break;\n            }\n            int _400 = base + (param_6 * 3);\n            total += _389;\n            int param_7 = _400;\n            r0 += (fa_pal_texel(param_7) * _389);\n            int param_8 = _400 + 1;\n            r1 += (fa_pal_texel(param_8) * _389);\n            int param_9 = _400 + 2;\n            r2 += (fa_pal_texel(param_9) * _389);\n        }\n        if ((_305 < 8) && (total > 0.0))\n        {\n            vec4 _438 = vec4(total);\n            r0 /= _438;\n            r1 /= _438;\n            r2 /= _438;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _76 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_76 >> 16) & 255), float((_76 >> 8) & 255), float(_76 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _154 = cross(model[1].xyz, model[2].xyz);\n    float _158 = (dot(model[0].xyz, _154) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_154 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _158, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _158), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _566 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _566;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_116",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_210",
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
            "inst_name": "_292",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _284 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _284) & 65535u);\n    return float((weights[i >> 1] >> _284) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _331 = int(fa_skin[1].x);\n    if (_331 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _348 = uintBitsToFloat(weights[i]);\n            int _361 = base + ((int(joints[i]) + ((_348 < 0.0) ? 256 : 0)) * 3);\n            float _364 = abs(_348);\n            int param = _361;\n            r0 += (fa_pal_texel(param) * _364);\n            int param_1 = _361 + 1;\n            r1 += (fa_pal_texel(param_1) * _364);\n            int param_2 = _361 + 2;\n            r2 += (fa_pal_texel(param_2) * _364);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _331)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _415 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_415 == 0.0)\n            {\n                break;\n            }\n            int _426 = base + (param_6 * 3);\n            total += _415;\n            int param_7 = _426;\n            r0 += (fa_pal_texel(param_7) * _415);\n            int param_8 = _426 + 1;\n            r1 += (fa_pal_texel(param_8) * _415);\n            int param_9 = _426 + 2;\n            r2 += (fa_pal_texel(param_9) * _415);\n        }\n        if ((_331 < 8) && (total > 0.0))\n        {\n            vec4 _464 = vec4(total);\n            r0 /= _464;\n            r1 /= _464;\n            r2 /= _464;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _102 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_102 >> 16) & 255), float((_102 >> 8) & 255), float(_102 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _543 = int(fa_skin[0].y);\n    return (_543 == (-2)) ? fa_anim_header : _543;\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _553 = fa_morph_header();\n    if (_553 < 0)\n    {\n        return;\n    }\n    int param = _553;\n    vec4 _562 = fa_pal_texel(param);\n    int _568 = min(int(_562.x), 64);\n    int _572 = int(_562.y);\n    int _577 = max(int(_562.z), 1);\n    int _581 = int(_562.w);\n    int _584 = _581 & 1;\n    int _585 = 1 + _584;\n    int _589 = _585 + ((_581 >> 1) & 1);\n    if (gl_VertexID >= _572)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _629;\n    for (int i = 0; i < _568; i++)\n    {\n        int param_1 = (_553 + 1) + (i >> 1);\n        vec4 _624 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _629 = _624.xy;\n        }\n        else\n        {\n            _629 = _624.zw;\n        }\n        int _647 = ((int(_629.x) * _572) + gl_VertexID) * _589;\n        int param_2 = _647;\n        int param_3 = _577;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _629.y);\n        if (shading)\n        {\n            if (_584 != 0)\n            {\n                int param_4 = _647 + 1;\n                int param_5 = _577;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _629.y);\n            }\n            if ((_581 & 2) != 0)\n            {\n                int param_6 = _647 + _585;\n                int param_7 = _577;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _629.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _706 = tangent;\n    vec3 _708 = _706.xyz + dt;\n    tangent.x = _708.x;\n    tangent.y = _708.y;\n    tangent.z = _708.z;\n    bool _722;\n    if (shading)\n    {\n        _722 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _722 = shading;\n    }\n    if (_722)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_581 & 2) != 0)\n        {\n            vec4 _738 = tangent;\n            vec4 _740 = tangent;\n            vec4 _745 = tangent;\n            vec3 _747 = _745.xyz * inversesqrt(max(dot(_738.xyz, _740.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _747.x;\n            tangent.y = _747.y;\n            tangent.z = _747.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _180 = cross(model[1].xyz, model[2].xyz);\n    float _184 = (dot(model[0].xyz, _180) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_180 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _184, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _184), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _833 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _833;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_12.world_pos, 1.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_142",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_236",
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
            "inst_name": "_318",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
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
          },
          {
            "slot": 2,
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
