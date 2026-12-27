{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "1ed2972b9098bc2793666fb23bd3f888310f1fddea3e7d367ad8ec2817c16370",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _419 = _278.world_pos;\n    fa_world_pos = _419;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_419, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _7052[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _10715;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _10715 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10715 = uv;\n    }\n    return _10715;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1916 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1923;\n    if (!_1916)\n    {\n        _1923 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1923 = _1916;\n    }\n    bool _1931;\n    if (!_1923)\n    {\n        _1931 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1931 = _1923;\n    }\n    bool _1938;\n    if (!_1931)\n    {\n        _1938 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1938 = _1931;\n    }\n    bool _1945;\n    if (!_1938)\n    {\n        _1945 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1945 = _1938;\n    }\n    if (_1945)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1955 = vec4(world_pos, 1.0);\n    float _1961 = dot(fa_mesh_fs_params[16], _1955);\n    if (!(_1961 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1983 = vec2(dot(fa_mesh_fs_params[14], _1955), dot(fa_mesh_fs_params[15], _1955)) / vec2(_1961);\n    int _1987 = int(fa_mesh_fs_params[18].x);\n    int _1991 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1991) + clamp(int(floor(((_1983.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1991 - 1)) * _1987)) + clamp(int(floor(((_1983.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1987 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2067 = fa_cluster_texel(param);\n    return ivec2(int(_2067.x), int(_2067.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _9034 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _9037 = fwidth(_9034);\n    bool _9040 = fa_mesh_fs_params[25].y > 0.5;\n    bool _9047;\n    if (!_9040)\n    {\n        _9047 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _9047 = _9040;\n    }\n    if (_9047)\n    {\n        fa_rt_slope = min(1.5 * _9037, 0.100000001490116119384765625 * _9034);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _9062 = fa_cluster_lookup(param);\n    fa_cl_slot = _9062.x;\n    fa_cl_local = _9062.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _10293;\n    if (info.x < 0.0)\n    {\n        _10293 = (-1.0) - info.x;\n    }\n    else\n    {\n        _10293 = info.x;\n    }\n    int _10304 = int(_10293);\n    int param = _10304 + (level >> 1);\n    vec4 _10311 = fa_vt_texel(param);\n    vec2 _10316;\n    if ((level & 1) == 0)\n    {\n        _10316 = _10311.xy;\n    }\n    else\n    {\n        _10316 = _10311.zw;\n    }\n    vec2 _10334 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _10337 = fract(uv);\n    vec2 _10351 = min(floor((_10337 * _10334) * vec2(0.0078125)), ceil(_10334 * vec2(0.0078125)) - vec2(1.0));\n    int _10367 = (int(_10316.x) + (int(_10351.y) * int(_10316.y))) + int(_10351.x);\n    int param_1 = (_10304 + 8) + (_10367 >> 2);\n    vec4 _10375 = fa_vt_texel(param_1);\n    int _10378 = _10367 & 3;\n    float _10382;\n    if (_10378 == 0)\n    {\n        _10382 = _10375.x;\n    }\n    else\n    {\n        float _10390;\n        if (_10378 == 1)\n        {\n            _10390 = _10375.y;\n        }\n        else\n        {\n            float _10398;\n            if (_10378 == 2)\n            {\n                _10398 = _10375.z;\n            }\n            else\n            {\n                _10398 = _10375.w;\n            }\n            _10390 = _10398;\n        }\n        _10382 = _10390;\n    }\n    float _10412 = max(_10382 - 1.0, 0.0);\n    float _10417 = floor(_10412 * 0.000244140625);\n    float _10422 = _10412 - (_10417 * 4096.0);\n    float _10426 = floor(_10422 * 0.015625);\n    vec2 _10442 = max(floor(info.yz * exp2(-_10417)), vec2(1.0));\n    return vec4((((vec2(_10422 - (_10426 * 64.0), _10426) * 136.0) + vec2(4.0)) + clamp((_10337 * _10442) - (min(floor(_10351 * exp2(float(level) - _10417)), ceil(_10442 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _10442 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _10495 = dx * info.yz;\n    vec2 _10500 = dy * info.yz;\n    float _10504 = dot(_10495, _10495);\n    float _10508 = dot(_10500, _10500);\n    float _10529 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10538 = clamp((0.5 * log2(max(max(min(_10504, _10508), max(_10504, _10508) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _10529);\n    float _10541 = floor(_10538);\n    weight = _10538 - _10541;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_10541);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_10541 + 1.0, _10529));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _10568 = dx * tap.zw;\n    vec2 _10573 = dy * tap.zw;\n    float _10581 = max(length(_10568), length(_10573)) * side;\n    float _10585;\n    if (_10581 > 4.0)\n    {\n        _10585 = 4.0 / _10581;\n    }\n    else\n    {\n        _10585 = 1.0;\n    }\n    return vec4(_10568 * _10585, _10573 * _10585);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _10627 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _10633 = min(_10627, vec2(128.0) - _10627);\n    vec3 _10646 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _10654 = bvec3(min(_10633.x, _10633.y) < 2.0);\n    return vec4(vec3(_10654.x ? vec3(0.0).x : _10646.x, _10654.y ? vec3(0.0).y : _10646.y, _10654.z ? vec3(0.0).z : _10646.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _10699 = fa_linear_to_srgb(param);\n        c = _10699;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _10707 = fa_srgb_to_linear(param_1);\n            c = _10707;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _765;\n    if (i.front_facing)\n    {\n        _765 = i.world_normal;\n    }\n    else\n    {\n        _765 = -i.world_normal;\n    }\n    vec3 _789 = normalize(i.world_tangent.xyz - (_765 * dot(_765, i.world_tangent.xyz)));\n    vec3 _816 = normalize(((_789 * m.x) + ((cross(_765, _789) * i.world_tangent.w) * m.y)) + (_765 * m.z));\n    vec3 _819;\n    if (i.front_facing)\n    {\n        _819 = _816;\n    }\n    else\n    {\n        _819 = -_816;\n    }\n    return _819;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _10844 = dFdx(i.uv);\n    vec2 _10848 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _10844;\n        vec2 param_3 = _10848;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _10844;\n        vec2 param_9 = _10848;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _10888 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _10844;\n        vec2 param_13 = _10848;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _10899 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _10888.xy, _10888.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _10899.xy, _10899.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _10958 = fa_tex_fix(param_21, param_22);\n    vec4 _16248 = base_t;\n    _16248.x = _10958.x;\n    _16248.y = _10958.y;\n    _16248.z = _10958.z;\n    base_t = _16248;\n    vec4 _10972 = (_16248 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _15897 = i.world_normal;\n    vec2 _15920 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _10992 = dFdx(i.uv);\n        vec2 _10996 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _10992;\n            vec2 param_26 = _10996;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _10992;\n            vec2 param_32 = _10996;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _11035 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _10992;\n            vec2 param_36 = _10996;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _11046 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _11035.xy, _11035.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _11046.xy, _11046.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _11105 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_11105 * 2.0) - vec3(1.0);\n        bool _11112 = fa_mesh_fs_params[58].w > 0.5;\n        bool _11119;\n        if (_11112)\n        {\n            _11119 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _11119 = _11112;\n        }\n        if (_11119)\n        {\n            _15920 = m.xy;\n        }\n        else\n        {\n            vec3 _11128 = m;\n            vec2 _11130 = _11128.xy * fa_mesh_fs_params[6].x;\n            vec3 _16257 = _11128;\n            _16257.x = _11130.x;\n            _16257.y = _11130.y;\n            m = _16257;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _16257;\n            _15897 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _11144 = dFdx(i.uv);\n    vec2 _11148 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _11144;\n        vec2 param_51 = _11148;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _11144;\n        vec2 param_57 = _11148;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _11187 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _11144;\n        vec2 param_61 = _11148;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _11198 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _11187.xy, _11187.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _11198.xy, _11198.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _11256 = fa_tex_fix(param_69, param_70);\n    vec4 _16261 = mrt;\n    _16261.x = _11256.x;\n    _16261.y = _11256.y;\n    _16261.z = _11256.z;\n    mrt = _16261;\n    vec2 _11280 = dFdx(i.uv);\n    vec2 _11284 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _11280;\n        vec2 param_74 = _11284;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _11280;\n        vec2 param_80 = _11284;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _11323 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _11280;\n        vec2 param_84 = _11284;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _11334 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _11323.xy, _11323.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _11334.xy, _11334.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _11393 = fa_tex_fix(param_92, param_93);\n    vec2 _11405 = dFdx(i.uv);\n    vec2 _11409 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _11405;\n        vec2 param_97 = _11409;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _11405;\n        vec2 param_103 = _11409;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _11448 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _11405;\n        vec2 param_107 = _11409;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _11459 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _11448.xy, _11448.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _11459.xy, _11459.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _11523 = fa_tex_fix(param_115, param_116);\n    float _15902 = fa_mesh_fs_params[20].x;\n    float _15903 = fa_mesh_fs_params[20].y;\n    float _15906 = fa_mesh_fs_params[20].z;\n    float _15905 = fa_mesh_fs_params[21].w;\n    float _15908 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _15902 *= _11393.y;\n            _15903 *= _11393.z;\n            _15905 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _15906 *= mrt.x;\n            _15908 *= mrt.w;\n        }\n    }\n    return Surface(_10972.xyz, _10972.w, _15897, clamp(fa_mesh_fs_params[5].x * _11256.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _11256.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_11393.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _11523), _15902, _15903, fa_mesh_fs_params[21].xyz, _15905, _15906, fa_mesh_fs_params[20].w, _15908, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _15920);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo = vec3(fa_mesh_fs_params[12].w * (-0.25));\n    s.alpha = 1.0;\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2147 = rect.zw - rect.xy;\n    vec2 _2151 = _2147 * atlas;\n    vec2 _2155 = ddx * _2151;\n    vec2 _2159 = ddy * _2151;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2147), clamp(0.5 * log2(max(max(dot(_2155, _2155), dot(_2159, _2159)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2192 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2199;\n    if (!_2192)\n    {\n        _2199 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2199 = _2192;\n    }\n    if (_2199)\n    {\n        return;\n    }\n    vec3 _2205 = dFdx(world_pos);\n    vec3 _2208 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2212 = fa_cluster_texel(param);\n    int _2216 = int(_2212.w);\n    if (_2216 < 1)\n    {\n        return;\n    }\n    int _2226 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2226;\n    vec4 _2230 = fa_light_texel(param_1);\n    vec2 _2233 = _2230.yz;\n    int _2237 = int(_2230.w);\n    int param_2 = _2226 + 1;\n    vec4 _2242 = fa_light_texel(param_2);\n    float _2243 = _2242.x;\n    int _2249 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2253 = int(_2212.z);\n    vec3 _2518;\n    for (int k = 0; k < _2216; k++)\n    {\n        int _2266 = _2253 + k;\n        int param_3 = _2237 + (_2266 >> 2);\n        int _2283 = (_2226 + 2) + (int(fa_light_texel(param_3)[_2266 & 3]) * 7);\n        int param_4 = _2283 + 6;\n        vec4 _2288 = fa_light_texel(param_4);\n        if (((int(_2288.w + 0.5) >> _2249) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2283;\n        vec4 _2303 = fa_light_texel(param_5);\n        int param_6 = _2283 + 1;\n        vec4 _2308 = fa_light_texel(param_6);\n        int param_7 = _2283 + 2;\n        vec4 _2313 = fa_light_texel(param_7);\n        vec3 _2316 = _2303.xyz;\n        float _2321 = dot(_2316, world_pos) + _2303.w;\n        vec3 _2323 = _2308.xyz;\n        float _2328 = dot(_2323, world_pos) + _2308.w;\n        vec3 _2330 = _2313.xyz;\n        float _2335 = dot(_2330, world_pos) + _2313.w;\n        bool _2340 = abs(_2321) > 0.5;\n        bool _2348;\n        if (!_2340)\n        {\n            _2348 = abs(_2328) > 0.5;\n        }\n        else\n        {\n            _2348 = _2340;\n        }\n        bool _2356;\n        if (!_2348)\n        {\n            _2356 = abs(_2335) > 0.5;\n        }\n        else\n        {\n            _2356 = _2348;\n        }\n        if (_2356)\n        {\n            continue;\n        }\n        float _2371 = clamp(dot(geo_normal, normalize(_2330)) * _2288.z, 0.0, 1.0);\n        if (_2371 <= 0.0)\n        {\n            continue;\n        }\n        float _2391 = (clamp((0.5 - abs(_2335)) * 10.0, 0.0, 1.0) * _2371) * _2288.x;\n        vec2 _2399 = vec2(_2321 + 0.5, 0.5 - _2328);\n        vec2 _2409 = vec2(dot(_2316, _2205), dot(_2323, _2205));\n        vec2 _2419 = vec2(dot(_2316, _2208), dot(_2323, _2208));\n        int param_8 = _2283 + 5;\n        vec4 _2424 = fa_light_texel(param_8);\n        int param_9 = _2283 + 3;\n        vec4 _2429 = fa_light_texel(param_9);\n        int param_10 = _2283 + 4;\n        vec4 _2434 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2424.xyz;\n        bool _2444 = _2429.z > _2429.x;\n        if (_2444)\n        {\n            vec4 param_11 = _2429;\n            vec2 param_12 = _2399;\n            vec2 param_13 = _2233;\n            vec2 param_14 = _2409;\n            vec2 param_15 = _2419;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2243 > 0.5) && (_2243 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2470 = fa_dc_to_linear(param_16);\n                vec4 _15998 = tx;\n                _15998.x = _2470.x;\n                _15998.y = _2470.y;\n                _15998.z = _2470.z;\n                tx = _15998;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2391 * tex_a) * _2424.w, 0.0, 1.0)));\n        if (_2434.z > _2434.x)\n        {\n            vec4 param_17 = _2434;\n            vec2 param_18 = _2399;\n            vec2 param_19 = _2233;\n            vec2 param_20 = _2409;\n            vec2 param_21 = _2419;\n            vec4 _2514 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2243 > 1.5)\n            {\n                vec3 param_22 = _2514.xyz;\n                vec3 _2524 = fa_dc_to_srgb(param_22);\n                _2518 = _2524;\n            }\n            else\n            {\n                _2518 = _2514.xyz;\n            }\n            vec3 _2533 = (_2518 * 2.0) - vec3(1.0);\n            vec2 _2538 = _2533.xy * _2288.y;\n            vec3 _2560 = (normalize(_2316) * _2538.x) + (normalize(_2323) * _2538.y);\n            vec3 _2563 = normalize(normal);\n            normal = normalize(mix(_2563, normalize((_2563 * max(_2533.z, 0.0500000007450580596923828125)) + (_2560 - (_2563 * dot(_2563, _2560)))), vec3(clamp(_2391 * (_2444 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _11852 = ix < org.x;\n    bool _11861;\n    if (!_11852)\n    {\n        _11861 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11861 = _11852;\n    }\n    bool _11869;\n    if (!_11861)\n    {\n        _11869 = iz < org.y;\n    }\n    else\n    {\n        _11869 = _11861;\n    }\n    bool _11878;\n    if (!_11869)\n    {\n        _11878 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11878 = _11869;\n    }\n    if (_11878)\n    {\n        return 0.0;\n    }\n    int _11888 = ((ix & 31) * 32) + (iz & 31);\n    int _11893 = base + (_11888 >> 2);\n    vec4 _11904 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_11893 & 1023, _11893 >> 10), 0);\n    int _11907 = _11888 & 3;\n    float _11911;\n    if (_11907 == 0)\n    {\n        _11911 = _11904.x;\n    }\n    else\n    {\n        float _11919;\n        if (_11907 == 1)\n        {\n            _11919 = _11904.y;\n        }\n        else\n        {\n            float _11927;\n            if (_11907 == 2)\n            {\n                _11927 = _11904.z;\n            }\n            else\n            {\n                _11927 = _11904.w;\n            }\n            _11919 = _11927;\n        }\n        _11911 = _11919;\n    }\n    return float(y < (_11911 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _11957 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _11962 = _11957.xz - vec2(0.5);\n    vec2 _11965 = floor(_11962);\n    vec2 _11969 = _11962 - _11965;\n    int _11973 = int(_11965.x);\n    int _11977 = int(_11965.y);\n    int _11981 = int(fa_mesh_fs_params[68].x);\n    ivec2 _11989 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _11973;\n    int param_1 = _11977;\n    float _11997 = _11957.y;\n    float param_2 = _11997;\n    int param_3 = _11981;\n    ivec2 param_4 = _11989;\n    int _12005 = _11973 + 1;\n    int param_5 = _12005;\n    int param_6 = _11977;\n    float param_7 = _11997;\n    int param_8 = _11981;\n    ivec2 param_9 = _11989;\n    int _12019 = _11977 + 1;\n    int param_10 = _11973;\n    int param_11 = _12019;\n    float param_12 = _11997;\n    int param_13 = _11981;\n    ivec2 param_14 = _11989;\n    int param_15 = _12005;\n    int param_16 = _12019;\n    float param_17 = _11997;\n    int param_18 = _11981;\n    ivec2 param_19 = _11989;\n    float _12049 = _11969.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _12049), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _12049), _11969.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _11639 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _11649 = _11639 + vec3(dot(_11639, _11639.yzx + vec3(33.3300018310546875)));\n    return fract((_11649.x + _11649.y) * _11649.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _11663 = floor(p);\n    vec2 _11666 = fract(p);\n    vec2 _11674 = (_11666 * _11666) * (vec2(3.0) - (_11666 * 2.0));\n    vec2 _11679 = mod(_11663, vec2(period));\n    vec2 _11686 = mod(_11663 + vec2(1.0), vec2(period));\n    vec2 param = _11679;\n    vec2 param_1 = vec2(_11686.x, _11679.y);\n    float _11698 = _11674.x;\n    vec2 param_2 = vec2(_11679.x, _11686.y);\n    vec2 param_3 = _11686;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _11698), mix(fa_hash21(param_2), fa_hash21(param_3), _11698), _11674.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _11741 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_11741 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _11749 = xz * 3.0;\n    vec2 _11755 = mod(floor(_11749), vec2(3840.0));\n    vec2 param = _11755 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _11773 = fract(_11749) - vec2(0.5);\n    vec2 param_1 = _11755 + vec2(3.0);\n    vec2 param_2 = _11755 + vec2(29.0);\n    vec2 _11791 = _11773 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _11755 + vec2(17.0);\n    float _11803 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _11806 = length(_11791);\n    float _11811 = _11806 - (_11803 * 0.3499999940395355224609375);\n    return (_11791 / vec2(max(_11806, 9.9999997473787516355514526367188e-05))) * ((sin(_11811 * 70.0) * (((1.0 - _11803) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_11811)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_11773.x), abs(_11773.y))))) * _11741);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _12065 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _12065;\n    float _12069 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _12069;\n    float _12073 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _12073;\n    if (((_12065 <= 0.0) && (_12069 <= 0.0)) && (_12073 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _12091 = 1.0 - fa_shelter(param);\n    float _12093 = wet;\n    float _12094 = _12093 * _12091;\n    wet = _12094;\n    float _12096 = snow;\n    float _12097 = _12096 * _12091;\n    snow = _12097;\n    float _12099 = pud;\n    float _12100 = _12099 * _12091;\n    pud = _12100;\n    if (((_12094 <= 0.0) && (_12097 <= 0.0)) && (_12100 <= 0.0))\n    {\n        return;\n    }\n    vec3 _12115 = s.normal;\n    float _12119 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_12115).y);\n    float _12122 = s.metallic;\n    float _12124 = 1.0 - clamp(_12122, 0.0, 1.0);\n    float _12128 = 1.0 - _12119;\n    float _12129 = wet * _12128;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _12129) * _12124));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _12129);\n    float _12152 = (0.300000011920928955078125 * _12129) * _12124;\n    if (_12152 > s.clearcoat)\n    {\n        s.clearcoat = _12152;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _12165;\n    if (pud > 0.0)\n    {\n        _12165 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _12165 = 0.0;\n    }\n    if (_12165 > 0.0)\n    {\n        vec2 _12183 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _12183 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_12183 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _12216 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _12165) * _12128;\n        if (_12216 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_12216));\n            float _12231 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_12231 > 0.0)\n            {\n                vec2 param_5 = _12183;\n                float param_6 = _12231;\n                float param_7 = fa_footprint;\n                vec2 _12243 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_12243.x, 0.0, _12243.y) * _12216);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _12216));\n            s.metallic *= (1.0 - _12216);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _12216);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _12216);\n            s.clearcoat = max(s.clearcoat, _12216);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_12119 * 0.949999988079071044921875));\n    s.metallic *= _12128;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _12119);\n    s.clearcoat *= _12128;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _12945 = float(3 << rootLevel);\n    float span = _12945;\n    vec3 _12951 = floor(rel / vec3(_12945));\n    bool _12954 = any(lessThan(_12951, vec3(0.0)));\n    bool _12962;\n    if (!_12954)\n    {\n        _12962 = any(greaterThanEqual(_12951, dims));\n    }\n    else\n    {\n        _12962 = _12954;\n    }\n    if (_12962)\n    {\n        return 0;\n    }\n    int _12982 = int((_12951.x + (dims.x * (_12951.y + (dims.y * _12951.z)))) + 0.5);\n    int param = base + (_12982 / 4);\n    int code = int(fa_light_texel(param)[_12982 & 3]);\n    vec3 org = _12951 * span;\n    int _13000 = rootLevel + 2;\n    for (int k = 0; (k < _13000) && (code > 0); k++)\n    {\n        float _13013 = span;\n        float _13014 = _13013 * 0.5;\n        span = _13014;\n        vec3 _13016 = org;\n        vec3 _13021 = step(_13016 + vec3(_13014), rel);\n        org = _13016 + (_13021 * _13014);\n        int _13039 = int(((_13021.x + (2.0 * _13021.y)) + (4.0 * _13021.z)) + 0.5);\n        int param_1 = (base + code) + (_13039 / 4);\n        code = int(fa_light_texel(param_1)[_13039 & 3]);\n    }\n    int _13056;\n    if (code < 0)\n    {\n        _13056 = -code;\n    }\n    else\n    {\n        _13056 = 0;\n    }\n    return _13056;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _6158 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6161 = _6158.x;\n    float _6163 = _6158.z;\n    vec2 e = vec2(_6161, _6163);\n    if (_6158.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_6163)) * ((_6161 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6161)) * ((_6163 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _13071 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _13079 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _13087 = fa_light_texel(param_2);\n    float _13091 = max(_13071.w, 9.9999997473787516355514526367188e-05);\n    vec3 _13099 = (fa_world_pos - _13071.xyz) / vec3(_13091);\n    int _13106 = region + int(_13087.x + 0.5);\n    int param_3 = _13106;\n    vec3 param_4 = _13099;\n    vec3 param_5 = _13079.xyz;\n    int param_6 = int(_13079.w + 0.5);\n    int _13120 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_13120 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _13134 = _13099 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _13138 = _13106 + _13120;\n    int param_7 = _13138;\n    vec4 _13140 = fa_light_texel(param_7);\n    bool _13144 = _13140.x < 0.0;\n    int _13147;\n    if (_13144)\n    {\n        _13147 = min(int(_13140.y + 0.5), 8);\n    }\n    else\n    {\n        _13147 = 1;\n    }\n    float _13161 = 0.3257350027561187744140625 * n.y;\n    float _13165 = 0.3257350027561187744140625 * n.z;\n    float _13169 = 0.3257350027561187744140625 * n.x;\n    float _13176 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _13183 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _13192 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _13199 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _13212 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _13222 = 8 + int(_13087.w);\n    int _13234;\n    float _13390;\n    float _13403;\n    float _13417;\n    for (int i = 0; i < _13147; i++)\n    {\n        if (_13144)\n        {\n            int param_8 = (_13138 + 1) + (i / 4);\n            _13234 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _13234 = _13120;\n        }\n        vec4 brick = _13140;\n        if (_13144)\n        {\n            int param_9 = _13106 + _13234;\n            brick = fa_light_texel(param_9);\n        }\n        int _13267 = int(brick.x + 0.5);\n        int _13270 = _13267 & 15;\n        float _13274 = float(1 << _13270);\n        bool _13277 = !_13144;\n        bool _13283;\n        if (_13277)\n        {\n            _13283 = (_13267 & 16) != 0;\n        }\n        else\n        {\n            _13283 = _13277;\n        }\n        bool _13287 = (_13267 & 32) != 0;\n        vec3 spot = _13099;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_13144)\n        {\n            vec3 _13296 = spot;\n            vec3 _13305 = clamp(_13296, brick.yzw, brick.yzw + vec3(3.0 * _13274));\n            float _13312 = 1.0 - (length(_13296 - _13305) / _13274);\n            within = _13312;\n            spot = _13305;\n            if (!(_13312 > 0.0))\n            {\n                continue;\n            }\n            float _13322 = 1.0 - within;\n            pull = within / max(_13322 * _13322, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _13091 * _13274;\n            info.x = float(_13270);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _13349 = (spot - brick.yzw) / vec3(_13274);\n        vec3 _13352 = floor(_13349);\n        vec3 _13353 = clamp(_13352, vec3(0.0), vec3(2.0));\n        vec3 _13358 = clamp(_13349 - _13353, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _13222; k++)\n        {\n            float _13376 = float(k & 1);\n            float _13380 = float((k >> 1) & 1);\n            float _13384 = float((k >> 2) & 1);\n            if (_13376 > 0.5)\n            {\n                _13390 = _13358.x;\n            }\n            else\n            {\n                _13390 = 1.0 - _13358.x;\n            }\n            if (_13380 > 0.5)\n            {\n                _13403 = _13358.y;\n            }\n            else\n            {\n                _13403 = 1.0 - _13358.y;\n            }\n            if (_13384 > 0.5)\n            {\n                _13417 = _13358.z;\n            }\n            else\n            {\n                _13417 = 1.0 - _13358.z;\n            }\n            float w = (_13390 * _13403) * _13417;\n            vec3 _13431 = _13353 + vec3(_13376, _13380, _13384);\n            int _13444 = int(((_13431.x + (4.0 * _13431.y)) + (16.0 * _13431.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13106 + _13234) + 1) + (_13444 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _13464 = int(blocks[_13444 & 3]);\n            if (_13464 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_13464 < 0))\n            {\n                continue;\n            }\n            vec2 _13491 = vec2(float(_13464 % 102) * 10.0, 1024.0 + (float(_13464 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_13287)\n            {\n                vec2 param_11 = _13491 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _13514 = ((_13134 - (brick.yzw + (_13431 * _13274))) * _13091) - moved;\n            float _13517 = length(_13514);\n            if (_13517 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _13526 = _13514 / vec3(_13517);\n                float _13533 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_13526, n)) * 0.5);\n                w *= (_13533 * _13533);\n                if (!_13283)\n                {\n                    vec3 param_12 = _13526;\n                    vec2 param_13 = (_13491 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _13554 = fa_gi_fetch(param_13);\n                    float _13561 = min(_13517 / _13087.y, 1.0);\n                    float _13564 = _13554.x;\n                    if (_13561 > _13564)\n                    {\n                        float _13577 = max(_13554.y - (_13564 * _13564), 0.0);\n                        float _13582 = _13561 - _13564;\n                        float _13591 = _13577 / max(_13577 + (_13582 * _13582), 9.9999999600419720025001879548654e-13);\n                        w *= ((_13591 * _13591) * _13591);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _13491 + vec2(0.5, 10.5);\n            vec4 _13611 = fa_gi_fetch(param_14);\n            vec2 param_15 = _13491 + vec2(1.5, 10.5);\n            vec4 _13616 = fa_gi_fetch(param_15);\n            vec2 param_16 = _13491 + vec2(2.5, 10.5);\n            vec4 _13621 = fa_gi_fetch(param_16);\n            vec2 param_17 = _13491 + vec2(3.5, 10.5);\n            vec4 _13626 = fa_gi_fetch(param_17);\n            vec2 param_18 = _13491 + vec2(4.5, 10.5);\n            vec4 _13631 = fa_gi_fetch(param_18);\n            vec2 param_19 = _13491 + vec2(5.5, 10.5);\n            vec4 _13636 = fa_gi_fetch(param_19);\n            vec2 param_20 = _13491 + vec2(6.5, 10.5);\n            here += ((((((((((_13611.xyz * 0.2820948064327239990234375) + (vec3(_13611.w, _13616.xy) * _13161)) + (vec3(_13616.zw, _13621.x) * _13165)) + (_13621.yzw * _13169)) + (_13626.xyz * _13176)) + (vec3(_13626.w, _13631.xy) * _13183)) + (vec3(_13631.zw, _13636.x) * _13192)) + (_13636.yzw * _13199)) + (fa_gi_fetch(param_20).xyz * _13212)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _13727 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_13727 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_13727 / total));\n        weights += _13727;\n        if (_13277 || (_13727 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13352, vec3(1.0)), 2.0);\n        }\n        if (_13144 && (_13727 > strongest))\n        {\n            strongest = _13727;\n            spacing = _13091 * _13274;\n            info.x = float(_13270);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _13087.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _13801 = !moving;\n    bool _13808;\n    if (_13801)\n    {\n        _13808 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _13808 = _13801;\n    }\n    if (_13808)\n    {\n        return;\n    }\n    vec4 _13813 = slot;\n    float _13815 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _13813;\n    spacing = _13815;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _13824 = left * layer.w;\n    bool _13827 = !(left > 0.001000000047497451305389404296875);\n    bool _13834;\n    if (!_13827)\n    {\n        _13834 = !(_13824 > 0.0);\n    }\n    else\n    {\n        _13834 = _13827;\n    }\n    if (_13834)\n    {\n        return;\n    }\n    acc += (layer.xyz * _13824);\n    left -= _13824;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _13852 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _13857 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _13857) && (i < 8); i++)\n    {\n        int param = _13852;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _13899 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _13899;\n        if (!(_13899.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_13857 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6978 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6986 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6989 = int(_6978);\n    int _6992 = int(_6986);\n    float _7002 = _6986 - float(_6992);\n    int _7056 = (_6989 * 9) + _6992;\n    int _7076 = ((_6989 + 1) * 9) + _6992;\n    return mix(mix(_7052[_7056], _7052[_7056 + 1], _7002), mix(_7052[_7076], _7052[_7076 + 1], _7002), _6978 - float(_6989));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _15806 = false;\n    float _15807 = 1.0;\n    float _15808 = 1.0;\n    float _15809 = 1.0;\n    float _15810 = 0.0;\n    float _15811 = 0.0;\n    float _15812 = 0.0;\n    float _15813 = 0.0;\n    float _15815 = 1.0;\n    bool _15816 = false;\n    vec3 _15817 = vec3(0.0);\n    float _15818 = 1.0;\n    float _15819 = 1.0;\n    float _15820 = 1.0;\n    float _15821 = 0.0;\n    float _15822 = 0.0;\n    vec3 _15823 = vec3(1.0, 0.0, 0.0);\n    vec3 _15824 = vec3(0.0, 0.0, 1.0);\n    float _15825 = 1.0;\n    float _15826 = 1.0;\n    bool _15827 = false;\n    float _15828 = 0.0;\n    vec3 _15829 = vec3(1.0, 0.0, 0.0);\n    float _15830 = 0.0;\n    float _15831 = 0.0;\n    vec3 _15832 = vec3(1.0);\n    float _15833 = 0.0;\n    float _7135 = clamp(s.specular, 0.0, 1.0);\n    float _7139 = clamp(s.ior, 1.0, 3.0);\n    bool _7144 = (_7135 != 1.0) || (_7139 != 1.5);\n    bool _7152;\n    if (!_7144)\n    {\n        _7152 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _7152 = _7144;\n    }\n    if (_7152)\n    {\n        float _7160 = (_7139 - 1.0) / (_7139 + 1.0);\n        f0 = mix(min(vec3(_7160 * _7160) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _7135, s.albedo, vec3(metallic));\n        _15807 = mix(_7135, 1.0, metallic);\n        _15806 = true;\n    }\n    float _7187 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_7187 > 0.0)\n    {\n        float _7195 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _15810 = _7187;\n        _15811 = _7195;\n        float _7202 = _7195 * _7195;\n        _15812 = _7202;\n        _15813 = _7202 * _7202;\n        float _7214 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _15815 = _7214;\n        _15808 = 1.0 - (_7187 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _7214, 0.0, 1.0), 5.0))));\n        _15806 = true;\n    }\n    vec3 _7233 = max(s.sheen_color, vec3(0.0));\n    float _7242 = max(_7233.x, max(_7233.y, _7233.z));\n    if (_7242 > 0.0)\n    {\n        float _7250 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _15816 = true;\n        _15817 = _7233;\n        _15818 = _7250;\n        _15819 = _7250 * _7250;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7250;\n        float _7267 = fa_sheen_albedo(param, param_1);\n        _15821 = _7267;\n        _15820 = 1.0 - min(_7242 * _7267, 1.0);\n        _15806 = true;\n    }\n    _15809 = _15808 * _15820;\n    float _7286 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_7286 != 0.0)\n    {\n        vec3 _7301 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _7301;\n        if (dot(_7301, _7301) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7313 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_7313.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7313.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7313.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7317 = t;\n        vec3 _7318 = normalize(_7317);\n        t = _7318;\n        vec3 _7343 = normalize((_7318 * cos(s.anisotropy_rotation)) + ((cross(n, _7318) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _15823 = _7343;\n        _15824 = cross(n, _7343);\n        float _7353 = roughness * roughness;\n        float _7359 = mix(_7353, 1.0, _7286 * _7286);\n        bool _7361 = _7286 > 0.0;\n        _15825 = _7361 ? _7359 : _7353;\n        _15826 = _7361 ? _7353 : _7359;\n        _15822 = _7286;\n        _15806 = true;\n    }\n    float _7378 = clamp(s.hair, 0.0, 1.0);\n    if (_7378 > 0.0)\n    {\n        vec3 _7393 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _7393;\n        if (dot(_7393, _7393) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7404 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_7404.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7404.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7404.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7408 = t_1;\n        vec3 _7409 = normalize(_7408);\n        t_1 = _7409;\n        vec3 _7418 = cross(n, _7409) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _15829 = normalize((t_1 * s.hair_flow.x) + (_7418 * s.hair_flow.y));\n        }\n        else\n        {\n            _15829 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7418 * sin(s.anisotropy_rotation)));\n        }\n        _15827 = true;\n        _15828 = _7378;\n        _15830 = clamp(s.hair_shift, -1.0, 1.0);\n        _15831 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _15832 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _15833 = clamp(s.hair_wrap, 0.0, 1.0) * _7378;\n        _15806 = true;\n    }\n    return FaLayers(_15806, _15807, _15808, _15809, _15810, _15811, _15812, _15813, i.world_normal, _15815, _15816, _15817, _15818, _15819, _15820, _15821, _15822, _15823, _15824, _15825, _15826, _15827, _15828, _15829, _15830, _15831, _15832, _15833);\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _6138 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _6138;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6790 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6795 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6790 > 0.0005000000237487256526947021484375)\n    {\n        if (_6795)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6790;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6790;\n        }\n    }\n    bool _6845 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6845)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6876 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6876)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6795 || _6845) || _6876)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _12331 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _12336 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _12341 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _12346 = fa_light_texel(param_3);\n    bool _12349 = _12346.z < 0.5;\n    bool _12357;\n    if (!_12349)\n    {\n        _12357 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _12357 = _12349;\n    }\n    if (_12357)\n    {\n        return vec3(0.0);\n    }\n    float _12364 = max(_12331.w, 9.9999997473787516355514526367188e-05);\n    vec3 _12367 = _12336.xyz;\n    vec3 _12371 = _12331.xyz;\n    vec3 _12375 = (fa_world_pos - _12371) / vec3(_12364);\n    vec3 _12384 = min(_12375 + vec3(0.5), (_12367 - vec3(0.5)) - _12375);\n    float _12393 = min(_12384.x, min(_12384.y, _12384.z));\n    if (!(_12393 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _12408 = _12367 - vec3(1.0);\n    vec3 _12409 = clamp(_12375, vec3(0.0), _12408);\n    vec3 _12417 = min(floor(_12409), max(_12367 - vec3(2.0), vec3(0.0)));\n    vec3 _12421 = _12409 - _12417;\n    vec3 _12432 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _12364));\n    int _12437 = int(_12341.y + 0.5);\n    float _12442 = 0.3257350027561187744140625 * n.y;\n    float _12446 = 0.3257350027561187744140625 * n.z;\n    float _12450 = 0.3257350027561187744140625 * n.x;\n    float _12457 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12464 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12473 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12480 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12493 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _12500 = 8 + int(_12346.w);\n    float _12527;\n    float _12540;\n    float _12554;\n    for (int k = 0; k < _12500; k++)\n    {\n        float _12513 = float(k & 1);\n        float _12517 = float((k >> 1) & 1);\n        float _12521 = float((k >> 2) & 1);\n        if (_12513 > 0.5)\n        {\n            _12527 = _12421.x;\n        }\n        else\n        {\n            _12527 = 1.0 - _12421.x;\n        }\n        if (_12517 > 0.5)\n        {\n            _12540 = _12421.y;\n        }\n        else\n        {\n            _12540 = 1.0 - _12421.y;\n        }\n        if (_12521 > 0.5)\n        {\n            _12554 = _12421.z;\n        }\n        else\n        {\n            _12554 = 1.0 - _12421.z;\n        }\n        float _12564 = (_12527 * _12540) * _12554;\n        if (!(_12564 > 0.0))\n        {\n            continue;\n        }\n        vec3 _12577 = min(_12417 + vec3(_12513, _12517, _12521), _12408);\n        int _12597 = int(((_12341.x + _12577.x) + (_12336.x * (_12577.y + (_12336.y * _12577.z)))) + 0.5);\n        vec2 _12611 = vec2(float(_12597 % _12437) * 10.0, 1024.0 + (float(_12597 / _12437) * 11.0));\n        vec2 param_4 = _12611 + vec2(9.5, 10.5);\n        vec4 _12619 = fa_gi_fetch(param_4);\n        bool _12622 = _12619.y < 0.5;\n        bool _12631;\n        if (!_12622)\n        {\n            _12631 = _12619.x > _12346.y;\n        }\n        else\n        {\n            _12631 = _12622;\n        }\n        if (_12631)\n        {\n            continue;\n        }\n        vec3 _12643 = _12432 - (_12371 + (_12577 * _12364));\n        float _12646 = length(_12643);\n        vec3 _12652 = _12643 / vec3(max(_12646, 9.9999997473787516355514526367188e-05));\n        float _12662 = max(9.9999997473787516355514526367188e-05, (dot(-_12652, n) + 1.0) * 0.5);\n        float w = _12564 * (_12662 * _12662);\n        vec3 param_5 = _12652;\n        vec2 param_6 = (_12611 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _12681 = fa_gi_fetch(param_6);\n        float _12688 = _12646 / max(_12341.z, 9.9999997473787516355514526367188e-05);\n        float _12691 = _12681.x;\n        if (_12688 > _12691)\n        {\n            float _12704 = max(_12681.y - (_12691 * _12691), 0.0);\n            float _12709 = _12688 - _12691;\n            float _12718 = _12704 / max(_12704 + (_12709 * _12709), 9.9999999600419720025001879548654e-13);\n            w *= ((_12718 * _12718) * _12718);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _12611 + vec2(0.5, 10.5);\n        vec2 param_8 = _12611 + vec2(1.5, 10.5);\n        vec2 param_9 = _12611 + vec2(2.5, 10.5);\n        vec2 param_10 = _12611 + vec2(3.5, 10.5);\n        vec2 param_11 = _12611 + vec2(4.5, 10.5);\n        vec2 param_12 = _12611 + vec2(5.5, 10.5);\n        vec2 param_13 = _12611 + vec2(6.5, 10.5);\n        vec2 param_14 = _12611 + vec2(7.5, 10.5);\n        vec2 param_15 = _12611 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _12442)) + (fa_gi_fetch(param_9).xyz * _12446)) + (fa_gi_fetch(param_10).xyz * _12450)) + (fa_gi_fetch(param_11).xyz * _12457)) + (fa_gi_fetch(param_12).xyz * _12464)) + (fa_gi_fetch(param_13).xyz * _12473)) + (fa_gi_fetch(param_14).xyz * _12480)) + (fa_gi_fetch(param_15).xyz * _12493)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_12393 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _12842;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _12842 = _12346.x;\n    }\n    else\n    {\n        _12842 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_12341.w * _12842);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _12862 = fa_mesh_fs_params[71].x > 0.0;\n    bool _12870;\n    if (_12862)\n    {\n        _12870 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _12870 = _12862;\n    }\n    vec4 _12871;\n    if (_12870)\n    {\n        _12871 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _12871 = fa_mesh_fs_params[0];\n    }\n    vec3 _12883 = normalize(_12871.xyz - fa_world_pos);\n    int _12888 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _12893 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _12893) && (k < 8); k++)\n    {\n        int param = _12888 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _12883;\n        vec3 _12918 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12923 = param_3 * left;\n        acc += (_12918 * _12923);\n        left -= _12923;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _14236 = 1.0 - fa_pv_cover;\n    float left = _14236;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_14236 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _14251 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _14251;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _14292 = vec4(fa_world_pos, 1.0);\n        vec2 _14311 = vec2(dot(fa_mesh_fs_params[26], _14292), dot(fa_mesh_fs_params[27], _14292)) / vec2(max(dot(fa_mesh_fs_params[28], _14292), 9.9999997473787516355514526367188e-05));\n        float _14320;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _14320 = (_14311.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _14320 = 0.5 - (_14311.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_14311.x * 0.5) + 0.5, _14320) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8964;\n    if (fa_lm.z > 0.5)\n    {\n        _8964 = 0.0;\n    }\n    else\n    {\n        _8964 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _8980 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_8964 >= 1.0) && (!_8980))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _8995 = fa_light_texel(param_1);\n    bool _9010;\n    if (_8980)\n    {\n        _9010 = (int(_8995.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _9010 = _8980;\n    }\n    if (_9010)\n    {\n        return 0.0;\n    }\n    bool _9015 = _8964 < 1.0;\n    bool _9021;\n    if (_9015)\n    {\n        _9021 = _8995.w > 0.5;\n    }\n    else\n    {\n        _9021 = _9015;\n    }\n    return _9021 ? _8964 : 1.0;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _9283 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _9289;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _9289 = normalize(_9283);\n    }\n    else\n    {\n        _9289 = normalize(_9283 - world_pos);\n    }\n    vec3 _9304;\n    if (dot(gn, _9289) < 0.0)\n    {\n        _9304 = -gn;\n    }\n    else\n    {\n        _9304 = gn;\n    }\n    return _9304;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1145 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1158 = (c - (ru * hx)) - p;\n        vec3 _1164 = ru * (2.0 * hx);\n        float _1170 = max(dot(_1164, _1164), 9.9999999392252902907785028219223e-09);\n        float _1174 = dot(_1158, _1164);\n        float t = clamp((-_1174) / _1170, 0.0, 1.0);\n        if (_1145)\n        {\n            float _1189 = dot(r, _1164);\n            float _1195 = _1170 - (_1189 * _1189);\n            if (abs(_1195) > (9.9999997473787516355514526367188e-06 * _1170))\n            {\n                t = clamp(((dot(r, _1158) * _1189) - _1174) / _1195, 0.0, 1.0);\n            }\n        }\n        return (p + _1158) + (_1164 * t);\n    }\n    vec3 q = p;\n    float _1227 = dot(r, axis);\n    bool _1235;\n    if (_1145)\n    {\n        _1235 = abs(_1227) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1235 = _1145;\n    }\n    if (_1235)\n    {\n        float _1245 = dot(c - p, axis) / _1227;\n        if (_1245 > 0.0)\n        {\n            q = p + (r * _1245);\n        }\n    }\n    vec3 _1258 = q - c;\n    vec2 xy = vec2(dot(_1258, ru), dot(_1258, uu));\n    if (shape > 0.5)\n    {\n        float _1273 = length(xy);\n        if (_1273 > hx)\n        {\n            xy *= (hx / _1273);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _831 = abs(d);\n    float _833 = _831.x;\n    float _835 = _831.y;\n    bool _836 = _833 >= _835;\n    bool _844;\n    if (_836)\n    {\n        _844 = _833 >= _831.z;\n    }\n    else\n    {\n        _844 = _836;\n    }\n    int _845;\n    if (_844)\n    {\n        _845 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _858;\n        if (_835 >= _831.z)\n        {\n            _858 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _858 = (d.z > 0.0) ? 4 : 5;\n        }\n        _845 = _858;\n    }\n    return _845;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1064 = dot(d, right);\n    float _1068 = dot(d, up);\n    float _1079;\n    if (((_1064 * _1064) + (_1068 * _1068)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1079 = atan(_1068, _1064) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1079 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1079 - floor(_1079)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1311 = fa_light_base(param);\n    bool _1315 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1311;\n    vec4 _1319 = fa_light_texel(param_1);\n    int param_2 = _1311 + 1;\n    vec4 _1324 = fa_light_texel(param_2);\n    float _1327 = _1324.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1337 = _1315 && (_1327 > 2.5);\n    fa_light_is_area = _1337;\n    bool _1339 = _1327 < 0.5;\n    vec3 l;\n    if (_1339)\n    {\n        l = normalize(_1319.xyz);\n        if (_1315)\n        {\n            int param_3 = _1311 + 6;\n            vec4 _1353 = fa_light_texel(param_3);\n            if (_1353.z > 0.5)\n            {\n                int param_4 = _1311 + 4;\n                vec4 _1363 = fa_light_texel(param_4);\n                int param_5 = _1311 + 5;\n                vec4 _1368 = fa_light_texel(param_5);\n                vec2 param_6 = _1353.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1363.xyz) * _1363.w, (-dot(world_pos, _1368.xyz)) * _1368.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1398 = _1319.xyz;\n        vec3 _1400 = _1398 - world_pos;\n        vec3 to_light = _1400;\n        float _1403 = length(_1400);\n        float reach = _1403;\n        bool front = true;\n        if (_1337)\n        {\n            int param_8 = _1311 + 7;\n            reach = max(_1403 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1311 + 4;\n            vec4 _1427 = fa_light_texel(param_9);\n            int param_10 = _1311 + 5;\n            vec4 _1432 = fa_light_texel(param_10);\n            int param_11 = _1311 + 6;\n            vec4 _1437 = fa_light_texel(param_11);\n            float _1438 = _1437.w;\n            int param_12 = _1311 + 2;\n            vec3 _1445 = normalize(fa_light_texel(param_12).xyz);\n            bool _1447 = _1438 > 1.5;\n            bool _1455;\n            if (!_1447)\n            {\n                _1455 = dot(_1445, to_light) < 0.0;\n            }\n            else\n            {\n                _1455 = _1447;\n            }\n            front = _1455;\n            vec3 r = vec3(0.0);\n            bool _1461 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1472;\n            if (_1461)\n            {\n                _1472 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1472 = _1461;\n            }\n            vec4 _1473;\n            if (_1472)\n            {\n                _1473 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1473 = fa_mesh_fs_params[0];\n            }\n            vec3 _1486 = _1473.xyz - world_pos;\n            bool _1490 = dot(n, n) > 0.5;\n            bool _1498;\n            if (_1490)\n            {\n                _1498 = dot(_1486, _1486) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1498 = _1490;\n            }\n            if (_1498)\n            {\n                r = reflect(-normalize(_1486), normalize(n));\n            }\n            vec3 param_13 = _1398;\n            vec3 param_14 = _1445;\n            vec3 param_15 = _1427.xyz;\n            vec3 param_16 = _1432.xyz;\n            float param_17 = _1427.w;\n            float param_18 = _1432.w;\n            float param_19 = _1438;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1534 = length(to_light);\n        dist = _1534;\n        l = to_light / vec3(max(_1534, 9.9999997473787516355514526367188e-05));\n        float _1548 = reach / max(_1319.w, 0.001000000047497451305389404296875);\n        float _1554 = clamp(1.0 - (_1548 * _1548), 0.0, 1.0);\n        float _1556;\n        if (front)\n        {\n            _1556 = _1554 * _1554;\n        }\n        else\n        {\n            _1556 = 0.0;\n        }\n        atten = _1556;\n        bool _1567 = _1327 < 2.5;\n        if ((_1327 > 1.5) && _1567)\n        {\n            int param_22 = _1311 + 2;\n            vec4 _1575 = fa_light_texel(param_22);\n            float _1585 = _1575.w;\n            int param_23 = _1311 + 3;\n            vec4 _1590 = fa_light_texel(param_23);\n            float _1591 = _1590.x;\n            float cos_inner = _1591;\n            if (_1591 > 1.5)\n            {\n                cos_inner = mix(_1585, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1585, cos_inner, dot(-l, normalize(_1575.xyz)));\n        }\n        if (_1315 && (_1327 < 1.5))\n        {\n            int param_24 = _1311 + 6;\n            vec4 _1615 = fa_light_texel(param_24);\n            if (_1615.z > 0.5)\n            {\n                vec3 _1623 = -to_light;\n                int param_25 = _1311 + 4;\n                int param_26 = _1311 + 5;\n                vec3 _1637 = fa_light_texel(param_25).xyz;\n                vec3 _1641 = fa_light_texel(param_26).xyz;\n                vec3 _1650 = vec3(dot(_1623, _1637), dot(_1623, _1641), dot(_1623, cross(_1637, _1641)));\n                vec3 param_27 = _1650;\n                int _1654 = fa_cube_face(param_27);\n                int param_28 = _1654;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1681 = vec2(dot(_1650, cross(param_29, param_30)), dot(_1650, param_30)) / vec2(max(dot(_1650, param_29), 9.9999997473787516355514526367188e-05));\n                int _1685 = _1654 / 3;\n                vec2 param_31 = _1615.xy + (vec2(float(_1654 - (_1685 * 3)), float(_1685)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1681.x), 0.5 - (0.5 * _1681.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1311 + 7;\n            vec4 _1715 = fa_light_texel(param_33);\n            if (_1715.z > 0.5)\n            {\n                int param_34 = _1311 + 2;\n                int param_35 = _1311 + 4;\n                int param_36 = _1311 + 5;\n                vec2 param_37 = _1715.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1315 && _1567)\n            {\n                int param_42 = _1311 + 6;\n                vec4 _1762 = fa_light_texel(param_42);\n                int param_43 = _1311 + 7;\n                vec4 _1767 = fa_light_texel(param_43);\n                bool _1770 = _1762.z > 0.5;\n                bool _1777;\n                if (!_1770)\n                {\n                    _1777 = _1767.z > 0.5;\n                }\n                else\n                {\n                    _1777 = _1770;\n                }\n                if (_1777)\n                {\n                    int param_44 = _1311 + 2;\n                    vec4 _1784 = fa_light_texel(param_44);\n                    vec3 _1788 = normalize(_1784.xyz);\n                    int param_45 = _1311 + 4;\n                    vec4 _1793 = fa_light_texel(param_45);\n                    int param_46 = _1311 + 5;\n                    vec4 _1798 = fa_light_texel(param_46);\n                    if (_1770)\n                    {\n                        vec3 _1806 = -to_light;\n                        float _1813 = _1784.w;\n                        float _1829 = 0.5 / max(dot(_1806, _1788) * (sqrt(max(1.0 - (_1813 * _1813), 0.0)) / max(_1813, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1762.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1806, _1793.xyz) * _1829), 0.5 - (dot(_1806, _1798.xyz) * _1829));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1767.z > 0.5)\n                    {\n                        vec2 param_49 = _1767.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1788;\n                        vec3 param_52 = _1793.xyz;\n                        vec3 param_53 = _1798.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _15794 = _1324.xyz * atten;\n    if (_1315)\n    {\n        _15794 *= fa_light_tint;\n    }\n    int _1898;\n    if (_1339)\n    {\n        _1898 = 0;\n    }\n    else\n    {\n        _1898 = ((_1327 > 1.5) && (_1327 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _15794, atten, 1.0, dist, _1898);\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2642;\n    if (i == 0)\n    {\n        _2642 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2660;\n        if (i == 1)\n        {\n            _2660 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2668;\n            if (i == 2)\n            {\n                _2668 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2668 = fa_shadows[24].w;\n            }\n            _2660 = _2668;\n        }\n        _2642 = _2660;\n    }\n    return _2642;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3110 = fa_vsm_texel(param);\n    int _3113 = entry & 3;\n    float _3116;\n    if (_3113 == 0)\n    {\n        _3116 = _3110.x;\n    }\n    else\n    {\n        float _3124;\n        if (_3113 == 1)\n        {\n            _3124 = _3110.y;\n        }\n        else\n        {\n            float _3132;\n            if (_3113 == 2)\n            {\n                _3132 = _3110.z;\n            }\n            else\n            {\n                _3132 = _3110.w;\n            }\n            _3124 = _3132;\n        }\n        _3116 = _3124;\n    }\n    return _3116;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3159 = 0.125 * exp2(float(level));\n    float _3165 = exp2(float(got - level));\n    float _3188 = _3159 * _3165;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3159)) + vec2(0.5))) / vec2(_3165)) * _3188), _3188, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3207 = 0.125 * exp2(float(level));\n    vec2 _3216 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3207));\n    float _3218 = _3216.x;\n    bool _3219 = _3218 < 0.0;\n    bool _3226;\n    if (!_3219)\n    {\n        _3226 = _3216.y < 0.0;\n    }\n    else\n    {\n        _3226 = _3219;\n    }\n    bool _3233;\n    if (!_3226)\n    {\n        _3233 = _3218 >= 64.0;\n    }\n    else\n    {\n        _3233 = _3226;\n    }\n    bool _3240;\n    if (!_3233)\n    {\n        _3240 = _3216.y >= 64.0;\n    }\n    else\n    {\n        _3240 = _3233;\n    }\n    if (_3240)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3256 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3216)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3256.y * 64) + _3256.x;\n    float _3268 = fa_vsm_entry(param, param_1);\n    if (_3268 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3280 = (int(_3268 + 0.5) >> 14) & 15;\n    if (_3280 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3280;\n        vec2 param_4 = _3216;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3268);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3216 * _3207), _3207, _3268);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3317 = int(found.w + 0.5);\n    int _3325 = (_3317 & 16383) - 1;\n    int _3331 = int(fa_shadows[44].w + 0.5);\n    float _3335 = found.z * 0.0078125;\n    float _3340;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3340 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3340 = found.z * 0.01171875;\n    }\n    float _3353 = _3340 * b.z;\n    int _3379 = _3325 / _3331;\n    vec2 _3390 = vec2(float(_3325 - (_3379 * _3331)), float(_3379)) * 136.0;\n    uv = ((_3390 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3353)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3390 + vec2(0.5)) / fa_shadows[46].xy, (_3390 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3424 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3429;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3429 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3429 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3353)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3429 * (1.0 + (0.5 * b.w))) / _3424), _3335, _3424, ((_3335 * min(b.w, 3.0)) * 0.5) / _3424);\n    fa_vsm_fresh = float(_3317 >> 18);\n    return (_3317 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2957 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2962 = clamp(dot(n, l), 0.0, 1.0);\n    float _2968 = sqrt(1.0 - (_2962 * _2962));\n    float _2976 = min(_2968 / max(_2962, 0.20000000298023223876953125), 4.0);\n    float _2981;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2981 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2981 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _3006 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2981 * _2968)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _3006.xy;\n    z = vec4(0.0);\n    float _3014 = _3006.x;\n    bool _3017 = _3014 < rect.x;\n    bool _3026;\n    if (!_3017)\n    {\n        _3026 = _3014 > rect.z;\n    }\n    else\n    {\n        _3026 = _3017;\n    }\n    bool _3035;\n    if (!_3026)\n    {\n        _3035 = _3006.y < rect.y;\n    }\n    else\n    {\n        _3035 = _3026;\n    }\n    bool _3044;\n    if (!_3035)\n    {\n        _3044 = _3006.y > rect.w;\n    }\n    else\n    {\n        _3044 = _3035;\n    }\n    bool _3051;\n    if (!_3044)\n    {\n        _3051 = _3006.z > 1.0;\n    }\n    else\n    {\n        _3051 = _3044;\n    }\n    if (_3051)\n    {\n        return false;\n    }\n    float _3060;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3060 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3060 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_3006.z - ((_3060 * (1.0 + (0.5 * _2976))) / _2957), fa_shadows[ci * 1 + 20].x, _2957, ((fa_shadows[ci * 1 + 20].x * min(_2976, 3.0)) * 0.5) / _2957);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2701 = fa_shadow_depth(param, param_1);\n    float _2705;\n    if (conv.x < 0.5)\n    {\n        _2705 = _2701;\n    }\n    else\n    {\n        _2705 = (conv.y * conv.z) / (conv.z - (_2701 * (conv.z - conv.y)));\n    }\n    return _2705;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2603;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2603 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2603 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2603, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2751 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2757 = vec2(cos(_2751), sin(_2751));\n    vec2 dir = _2757;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2766;\n        if (k < 0.0)\n        {\n            _2766 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2766 = k;\n        }\n        float _2788 = clamp((_2766 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2806 = sqrt((float(i) + 0.5) * 0.0625) * _2788;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2806));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2820 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2820 < (zr - (_2806 * plane)))\n            {\n                sum += _2820;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2848 = sum / cnt;\n        float _2858;\n        if (k < 0.0)\n        {\n            _2858 = (-k) / max(_2848, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2858 = k;\n        }\n        fa_shadow_want = ((max(zr - _2848, 0.0) * unit) * _2858) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2757;\n    }\n    float lit = 0.0;\n    int _2892 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2892; i_1++)\n    {\n        float _2911 = sqrt((float(i_1) + 0.5) / float(_2892)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2911));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2911 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2892);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4413 = int(fa_shadows[25].x + 0.5);\n    if (_4413 < 1)\n    {\n        return 1.0;\n    }\n    bool _4422 = fa_shadows[29].y > 0.5;\n    float _4432 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4435;\n    if (_4422)\n    {\n        _4435 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4413 - 1;\n        _4435 = fa_shadow_split_at(param);\n    }\n    if (_4432 > _4435)\n    {\n        return 1.0;\n    }\n    int _4457 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4422)\n    {\n        int _4474 = int(fa_shadows[45].w + 0.5);\n        float _4489 = log2(max(((fa_shadows[45].x * _4432) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4494 = clamp(int(floor(_4489)), 0, _4474);\n        own = _4494;\n        if (((fa_shadows[25].y > 0.0) && (_4489 > 0.0)) && (_4494 < _4474))\n        {\n            t = clamp((fract(_4489) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4519 = (_4457 == 2) && (own < _4474);\n        wide = _4519;\n        int _4521;\n        if (_4519)\n        {\n            _4521 = min((own + 2), _4474);\n        }\n        else\n        {\n            _4521 = own;\n        }\n        m = _4521;\n        end = _4474 + 1;\n        tries = _4474 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4537 = _4413 > 1;\n        bool _4544;\n        if (_4537)\n        {\n            _4544 = _4432 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4544 = _4537;\n        }\n        if (_4544)\n        {\n            m = 1;\n        }\n        bool _4548 = _4413 > 2;\n        bool _4555;\n        if (_4548)\n        {\n            _4555 = _4432 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4555 = _4548;\n        }\n        if (_4555)\n        {\n            m = 2;\n        }\n        bool _4559 = _4413 > 3;\n        bool _4566;\n        if (_4559)\n        {\n            _4566 = _4432 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4566 = _4559;\n        }\n        if (_4566)\n        {\n            m = 3;\n        }\n        int _4570 = min(_4413, 4);\n        end = _4570;\n        tries = _4570;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4422)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4606 = clamp(dot(n, l), 0.0, 1.0);\n        float _4612 = sqrt(1.0 - (_4606 * _4606));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4612, min(_4612 / max(_4606, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4705;\n    int _4776;\n    float _4804;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4422)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4659 = fa_vsm_page_at(param_1, param_2);\n            float _4661 = _4659.w;\n            bool _4662 = _4661 >= 0.0;\n            has = _4662;\n            none = (_4661 > (-1.5)) && (!_4662);\n            if (_4662)\n            {\n                vec4 param_3 = _4659;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4682 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4682;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4698 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4698;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4705 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4705 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4457;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4705;\n            float _4747 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4747;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4776 = end;\n            }\n            else\n            {\n                _4776 = m + 1;\n            }\n            m = _4776;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4422)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4804 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4804 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4823 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4804, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4432 - (fa_shadow_split_at(param_29) - _4823)) / _4823, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4422)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4422)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4872 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4432 - (fa_shadows[24].x - _4872)) / _4872, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4893;\n        if ((found + 1) < _4413)\n        {\n            _4893 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4893 = 1.0;\n        }\n        s = mix(s, _4893, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5083 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5089;\n    if (_5083)\n    {\n        _5089 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5089 = _5083;\n    }\n    if (_5089)\n    {\n        float _5103 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5111 = vec4(fa_world_pos, 1.0);\n        float _5117 = dot(fa_mesh_fs_params[28], _5111);\n        if (_5117 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5136 = vec2(dot(fa_mesh_fs_params[26], _5111), dot(fa_mesh_fs_params[27], _5111)) / vec2(_5117);\n            float _5141 = (_5136.x * 0.5) + 0.5;\n            float _5145;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5145 = (_5136.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5145 = 0.5 - (_5136.y * 0.5);\n            }\n            bool _5161 = _5141 >= 0.0;\n            bool _5167;\n            if (_5161)\n            {\n                _5167 = _5141 < 1.0;\n            }\n            else\n            {\n                _5167 = _5161;\n            }\n            bool _5173;\n            if (_5167)\n            {\n                _5173 = _5145 >= 0.0;\n            }\n            else\n            {\n                _5173 = _5167;\n            }\n            bool _5179;\n            if (_5173)\n            {\n                _5179 = _5145 < 1.0;\n            }\n            else\n            {\n                _5179 = _5173;\n            }\n            if (_5179)\n            {\n                ivec2 _5195 = clamp(ivec2(vec2(_5141, _5145) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _5203 = texelFetch(fa_screen_tex_fa_shadow_smp, _5195, 0);\n                bool _5206 = _5203.w > 0.5;\n                bool _5222;\n                if (_5206)\n                {\n                    _5222 = abs(_5103 - _5203.x) <= (((0.00200000009499490261077880859375 * _5103) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5222 = _5206;\n                }\n                if (_5222)\n                {\n                    rt_hit = true;\n                    rt_vis = _5203.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5242 = texelFetch(fa_screen_tex_fa_shadow_smp, _5195 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5243 = _5242.x;\n                        if (_5243 < 16777214.0)\n                        {\n                            float param = _5243;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5256 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5256)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5269 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5269;\n    }\n    if (rt_hit)\n    {\n        float _5274;\n        if (_5256)\n        {\n            _5274 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5274 = rt_vis;\n        }\n        return _5274;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5292 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5299 = texelFetch(fa_screen_tex_fa_shadow_smp, _5292, 0);\n    bool _5302 = _5299.w > 0.5;\n    bool _5312;\n    if (_5302)\n    {\n        _5312 = abs(d - _5299.x) <= tol;\n    }\n    else\n    {\n        _5312 = _5302;\n    }\n    if (_5312)\n    {\n        best = min(best, mod(floor(_5299.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5292;\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3488 = int(face.y + 0.5);\n    int _3499 = 32 >> _3488;\n    int _3502 = 32 >> ((want < _3488) ? _3488 : want);\n    int n = _3502;\n    vec2 _3514 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3526 = ivec2(clamp(floor(_3514 * float(_3502)), vec2(0.0), vec2(float(_3502 - 1))));\n    ivec2 page = _3526;\n    int _3544 = (((((_3499 * _3499) - (_3502 * _3502)) * 4) / 3) + (_3526.y * _3502)) + _3526.x;\n    int param = int(face.x + 0.5) + (_3544 >> 2);\n    vec4 _3554 = fa_light_texel(param);\n    int _3557 = _3544 & 3;\n    float _3561;\n    if (_3557 == 0)\n    {\n        _3561 = _3554.x;\n    }\n    else\n    {\n        float _3569;\n        if (_3557 == 1)\n        {\n            _3569 = _3554.y;\n        }\n        else\n        {\n            float _3577;\n            if (_3557 == 2)\n            {\n                _3577 = _3554.z;\n            }\n            else\n            {\n                _3577 = _3554.w;\n            }\n            _3569 = _3577;\n        }\n        _3561 = _3569;\n    }\n    if (_3561 < 0.5)\n    {\n        return -1;\n    }\n    int _3596 = int(_3561 + 0.5);\n    int _3600 = (_3596 >> 14) & 15;\n    int _3602 = 32 >> _3600;\n    n = _3602;\n    float _3605 = float(_3602);\n    page = ivec2(clamp(floor(_3514 * _3605), vec2(0.0), vec2(float(_3602 - 1))));\n    int _3617 = (_3596 & 16383) - 1;\n    int _3622 = int(fa_shadows[44].w + 0.5);\n    float _3633 = ((2.0 * face.z) * q.z) / (_3605 * 128.0);\n    float _3638;\n    if (biases.y > 0.0)\n    {\n        _3638 = biases.y;\n    }\n    else\n    {\n        _3638 = 1.5 * _3633;\n    }\n    vec3 _3652 = q + (dq * _3638);\n    float _3660 = _3652.z;\n    int _3680 = _3617 / _3622;\n    vec2 _3690 = vec2(float(_3617 - (_3680 * _3622)), float(_3680)) * 136.0;\n    uv = ((_3690 + vec2(4.0)) + clamp(((((_3652.xy / vec2((2.0 * face.z) * max(_3660, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3690 + vec2(0.5)) / fa_shadows[46].xy, (_3690 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3720;\n    if (biases.x > 0.0)\n    {\n        _3720 = biases.x;\n    }\n    else\n    {\n        _3720 = 1.5 * _3633;\n    }\n    z = vec4(_3660 - (_3720 * (1.0 + (0.5 * biases.z))), _3633, (_3633 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3596 >> 18);\n    return _3600;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3754 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3761;\n    if (!_3754)\n    {\n        _3761 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3761 = _3754;\n    }\n    if (_3761)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3774 = fa_light_texel(param);\n    float _3775 = _3774.x;\n    if (_3775 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3784 = int(_3775 + 0.5);\n    int param_1 = _3784;\n    vec4 _3788 = fa_light_texel(param_1);\n    int param_2 = _3784 + 1;\n    vec4 _3793 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3796 = _3788.y;\n    if (_3796 > 0.0)\n    {\n        float _3813 = 1.0 - smoothstep(0.75 * _3796, _3796, length(world - fa_shadows[27].xyz));\n        fade = _3813;\n        if (_3813 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3821 = _3788.x;\n    bool _3822 = _3821 > 2.5;\n    int face = 0;\n    bool _3826 = _3821 > 3.5;\n    bool _3838;\n    if (!_3826)\n    {\n        bool _3831 = !_3822;\n        bool _3837;\n        if (_3831)\n        {\n            _3837 = _3821 > 1.5;\n        }\n        else\n        {\n            _3837 = _3831;\n        }\n        _3838 = _3837;\n    }\n    else\n    {\n        _3838 = _3826;\n    }\n    if (_3838)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3852 = clamp(dot(n, l), 0.0, 1.0);\n    float _3858 = sqrt(1.0 - (_3852 * _3852));\n    int _3863 = int(_3788.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3822)\n    {\n        int param_4 = _3784 + 2;\n        vec4 _3882 = fa_light_texel(param_4);\n        int param_5 = (_3784 + 3) + face;\n        vec4 _3889 = fa_light_texel(param_5);\n        if (_3889.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3900 = world - lpos;\n        vec3 axis;\n        if (_3826)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3900;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3858;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3784 + 4;\n            vec3 _3930 = fa_light_texel(param_12).xyz;\n            int param_13 = _3784 + 5;\n            vec3 _3936 = fa_light_texel(param_13).xyz;\n            int param_14 = _3784 + 6;\n            vec3 _3942 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3900, _3930), dot(_3900, _3936), dot(_3900, _3942));\n            vec3 _3962 = vec3(dot(n, _3930), dot(n, _3936), dot(n, _3942));\n            axis = _3962;\n            dq = _3962 * _3858;\n        }\n        planes = _3882.xy;\n        bool _3972 = q.z < _3882.x;\n        bool _3981;\n        if (!_3972)\n        {\n            _3981 = q.z > planes.y;\n        }\n        else\n        {\n            _3981 = _3972;\n        }\n        bool _3994;\n        if (!_3981)\n        {\n            _3994 = abs(q.x) > (_3882.w * q.z);\n        }\n        else\n        {\n            _3994 = _3981;\n        }\n        bool _4007;\n        if (!_3994)\n        {\n            _4007 = abs(q.y) > (_3882.w * q.z);\n        }\n        else\n        {\n            _4007 = _3994;\n        }\n        if (_4007)\n        {\n            return 1.0;\n        }\n        float _4014 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3793.xy, min(sqrt(1.0 - (_4014 * _4014)) / max(abs(dot(n, _3900)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3889.xy, _3882.w, 0.0);\n        int _4087 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3882.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3793.z)), int(_3889.z + 0.5), 5);\n        own = _4087;\n        bool _4092 = (_3863 == 2) && (_4087 < 5);\n        wide = _4092;\n        tries = _4092 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4101 = (_3784 + 2) + (face * 6);\n        int param_15 = _4101;\n        int param_16 = _4101 + 1;\n        int param_17 = _4101 + 3;\n        vec4 _4115 = fa_light_texel(param_17);\n        int param_18 = _4101 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4101 + 5;\n        vec4 _4124 = fa_light_texel(param_19);\n        float _4136 = _4124.x * max(dot(_4115, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4153 = clamp(dot(n, _4115.xyz), -1.0, 1.0);\n        float _4172 = min(sqrt(1.0 - (_4153 * _4153)) / max(abs(dot(n, world - lpos)) / max(dot(_4115, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4175 = _3793.y;\n        float _4177;\n        if (_4175 > 0.0)\n        {\n            _4177 = _4175;\n        }\n        else\n        {\n            _4177 = 1.5 * _4136;\n        }\n        vec4 _4197 = vec4(world + (n * (_4177 * _3858)), 1.0);\n        float _4201 = dot(_4115, _4197);\n        if (_4201 < _4124.y)\n        {\n            return 1.0;\n        }\n        vec2 _4218 = vec2(dot(fa_light_texel(param_15), _4197), dot(fa_light_texel(param_16), _4197)) / vec2(_4201);\n        uv = _4218;\n        bool _4223 = _4218.x < rect.x;\n        bool _4232;\n        if (!_4223)\n        {\n            _4232 = uv.x > rect.z;\n        }\n        else\n        {\n            _4232 = _4223;\n        }\n        bool _4241;\n        if (!_4232)\n        {\n            _4241 = uv.y < rect.y;\n        }\n        else\n        {\n            _4241 = _4232;\n        }\n        bool _4250;\n        if (!_4241)\n        {\n            _4250 = uv.y > rect.w;\n        }\n        else\n        {\n            _4250 = _4241;\n        }\n        if (_4250)\n        {\n            return 1.0;\n        }\n        float _4256 = _3793.x;\n        float _4258;\n        if (_4256 > 0.0)\n        {\n            _4258 = _4256;\n        }\n        else\n        {\n            _4258 = 1.5 * _4136;\n        }\n        z = vec4(_4201 - (_4258 * (1.0 + (0.5 * _4172))), _4136, (_4136 * min(_4172, 3.0)) * 0.5, 0.0);\n        planes = _4124.yz;\n    }\n    float s = -1.0;\n    int _4298;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4330;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3822)\n        {\n            if (wide)\n            {\n                _4298 = min((own + 2), 5);\n            }\n            else\n            {\n                _4298 = own;\n            }\n            int param_20 = _4298;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4319 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4319;\n            if (_4319 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4330 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4330 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3863;\n        float param_37 = _3788.w;\n        float param_38 = _4330;\n        float _4373 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4373 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4373;\n        if (_3822)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4393;\n    if (s < 0.0)\n    {\n        _4393 = 1.0;\n    }\n    else\n    {\n        _4393 = mix(1.0, s, fade);\n    }\n    return _4393;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5675 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5681;\n    if (_5675)\n    {\n        _5681 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5681 = _5675;\n    }\n    bool _5687;\n    if (_5681)\n    {\n        _5687 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5687 = _5681;\n    }\n    if (_5687)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5699 = fa_light_texel(param);\n        float _5700 = _5699.z;\n        if (_5700 > 0.5)\n        {\n            traced = true;\n            float _5713 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5718 = fa_rt_slope;\n            float _5719 = ((0.00200000009499490261077880859375 * _5713) + 0.00999999977648258209228515625) + _5718;\n            vec4 _5725 = vec4(world, 1.0);\n            float _5730 = dot(fa_mesh_fs_params[28], _5725);\n            if (_5730 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5747 = vec2(dot(fa_mesh_fs_params[26], _5725), dot(fa_mesh_fs_params[27], _5725)) / vec2(_5730);\n                float _5752 = (_5747.x * 0.5) + 0.5;\n                float _5756;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5756 = (_5747.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5756 = 0.5 - (_5747.y * 0.5);\n                }\n                bool _5772 = _5752 >= 0.0;\n                bool _5778;\n                if (_5772)\n                {\n                    _5778 = _5752 < 1.0;\n                }\n                else\n                {\n                    _5778 = _5772;\n                }\n                bool _5784;\n                if (_5778)\n                {\n                    _5784 = _5756 >= 0.0;\n                }\n                else\n                {\n                    _5784 = _5778;\n                }\n                bool _5790;\n                if (_5784)\n                {\n                    _5790 = _5756 < 1.0;\n                }\n                else\n                {\n                    _5790 = _5784;\n                }\n                if (_5790)\n                {\n                    ivec2 _5797 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5808 = clamp(ivec2(vec2(_5752, _5756) * fa_mesh_fs_params[24].zw), ivec2(0), _5797 - ivec2(1));\n                    bool _5811 = _5700 < 1.5;\n                    float _5812;\n                    if (_5811)\n                    {\n                        _5812 = 1.0;\n                    }\n                    else\n                    {\n                        _5812 = (_5700 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5826 = texelFetch(fa_screen_tex_fa_shadow_smp, _5808, 0);\n                    bool _5829 = _5826.w > 0.5;\n                    bool _5839;\n                    if (_5829)\n                    {\n                        _5839 = abs(_5713 - _5826.x) <= _5719;\n                    }\n                    else\n                    {\n                        _5839 = _5829;\n                    }\n                    if (_5839)\n                    {\n                        best = mod(floor(_5826.z / _5812), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5808;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5808 + ivec2(-1);\n                        ivec2 param_2 = _5797;\n                        float param_3 = _5713;\n                        float param_4 = _5719;\n                        float param_5 = _5812;\n                        float param_6 = best;\n                        float _5864 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5864;\n                        ivec2 param_7 = _5808 + ivec2(0, -1);\n                        ivec2 param_8 = _5797;\n                        float param_9 = _5713;\n                        float param_10 = _5719;\n                        float param_11 = _5812;\n                        float param_12 = _5864;\n                        float _5878 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5878;\n                        ivec2 param_13 = _5808 + ivec2(1, -1);\n                        ivec2 param_14 = _5797;\n                        float param_15 = _5713;\n                        float param_16 = _5719;\n                        float param_17 = _5812;\n                        float param_18 = _5878;\n                        float _5892 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5892;\n                        ivec2 param_19 = _5808 + ivec2(-1, 0);\n                        ivec2 param_20 = _5797;\n                        float param_21 = _5713;\n                        float param_22 = _5719;\n                        float param_23 = _5812;\n                        float param_24 = _5892;\n                        float _5906 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5906;\n                        ivec2 param_25 = _5808 + ivec2(1, 0);\n                        ivec2 param_26 = _5797;\n                        float param_27 = _5713;\n                        float param_28 = _5719;\n                        float param_29 = _5812;\n                        float param_30 = _5906;\n                        float _5920 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5920;\n                        ivec2 param_31 = _5808 + ivec2(-1, 1);\n                        ivec2 param_32 = _5797;\n                        float param_33 = _5713;\n                        float param_34 = _5719;\n                        float param_35 = _5812;\n                        float param_36 = _5920;\n                        float _5934 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5934;\n                        ivec2 param_37 = _5808 + ivec2(0, 1);\n                        ivec2 param_38 = _5797;\n                        float param_39 = _5713;\n                        float param_40 = _5719;\n                        float param_41 = _5812;\n                        float param_42 = _5934;\n                        float _5948 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5948;\n                        ivec2 param_43 = _5808 + ivec2(1);\n                        ivec2 param_44 = _5797;\n                        float param_45 = _5713;\n                        float param_46 = _5719;\n                        float param_47 = _5812;\n                        float param_48 = _5948;\n                        float _5962 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5962;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5981 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5797.x, 0), 0);\n                        float _5985;\n                        if (_5811)\n                        {\n                            _5985 = _5981.y;\n                        }\n                        else\n                        {\n                            float _5993;\n                            if (_5700 < 2.5)\n                            {\n                                _5993 = _5981.z;\n                            }\n                            else\n                            {\n                                _5993 = _5981.w;\n                            }\n                            _5985 = _5993;\n                        }\n                        if (_5985 < 16777214.0)\n                        {\n                            float param_49 = _5985;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _6012 = !traced;\n    bool _6019;\n    if (!_6012)\n    {\n        _6019 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _6019 = _6012;\n    }\n    if (_6019)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _6032 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _6032;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _8163 = fa_mesh_fs_params[24].x < 0.5;\n    bool _8170;\n    if (!_8163)\n    {\n        _8170 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _8170 = _8163;\n    }\n    if (_8170)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _8183 = fa_light_texel(param);\n    float _8184 = _8183.y;\n    float len = _8184;\n    if (_8184 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8194 = fa_mesh_fs_params[71].x > 0.0;\n    bool _8202;\n    if (_8194)\n    {\n        _8202 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _8202 = _8194;\n    }\n    vec4 _8203;\n    if (_8202)\n    {\n        _8203 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _8203 = fa_mesh_fs_params[0];\n    }\n    float _8214 = length(world - _8203.xyz);\n    float _8223 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _8214);\n    if (_8223 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8229 = len;\n    float _8232 = min(_8229, 0.89999997615814208984375 * dist);\n    len = _8232;\n    float _8237 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8214);\n    float _8242 = _8237 + (0.5 * _8232);\n    vec3 _8248 = world + (gn * _8237);\n    float _8250 = fa_shadow_noise();\n    float occ = 0.0;\n    float _8311;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8265 = (float(k) + _8250) * 0.083333335816860198974609375;\n        vec3 _8273 = _8248 + (l * (_8265 * len));\n        vec4 _8279 = vec4(_8273, 1.0);\n        float _8284 = dot(fa_mesh_fs_params[28], _8279);\n        if (_8284 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _8302 = vec2(dot(fa_mesh_fs_params[26], _8279), dot(fa_mesh_fs_params[27], _8279)) / vec2(_8284);\n        float _8306 = _8302.x * 0.5;\n        float _8307 = _8306 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8311 = (_8302.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8311 = 0.5 - (_8302.y * 0.5);\n        }\n        bool _8327 = _8307 < 0.0;\n        bool _8334;\n        if (!_8327)\n        {\n            _8334 = _8307 >= 1.0;\n        }\n        else\n        {\n            _8334 = _8327;\n        }\n        bool _8341;\n        if (!_8334)\n        {\n            _8341 = _8311 < 0.0;\n        }\n        else\n        {\n            _8341 = _8334;\n        }\n        bool _8348;\n        if (!_8341)\n        {\n            _8348 = _8311 >= 1.0;\n        }\n        else\n        {\n            _8348 = _8341;\n        }\n        if (_8348)\n        {\n            break;\n        }\n        vec4 _8372 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_8307, _8311) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_8372.w < 0.5)\n        {\n            continue;\n        }\n        float _8390 = (dot(fa_mesh_fs_params[29].xyz, _8273) + fa_mesh_fs_params[29].w) - _8372.x;\n        if ((_8390 > _8237) && (_8390 < _8242))\n        {\n            occ = max(occ, (1.0 - (_8265 * _8265)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_8307, 0.5 - _8306), min(_8311, 1.0 - _8311))));\n        }\n    }\n    return 1.0 - (occ * _8223);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9088 = fa_baked_keep(param);\n    if (_9088 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _9114 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _15877 = _9114.color;\n    float _15878 = _9114.attenuation;\n    float _15879 = _9114.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _9118 = shadow_always || fa_light_is_area;\n    bool _9125;\n    if (!_9118)\n    {\n        _9125 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _9125 = _9118;\n    }\n    bool _9134;\n    if (!_9125)\n    {\n        _9134 = dot(seen, _9114.direction) > 0.0;\n    }\n    else\n    {\n        _9134 = _9125;\n    }\n    bool _9143;\n    if (!_9134)\n    {\n        _9143 = dot(coat, _9114.direction) > 0.0;\n    }\n    else\n    {\n        _9143 = _9134;\n    }\n    bool _9150;\n    if (_9143)\n    {\n        _9150 = _9114.type == 0;\n    }\n    else\n    {\n        _9150 = _9143;\n    }\n    if (_9150 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _9114.direction;\n        float _9161 = fa_shadow_factor(param_5, param_6);\n        _15879 = _9161;\n        _15877 = (_15877 * _9161) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9178;\n        if (_9143)\n        {\n            _9178 = _9114.type != 0;\n        }\n        else\n        {\n            _9178 = _9143;\n        }\n        bool _9184;\n        if (_9178)\n        {\n            _9184 = _15878 > 0.0;\n        }\n        else\n        {\n            _9184 = _9178;\n        }\n        if (_9184)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _9114.direction;\n            float _9203 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _15879 = _9203;\n            _15877 = (_15877 * _9203) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9222;\n    if (_9143)\n    {\n        _9222 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _9222 = _9143;\n    }\n    bool _9228;\n    if (_9222)\n    {\n        _9228 = _15878 > 0.0;\n    }\n    else\n    {\n        _9228 = _9222;\n    }\n    if (_9228)\n    {\n        float _9235;\n        if (_9114.type == 0)\n        {\n            _9235 = 1000000000.0;\n        }\n        else\n        {\n            _9235 = _9114._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _9114.direction;\n        float param_18 = _9235;\n        float _9253 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _15879 *= _9253;\n        _15877 *= _9253;\n    }\n    float _9266 = _15878;\n    float _9267 = _9266 * _9088;\n    _15878 = _9267;\n    vec3 _9271 = _15877;\n    vec3 _9272 = _9271 * _9088;\n    _15877 = _9272;\n    return LightSample(_9114.direction, _9272, _9267, _15879, _9114._distance, _9114.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _9343 = v - (n * dot(v, n));\n    vec3 t = _9343;\n    float _9347 = dot(_9343, _9343);\n    float l2 = _9347;\n    if (_9347 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _9357;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9357 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9357 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _9357;\n        l2 = dot(_9357, _9357);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9744;\n    if ((j == 0) || (j == 7))\n    {\n        _9744 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9754;\n        if ((j == 3) || (j == 4))\n        {\n            _9754 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9754 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9744 = _9754;\n    }\n    float _9775;\n    if ((j == 1) || (j == 2))\n    {\n        _9775 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9784;\n        if ((j == 5) || (j == 6))\n        {\n            _9784 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9784 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9775 = _9784;\n    }\n    return (pc + (ex * _9744)) + (ey * _9775);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _9392 = dot(a, a);\n    float _9396 = dot(b, b);\n    if ((_9392 < 1.0000000195414813782625560981111e-24) || (_9396 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9410 = a * inversesqrt(_9392);\n    vec3 _9415 = b * inversesqrt(_9396);\n    float _9419 = dot(_9410, _9415);\n    float _9422 = abs(_9419);\n    float g = (((((((((((0.0416471660137176513671875 * _9422) - 0.1924748718738555908203125) * _9422) + 0.4179156124591827392578125) * _9422) - 0.616057217121124267578125) * _9422) + 0.777722418308258056640625) * _9422) - 0.999542415142059326171875) * _9422) + 1.570791721343994140625;\n    if (_9419 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_9419 * _9419), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9410, _9415) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _9479 = a.z > 0.0;\n    bool _9483 = b.z > 0.0;\n    if (_9479 && _9483)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9479 != _9483)\n        {\n            vec3 _9518 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9518.z = 0.0;\n            if (_9479)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _9518;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9518;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _9518;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9518;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9567 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9593 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9619 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9645 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9567;\n    vec3 param_1 = _9593;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9593;\n    vec3 param_7 = _9619;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9619;\n    vec3 param_13 = _9645;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9645;\n    vec3 param_19 = _9567;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9813 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9831;\n    for (int k = 0; k < (2 * _9813); k++)\n    {\n        bool _9828 = k >= _9813;\n        if (_9828)\n        {\n            _9831 = k - _9813;\n        }\n        else\n        {\n            _9831 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9813 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9877 = 2 * _9831;\n            int param_4 = _9877 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9877 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9877 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9914 = bvec4(_9828);\n        vec4 param_16 = vec4(_9914.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9914.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9914.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9914.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9925 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9828)\n        {\n            vec2 _16214 = sum;\n            _16214.y = _16214.y + _9925;\n            sum = _16214;\n        }\n        else\n        {\n            vec2 _16217 = sum;\n            _16217.x = _16217.x + _9925;\n            sum = _16217;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9949 = fa_light_base(param);\n    int param_1 = _9949;\n    int param_2 = _9949 + 1;\n    int param_3 = _9949 + 2;\n    int param_4 = _9949 + 4;\n    vec4 _9971 = fa_light_texel(param_4);\n    int param_5 = _9949 + 5;\n    vec4 _9976 = fa_light_texel(param_5);\n    int param_6 = _9949 + 6;\n    vec4 _9981 = fa_light_texel(param_6);\n    float _9982 = _9981.w;\n    vec3 _9987 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9989 = _9982 < 1.5;\n    bool _9996;\n    if (_9989)\n    {\n        _9996 = dot(normalize(fa_light_texel(param_3).xyz), _9987) >= 0.0;\n    }\n    else\n    {\n        _9996 = _9989;\n    }\n    if (_9996)\n    {\n        return vec3(0.0);\n    }\n    bool _10005 = (_9982 > 0.5) && _9989;\n    float _10009 = _10005 ? 1.0539000034332275390625 : 1.0;\n    vec3 _10012 = _9971.xyz;\n    float _10014 = _9971.w;\n    vec3 _10020 = _9976.xyz;\n    float _10022 = _9976.w;\n    vec3 up = _10020 * (_10022 * _10009);\n    float _10028;\n    if (_10005)\n    {\n        _10028 = (3.1415927410125732421875 * _10014) * _10014;\n    }\n    else\n    {\n        _10028 = (4.0 * _10014) * _10022;\n    }\n    if (_9982 > 1.5)\n    {\n        vec3 _10054 = cross(_10012, -_9987);\n        vec3 perp = _10054;\n        float _10058 = dot(_10054, _10054);\n        vec3 _10061;\n        if (_10058 > 1.0000000133514319600180897396058e-10)\n        {\n            _10061 = perp * inversesqrt(_10058);\n        }\n        else\n        {\n            _10061 = _10020;\n        }\n        perp = _10061;\n        up = _10061 * _10022;\n    }\n    float _10082 = max(_10028, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _10092 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _10092;\n    vec3 param_10 = n;\n    vec3 param_11 = _9987;\n    vec3 param_12 = _10092;\n    vec3 param_13 = n;\n    vec3 param_14 = _10012 * (_10014 * _10009);\n    vec3 param_15 = _10092;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _10123 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _10123;\n    vec2 param_21 = _10123 + vec2(64.0, 0.0);\n    vec4 _10133 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9982;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _10145 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10145.x) + (((f0 * _10133.x) + ((vec3(f90) - f0) * _10133.y)) * _10145.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9987, _9987)) + _10082) / _10082) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7774 = 1.0 / alpha;\n    return ((2.0 + _7774) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7774)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7809 = max(dot(L.nc, l), 0.0);\n    float _7815 = max(dot(L.nc, h), 0.0);\n    float _7824 = ((_7815 * _7815) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7824) * _7824)) * (0.5 / max(mix((2.0 * _7809) * L.coat_ndv, _7809 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7809)) * _7809;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _10182;\n    if (L.sheen_on)\n    {\n        _10182 = L.sheen_scale;\n    }\n    else\n    {\n        _10182 = 1.0;\n    }\n    vec3 result = base * (L.keep * _10182);\n    vec3 _10195 = normalize(l + v);\n    int param = li;\n    vec3 _10206 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10215 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10195), 0.0);\n        float param_3 = _10215;\n        float param_4 = ndv;\n        result += ((L.sheen * _10206) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10215)) * _10215) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _10195;\n        float param_8 = max(dot(v, _10195), 0.0);\n        result += (_10206 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7677 = tdh / at;\n    float _7681 = bdh / ab;\n    float _7693 = ((_7677 * _7677) + (_7681 * _7681)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7693) * _7693);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7877 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7881 = max(_7877 * 0.25, 1.0);\n    float _7903 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7907 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7903) * pow(sqrt(max(1.0 - (_7903 * _7903), 0.0)), _7877)) * (_7877 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7907) * pow(sqrt(max(1.0 - (_7907 * _7907), 0.0)), _7881)) * (_7881 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7954 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7967 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8033 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _8033) * _8033);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7967 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7954);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7967;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7967 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7954, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7954));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(ivec2 p, ivec2 size, float d)\n{\n    ivec2 _5333 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5340 = texelFetch(fa_screen_tex_fa_shadow_smp, _5333, 0);\n    float _5346 = abs(d - _5340.x);\n    if ((_5340.w > 0.5) && (_5346 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5346;\n        fa_rt_many_px = _5333;\n    }\n}\n\nvec3 fa_rt_many(vec3 world, vec3 diffuse_color, vec3 spec_color)\n{\n    vec4 _5363 = vec4(world, 1.0);\n    vec2 _5382 = vec2(dot(fa_mesh_fs_params[26], _5363), dot(fa_mesh_fs_params[27], _5363)) / vec2(max(dot(fa_mesh_fs_params[28], _5363), 9.9999997473787516355514526367188e-05));\n    float _5391;\n    if (fa_mesh_fs_params[24].y > 0.5)\n    {\n        _5391 = (_5382.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5391 = 0.5 - (_5382.y * 0.5);\n    }\n    ivec2 _5409 = ivec2(fa_mesh_fs_params[24].zw);\n    ivec2 _5420 = clamp(ivec2(vec2((_5382.x * 0.5) + 0.5, _5391) * fa_mesh_fs_params[24].zw), ivec2(0), _5409 - ivec2(1));\n    float _5429 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    ivec2 param = _5420;\n    ivec2 param_1 = _5409;\n    float param_2 = _5429;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5429)))\n    {\n        ivec2 param_3 = _5420 + ivec2(-1, 0);\n        ivec2 param_4 = _5409;\n        float param_5 = _5429;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        ivec2 param_6 = _5420 + ivec2(1, 0);\n        ivec2 param_7 = _5409;\n        float param_8 = _5429;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        ivec2 param_9 = _5420 + ivec2(0, -1);\n        ivec2 param_10 = _5409;\n        float param_11 = _5429;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        ivec2 param_12 = _5420 + ivec2(0, 1);\n        ivec2 param_13 = _5409;\n        float param_14 = _5429;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        ivec2 param_15 = _5420 + ivec2(-1);\n        ivec2 param_16 = _5409;\n        float param_17 = _5429;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        ivec2 param_18 = _5420 + ivec2(1, -1);\n        ivec2 param_19 = _5409;\n        float param_20 = _5429;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        ivec2 param_21 = _5420 + ivec2(-1, 1);\n        ivec2 param_22 = _5409;\n        float param_23 = _5429;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        ivec2 param_24 = _5420 + ivec2(1);\n        ivec2 param_25 = _5409;\n        float param_26 = _5429;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        ivec2 param_27 = _5420 + ivec2(-2, 0);\n        ivec2 param_28 = _5409;\n        float param_29 = _5429;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        ivec2 param_30 = _5420 + ivec2(2, 0);\n        ivec2 param_31 = _5409;\n        float param_32 = _5429;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        ivec2 param_33 = _5420 + ivec2(0, -2);\n        ivec2 param_34 = _5409;\n        float param_35 = _5429;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        ivec2 param_36 = _5420 + ivec2(0, 2);\n        ivec2 param_37 = _5409;\n        float param_38 = _5429;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        ivec2 param_39 = _5420 + ivec2(-2);\n        ivec2 param_40 = _5409;\n        float param_41 = _5429;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        ivec2 param_42 = _5420 + ivec2(2, -2);\n        ivec2 param_43 = _5409;\n        float param_44 = _5429;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        ivec2 param_45 = _5420 + ivec2(-2, 2);\n        ivec2 param_46 = _5409;\n        float param_47 = _5429;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        ivec2 param_48 = _5420 + ivec2(2);\n        ivec2 param_49 = _5409;\n        float param_50 = _5429;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        ivec2 param_51 = _5420 + ivec2(-3, 0);\n        ivec2 param_52 = _5409;\n        float param_53 = _5429;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        ivec2 param_54 = _5420 + ivec2(3, 0);\n        ivec2 param_55 = _5409;\n        float param_56 = _5429;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        ivec2 param_57 = _5420 + ivec2(0, -3);\n        ivec2 param_58 = _5409;\n        float param_59 = _5429;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        ivec2 param_60 = _5420 + ivec2(0, 3);\n        ivec2 param_61 = _5409;\n        float param_62 = _5429;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return vec3(0.0);\n    }\n    int _5643 = _5409.x;\n    return (diffuse_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(2 * _5643, 0), 0).xyz) + (spec_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(_5643, 0), 0).yzw);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6942 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6945 = _6942.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6945 * _6945, exp2((-9.27999973297119140625) * ndv)) * _6945) + _6942.y)) + _6942.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6377 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6384 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6391 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6397 = dot(bx.xyz, d);\n    float _6401 = dot(by.xyz, d);\n    float _6405 = dot(bz.xyz, d);\n    float _6411;\n    if (_6397 > 9.9999999747524270787835121154785e-07)\n    {\n        _6411 = (1.0 - _6377) / _6397;\n    }\n    else\n    {\n        float _6425;\n        if (_6397 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6425 = ((-1.0) - _6377) / _6397;\n        }\n        else\n        {\n            _6425 = 1000000015047466219876688855040.0;\n        }\n        _6411 = _6425;\n    }\n    float tx = _6411;\n    float _6442;\n    if (_6401 > 9.9999999747524270787835121154785e-07)\n    {\n        _6442 = (1.0 - _6384) / _6401;\n    }\n    else\n    {\n        float _6455;\n        if (_6401 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6455 = ((-1.0) - _6384) / _6401;\n        }\n        else\n        {\n            _6455 = 1000000015047466219876688855040.0;\n        }\n        _6442 = _6455;\n    }\n    float ty = _6442;\n    float _6471;\n    if (_6405 > 9.9999999747524270787835121154785e-07)\n    {\n        _6471 = (1.0 - _6391) / _6405;\n    }\n    else\n    {\n        float _6484;\n        if (_6405 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6484 = ((-1.0) - _6391) / _6405;\n        }\n        else\n        {\n            _6484 = 1000000015047466219876688855040.0;\n        }\n        _6471 = _6484;\n    }\n    float _6496 = tx;\n    float _6499 = (_6496 > 0.0) ? _6496 : 1000000015047466219876688855040.0;\n    tx = _6499;\n    float _6500 = ty;\n    float _6503 = (_6500 > 0.0) ? _6500 : 1000000015047466219876688855040.0;\n    ty = _6503;\n    float _6513 = min(_6499, min(_6503, (_6471 > 0.0) ? _6471 : 1000000015047466219876688855040.0));\n    if (_6513 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6529 = (fa_world_pos + (d * _6513)) - posw.xyz;\n    vec3 _6534;\n    if (dot(_6529, _6529) > 1.0000000133514319600180897396058e-10)\n    {\n        _6534 = normalize(_6529);\n    }\n    else\n    {\n        _6534 = d;\n    }\n    return _6534;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _6210;\n    if (lv == 0)\n    {\n        _6210 = 0.0;\n    }\n    else\n    {\n        _6210 = res + 2.0;\n    }\n    float _6220;\n    if (lv == 0)\n    {\n        _6220 = 0.0;\n    }\n    else\n    {\n        _6220 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_6210, _6220)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _6266;\n    if (res > 64.5)\n    {\n        _6266 = 5.0;\n    }\n    else\n    {\n        _6266 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6281 = clamp(rough, 0.0, 1.0) * (_6266 - 1.0);\n    int _6288 = int(min(floor(_6281), _6266 - 2.0));\n    float _6293 = _6281 - float(_6288);\n    vec3 param = d;\n    vec2 _6297 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6288;\n    vec2 param_4 = _6297;\n    vec3 _6307 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6293 < 0.00200000009499490261077880859375)\n    {\n        return _6307;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6288 + 1;\n    vec2 param_8 = _6297;\n    return mix(_6307, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_6293));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6560 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6564 = _6560 > 0.0005000000237487256526947021484375;\n    bool _6570;\n    if (_6564)\n    {\n        _6570 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6570 = _6564;\n    }\n    if (_6570)\n    {\n        float _6576 = rough * rough;\n        float _6605 = 0.60000002384185791015625 * _6576;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6576)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6605, 0.0500000007450580596923828125 + _6605, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6576 * 0.60000002384185791015625)) * _6560;\n    }\n    vec4 _6669;\n    vec4 _6690;\n    vec4 _6704;\n    vec4 _6718;\n    vec4 _6732;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6560;\n        bool _6659;\n        if (_6564)\n        {\n            _6659 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6659 = _6564;\n        }\n        bool run = _6659;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6669 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6669 = fa_mesh_fs_params[47];\n            }\n            origin = _6669.xy;\n            res = _6669.z;\n            wgt = _6669.w;\n            run = _6669.w > 0.0;\n            if (t == 1)\n            {\n                _6690 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6690 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6704 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6704 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6718 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6718 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6732 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6732 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6690;\n                vec4 param_2 = _6704;\n                vec4 param_3 = _6718;\n                vec4 param_4 = _6732;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _7497 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7497, _7497) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_7497), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7525;\n            if (L.aniso >= 0.0)\n            {\n                _7525 = L.b;\n            }\n            else\n            {\n                _7525 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7525, v), _7525), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7556 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7556.x) + (vec3(L.f90) * _7556.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7626 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7626.x) + _7626.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(vec3 n, float roughness)\n{\n    float _14133 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_14133 > 0.0))\n    {\n        return 1.0;\n    }\n    vec3 param = n;\n    return mix(1.0, clamp((dot(fa_pv_light, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / max(dot(fa_ambient_light(param), vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _14133);\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _8493 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _8497 = fa_xm_origin(param_1);\n    vec2 _8503 = (uv * _8493) - vec2(0.5);\n    vec2 _8506 = fract(_8503);\n    vec2 _8509 = floor(_8503);\n    vec2 param_2 = _8493;\n    vec2 param_3 = _8497;\n    vec2 param_4 = _8509;\n    vec2 param_5 = _8493;\n    vec2 param_6 = _8497;\n    vec2 param_7 = _8509 + vec2(1.0, 0.0);\n    vec2 param_8 = _8493;\n    vec2 param_9 = _8497;\n    vec2 param_10 = _8509 + vec2(0.0, 1.0);\n    vec2 param_11 = _8493;\n    vec2 param_12 = _8497;\n    vec2 param_13 = _8509 + vec2(1.0);\n    vec3 _8551 = vec3(_8506.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8551), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8551), vec3(_8506.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8570 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8574 = clamp(lod, 0.0, _8570);\n    int _8578 = int(floor(_8574));\n    int param = _8578;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8588 = float(_8578);\n    float _8589 = _8574 - _8588;\n    bool _8591 = _8589 > 0.001000000047497451305389404296875;\n    bool _8598;\n    if (_8591)\n    {\n        _8598 = _8588 < _8570;\n    }\n    else\n    {\n        _8598 = _8591;\n    }\n    if (_8598)\n    {\n        int param_2 = _8578 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8589));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8624 = fa_env_brdf(param, param_1);\n    vec3 _8648 = ((vec3(1.0) - clamp((f0 * _8624.x) + (vec3(f90) * _8624.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8648;\n    float _8654 = max(s.thickness, 0.0);\n    bool _8659 = _8654 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8659)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8654);\n    }\n    bool _8684 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8690;\n    if (_8684)\n    {\n        _8690 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8690 = _8684;\n    }\n    bool _8697;\n    if (!_8690)\n    {\n        _8697 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8697 = _8690;\n    }\n    if (_8697)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8712 = vec4(fa_world_pos, 1.0);\n    float _8717 = dot(fa_mesh_fs_params[28], _8712);\n    vec2 uv0 = vec2(0.5);\n    if (_8717 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8735 = vec2(dot(fa_mesh_fs_params[26], _8712), dot(fa_mesh_fs_params[27], _8712)) / vec2(_8717);\n        float _8743;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8743 = (_8735.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8743 = 0.5 - (_8735.y * 0.5);\n        }\n        uv0 = vec2((_8735.x * 0.5) + 0.5, _8743);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8764 = fa_xm_size(param_2);\n        vec2 _8772 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8764);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8772), 0).w > 0.5)\n        {\n            int _8792 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8814 = abs(dx) > _8792;\n                    bool _8822;\n                    if (!_8814)\n                    {\n                        _8822 = abs(dy) > _8792;\n                    }\n                    else\n                    {\n                        _8822 = _8814;\n                    }\n                    if (_8822)\n                    {\n                        continue;\n                    }\n                    vec4 _8843 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8772 + vec2(float(dx), float(dy)), vec2(0.0), _8764 - vec2(1.0))), 0);\n                    if (_8843.w > 0.5)\n                    {\n                        acc += _8843.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8648 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8659)\n    {\n        vec4 _8891 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8654), 1.0);\n        float _8896 = dot(fa_mesh_fs_params[28], _8891);\n        uv = vec2(0.5);\n        if (_8896 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8913 = vec2(dot(fa_mesh_fs_params[26], _8891), dot(fa_mesh_fs_params[27], _8891)) / vec2(_8896);\n            float _8921;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8921 = (_8913.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8921 = 0.5 - (_8913.y * 0.5);\n            }\n            uv = vec2((_8913.x * 0.5) + 0.5, _8921);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4937 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4940;\n            if (_4937 == 0)\n            {\n                _4940 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4948;\n                if (_4937 == 1)\n                {\n                    _4948 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4956;\n                    if (_4937 == 2)\n                    {\n                        _4956 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4964;\n                        if (_4937 == 3)\n                        {\n                            _4964 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4974 = bvec3(_4937 == 4);\n                            _4964 = vec3(_4974.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4974.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4974.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4956 = _4964;\n                    }\n                    _4948 = _4956;\n                }\n                _4940 = _4948;\n            }\n            paint = mix(_4940, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4996 = int(fa_shadows[25].x + 0.5);\n    float _5006 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _5009 = _4996 > 0;\n    bool _5018;\n    if (_5009)\n    {\n        int param = _4996 - 1;\n        _5018 = _5006 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5018 = _5009;\n    }\n    if (_5018)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5022 = _4996 > 1;\n        bool _5029;\n        if (_5022)\n        {\n            _5029 = _5006 > fa_shadows[24].x;\n        }\n        else\n        {\n            _5029 = _5022;\n        }\n        if (_5029)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5033 = _4996 > 2;\n        bool _5040;\n        if (_5033)\n        {\n            _5040 = _5006 > fa_shadows[24].y;\n        }\n        else\n        {\n            _5040 = _5033;\n        }\n        if (_5040)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5044 = _4996 > 3;\n        bool _5051;\n        if (_5044)\n        {\n            _5051 = _5006 > fa_shadows[24].z;\n        }\n        else\n        {\n            _5051 = _5044;\n        }\n        if (_5051)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _14185 = int(fa_pv_info.x + 0.5);\n    vec3 _14189;\n    if (_14185 == 0)\n    {\n        _14189 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _14196;\n        if (_14185 == 1)\n        {\n            _14196 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _14206 = bvec3(_14185 == 2);\n            _14196 = vec3(_14206.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _14206.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _14206.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _14189 = _14196;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _14189 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _10731 = ivec2(frag) & ivec2(3);\n    int _10734 = _10731.x;\n    int _10737 = _10731.y;\n    int _10738 = _10737 & 1;\n    int _10751 = _10737 >> 1;\n    return (float((4 * ((2 * ((_10734 & 1) ^ _10738)) + _10738)) + ((2 * ((_10734 >> 1) ^ _10751)) + _10751)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _10774 = fa_mesh_fs_params[55].z > 0.5;\n    if (_10774)\n    {\n        vec3 param = c;\n        vec3 _10779 = fa_linear_to_srgb(param);\n        c = _10779;\n    }\n    float _10784 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _10789;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _10799;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _10799 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _10799 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_10799, 0.0);\n        _10789 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10789 = 0.5;\n    }\n    c = floor((c * _10784) + vec3(_10789)) / vec3(_10784);\n    if (_10774)\n    {\n        vec3 param_2 = c;\n        vec3 _10829 = fa_srgb_to_linear(param_2);\n        c = _10829;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _15398 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _15398 = -_15398;\n    }\n    vec2 param = fa_uv;\n    vec2 _14438 = fa_retro_uv(param);\n    bool _14445 = fa_mesh_fs_params[71].x > 0.0;\n    bool _14453;\n    if (_14445)\n    {\n        _14453 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _14453 = _14445;\n    }\n    vec4 _14454;\n    if (_14453)\n    {\n        _14454 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _14454 = fa_mesh_fs_params[0];\n    }\n    vec3 _14466 = normalize(_14454.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _15398, fa_world_tangent, _14438, fa_vertex_color, _14466, gl_FrontFacing);\n    Surface _14474 = fa_standard_surface(param_2);\n    vec3 _15429 = _14474.albedo;\n    float _15430 = _14474.alpha;\n    vec3 _15431 = _14474.normal;\n    float _15432 = _14474.metallic;\n    float _15433 = _14474.roughness;\n    float _15434 = _14474.occlusion;\n    vec3 _15435 = _14474.emission;\n    float _15436 = _14474.clearcoat;\n    float _15437 = _14474.clearcoat_roughness;\n    vec3 _15438 = _14474.sheen_color;\n    float _15439 = _14474.sheen_roughness;\n    float _15440 = _14474.anisotropy;\n    float _15441 = _14474.anisotropy_rotation;\n    float _15442 = _14474.specular;\n    float _15443 = _14474.ior;\n    vec3 _15444 = _14474.specular_color;\n    float _15445 = _14474.transmission;\n    float _15446 = _14474.thickness;\n    vec3 _15447 = _14474.attenuation_color;\n    float _15448 = _14474.attenuation_distance;\n    float _15449 = _14474.hair;\n    float _15450 = _14474.hair_shift;\n    float _15451 = _14474.hair_secondary_shift;\n    vec3 _15452 = _14474.hair_secondary_color;\n    float _15453 = _14474.hair_wrap;\n    vec2 _15454 = _14474.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _15398, fa_world_tangent, _14438, fa_vertex_color, _14466, gl_FrontFacing);\n    Surface param_4 = _14474;\n    surface(param_3, param_4);\n    _15429 = param_4.albedo;\n    _15430 = param_4.alpha;\n    _15431 = param_4.normal;\n    _15432 = param_4.metallic;\n    _15433 = param_4.roughness;\n    _15434 = param_4.occlusion;\n    _15435 = param_4.emission;\n    _15436 = param_4.clearcoat;\n    _15437 = param_4.clearcoat_roughness;\n    _15438 = param_4.sheen_color;\n    _15439 = param_4.sheen_roughness;\n    _15440 = param_4.anisotropy;\n    _15441 = param_4.anisotropy_rotation;\n    _15442 = param_4.specular;\n    _15443 = param_4.ior;\n    _15444 = param_4.specular_color;\n    _15445 = param_4.transmission;\n    _15446 = param_4.thickness;\n    _15447 = param_4.attenuation_color;\n    _15448 = param_4.attenuation_distance;\n    _15449 = param_4.hair;\n    _15450 = param_4.hair_shift;\n    _15451 = param_4.hair_secondary_shift;\n    _15452 = param_4.hair_secondary_color;\n    _15453 = param_4.hair_wrap;\n    _15454 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _15398;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _15429 = param_7;\n    _15431 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_15429, _15430, _15431, _15432, _15433, _15434, _15435, _15436, _15437, _15438, _15439, _15440, _15441, _15442, _15443, _15444, _15445, _15446, _15447, _15448, _15449, _15450, _15451, _15452, _15453, _15454);\n        vec3 param_10 = _15398;\n        fa_apply_weather(param_9, param_10);\n        _15429 = param_9.albedo;\n        _15430 = param_9.alpha;\n        _15431 = param_9.normal;\n        _15432 = param_9.metallic;\n        _15433 = param_9.roughness;\n        _15434 = param_9.occlusion;\n        _15435 = param_9.emission;\n        _15436 = param_9.clearcoat;\n        _15437 = param_9.clearcoat_roughness;\n        _15438 = param_9.sheen_color;\n        _15439 = param_9.sheen_roughness;\n        _15440 = param_9.anisotropy;\n        _15441 = param_9.anisotropy_rotation;\n        _15442 = param_9.specular;\n        _15443 = param_9.ior;\n        _15444 = param_9.specular_color;\n        _15445 = param_9.transmission;\n        _15446 = param_9.thickness;\n        _15447 = param_9.attenuation_color;\n        _15448 = param_9.attenuation_distance;\n        _15449 = param_9.hair;\n        _15450 = param_9.hair_shift;\n        _15451 = param_9.hair_secondary_shift;\n        _15452 = param_9.hair_secondary_color;\n        _15453 = param_9.hair_wrap;\n        _15454 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _15429;\n    }\n    else\n    {\n        vec3 _14526 = normalize(_15431);\n        bool _14532 = fa_mesh_fs_params[54].y > 0.5;\n        bool _14538;\n        if (_14532)\n        {\n            _14538 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _14538 = _14532;\n        }\n        if (_14538)\n        {\n            vec3 param_11 = _14526;\n            vec3 param_12 = _14466;\n            fa_pv_apply(param_11, param_12);\n        }\n        float _14549 = clamp(_15432, 0.0, 1.0);\n        float _14553 = clamp(_15433, 0.0500000007450580596923828125, 1.0);\n        float _14557 = _14553 * _14553;\n        float _14561 = _14557 * _14557;\n        float _14566 = max(dot(_14526, _14466), 9.9999997473787516355514526367188e-05);\n        float _14572 = 1.0 - _14549;\n        float _14573 = clamp(_15445, 0.0, 1.0) * _14572;\n        vec3 _14582 = (_15429 * _14572) * (1.0 - _14573);\n        vec3 _14589 = mix(vec3(0.039999999105930328369140625), _15429, vec3(_14549));\n        vec3 f0 = _14589;\n        SurfaceInput param_13 = SurfaceInput(fa_world_pos, _15398, fa_world_tangent, _14438, fa_vertex_color, _14466, gl_FrontFacing);\n        Surface param_14 = Surface(_15429, _15430, _15431, _15432, _15433, _15434, _15435, _15436, _15437, _15438, _15439, _15440, _15441, _15442, _15443, _15444, _15445, _15446, _15447, _15448, _15449, _15450, _15451, _15452, _15453, _15454);\n        vec3 param_15 = _14526;\n        vec3 param_16 = _14466;\n        float param_17 = _14549;\n        float param_18 = _14553;\n        vec3 param_19 = _14589;\n        FaLayers _14605 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        vec3 param_20 = _14526;\n        vec3 lit = (fa_indirect_diffuse(param_20) * _14582) * _15434;\n        if (_14605.on)\n        {\n            lit *= _14605.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (fa_mesh_fs_params[53].z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        vec3 _14703;\n        float _14774;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_21 = ln;\n            int _14646 = fa_cl_light(param_21);\n            int param_22 = _14646;\n            if (fa_baked_keep(param_22) <= 0.0)\n            {\n                continue;\n            }\n            bool _14660 = (fa_mesh_fs_params[53].z > 0.5) && (ln >= fa_cl_ndir);\n            bool _14667;\n            if (_14660)\n            {\n                int param_23 = _14646;\n                _14667 = !fa_light_looped(param_23);\n            }\n            else\n            {\n                _14667 = _14660;\n            }\n            if (_14667)\n            {\n                continue;\n            }\n            vec3 sgn = _15398;\n            bool _14676 = fa_mesh_fs_params[59].x > 0.0;\n            bool _14683;\n            if (_14676)\n            {\n                int param_24 = _14646;\n                _14683 = fa_light_type(param_24) < 2.5;\n            }\n            else\n            {\n                _14683 = _14676;\n            }\n            if (_14683)\n            {\n                int param_25 = _14646;\n                vec3 param_26 = fa_world_pos;\n                vec3 param_27 = _15398;\n                sgn = fa_leaf_shadow_normal(param_25, param_26, param_27);\n            }\n            bool _14702;\n            if (_14605.on)\n            {\n                _14702 = _14605.coat > 0.0;\n            }\n            else\n            {\n                _14702 = _14605.on;\n            }\n            if (_14702)\n            {\n                _14703 = _14605.nc;\n            }\n            else\n            {\n                _14703 = _14526;\n            }\n            bool _14723;\n            if (!_14676)\n            {\n                _14723 = _14605.on && _14605.hair_on;\n            }\n            else\n            {\n                _14723 = _14676;\n            }\n            int param_28 = _14646;\n            vec3 param_29 = fa_world_pos;\n            vec3 param_30 = sgn;\n            vec3 param_31 = _14526;\n            vec3 param_32 = _14703;\n            bool param_33 = _14723;\n            LightSample _14738 = fa_light_shadowed(param_28, param_29, param_30, param_31, param_32, param_33);\n            float _14745 = dot(_14526, _14738.direction);\n            float _14746 = max(_14745, 0.0);\n            float _14752 = _14738.attenuation * _14738.shadow;\n            vec3 _14757 = normalize(_14738.direction + _14466);\n            float _14762 = max(dot(_14526, _14757), 0.0);\n            float _14767 = max(dot(_14466, _14757), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_14605.on)\n                {\n                    _14774 = _14605.f90;\n                }\n                else\n                {\n                    _14774 = 1.0;\n                }\n                int param_34 = _14646;\n                vec3 param_35 = fa_world_pos;\n                vec3 param_36 = _14526;\n                vec3 param_37 = _14466;\n                vec3 param_38 = _14582;\n                vec3 param_39 = f0;\n                float param_40 = _14774;\n                float param_41 = _14553;\n                float param_42 = _14566;\n                float param_43 = _14752;\n                vec3 area = fa_area_shade(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43);\n                if (_14605.on)\n                {\n                    FaLayers param_44 = _14605;\n                    vec3 param_45 = area;\n                    int param_46 = _14646;\n                    vec3 param_47 = _14526;\n                    vec3 param_48 = _14466;\n                    vec3 param_49 = _14738.direction;\n                    float param_50 = _14566;\n                    float param_51 = _14752;\n                    area = fa_area_layers(param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_14605.on)\n                {\n                    FaLayers param_52 = _14605;\n                    vec3 param_53 = _14582;\n                    vec3 param_54 = f0;\n                    vec3 param_55 = _14526;\n                    vec3 param_56 = _14466;\n                    vec3 param_57 = _14738.direction;\n                    vec3 param_58 = _14757;\n                    float param_59 = _14746;\n                    float param_60 = _14566;\n                    float param_61 = _14762;\n                    float param_62 = _14767;\n                    float param_63 = _14557;\n                    float param_64 = _14561;\n                    int param_65 = _14646;\n                    lit += (fa_layers_light(param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64) * ((fa_light_rgb(param_65) * fa_light_tint) * _14752));\n                }\n                else\n                {\n                    float _14878 = ((_14762 * _14762) * (_14561 - 1.0)) + 1.0;\n                    int param_66 = _14646;\n                    lit += (((_14582 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _14767, 5.0))) * (((_14561 / ((3.1415927410125732421875 * _14878) * _14878)) * (0.5 / max(mix((2.0 * _14746) * _14566, _14746 + _14566, _14557), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _14746))) * (fa_light_rgb(param_66) * fa_light_tint)) * (_14746 * _14752));\n                }\n            }\n            if (_14676 && (!fa_light_is_area))\n            {\n                float _14946 = clamp(-_14745, 0.0, 1.0);\n                if (_14946 > 0.0)\n                {\n                    int param_67 = _14646;\n                    lit += (((_14582 * fa_mesh_fs_params[60].xyz) * (fa_light_rgb(param_67) * fa_light_tint)) * (((_14752 * _14946) * pow(clamp(dot(_14466, -_14738.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[59].y)) * fa_mesh_fs_params[59].x));\n                }\n            }\n        }\n        if (fa_mesh_fs_params[53].z > 0.5)\n        {\n            vec3 param_68 = fa_world_pos;\n            vec3 param_69 = _14582;\n            vec3 param_70 = max(f0, vec3(0.039999999105930328369140625));\n            vec3 _14998 = fa_rt_many(param_68, param_69, param_70);\n            lit += _14998;\n        }\n        FaLayers param_71 = _14605;\n        vec3 param_72 = _14526;\n        vec3 param_73 = _14466;\n        vec3 param_74 = f0;\n        float param_75 = _14553;\n        float param_76 = _15434;\n        vec3 param_77 = _14526;\n        float param_78 = _14553;\n        lit += (fa_layers_ibl(param_71, param_72, param_73, param_74, param_75, param_76) * fa_pv_reflect(param_77, param_78));\n        if (_14573 > 0.0)\n        {\n            float _15029;\n            if (_14605.on)\n            {\n                _15029 = _14605.f90;\n            }\n            else\n            {\n                _15029 = 1.0;\n            }\n            float _15037;\n            if (_14605.on)\n            {\n                _15037 = _14605.base_scale;\n            }\n            else\n            {\n                _15037 = 1.0;\n            }\n            Surface param_79 = Surface(_15429, _15430, _15431, _15432, _15433, _15434, _15435, _15436, _15437, _15438, _15439, _15440, _15441, _15442, _15443, _15444, _15445, _15446, _15447, _15448, _15449, _15450, _15451, _15452, _15453, _15454);\n            vec3 param_80 = _14526;\n            vec3 param_81 = _14466;\n            float param_82 = _14553;\n            vec3 param_83 = f0;\n            float param_84 = _15029;\n            float param_85 = _15037;\n            float param_86 = _14573;\n            float param_87 = fa_tr_blend;\n            vec3 _15061 = fa_transmitted(param_79, param_80, param_81, param_82, param_83, param_84, param_85, param_86, param_87);\n            fa_tr_blend = param_87;\n            lit += _15061;\n        }\n        result = lit;\n    }\n    vec3 _15068 = result;\n    vec3 _15069 = _15068 + _15435;\n    result = _15069;\n    vec3 param_88 = _15069;\n    vec3 param_89 = fa_world_pos;\n    vec3 _15075 = fa_shadow_debug(param_88, param_89);\n    result = _15075;\n    vec3 param_90 = _15075;\n    result = fa_pv_debug(param_90);\n    bool _15081 = fa_mesh_fs_params[7].w > 0.0;\n    bool _15088;\n    if (!_15081)\n    {\n        _15088 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _15088 = _15081;\n    }\n    if (_15088)\n    {\n        bool _15104;\n        if (_14445)\n        {\n            _15104 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _15104 = _14445;\n        }\n        vec4 _15105;\n        if (_15104)\n        {\n            _15105 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _15105 = fa_mesh_fs_params[0];\n        }\n        vec3 _15115 = fa_world_pos - _15105.xyz;\n        float _15121 = dot(_15115, fa_mesh_fs_params[9].xyz);\n        bool _15125 = fa_mesh_fs_params[9].w > 0.5;\n        float _15126;\n        if (_15125)\n        {\n            _15126 = _15121;\n        }\n        else\n        {\n            _15126 = length(_15115);\n        }\n        float _15138 = _15126 - fa_mesh_fs_params[8].x;\n        if (_15138 > 0.0)\n        {\n            float _15147 = fa_mesh_fs_params[7].w * _15138;\n            float tau = _15147 * _15147;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _15163;\n                if (_15125)\n                {\n                    _15163 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _15121);\n                }\n                else\n                {\n                    bool _15183;\n                    if (_14445)\n                    {\n                        _15183 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _15183 = _14445;\n                    }\n                    vec4 _15184;\n                    if (_15183)\n                    {\n                        _15184 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _15184 = fa_mesh_fs_params[0];\n                    }\n                    _15163 = _15184.y;\n                }\n                float _15203 = mix(_15163, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _15126, 0.0, 1.0));\n                float _15207 = fa_world_pos.y - _15203;\n                float _15212 = _15203 - fa_mesh_fs_params[8].z;\n                float _15217 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _15220 = _15212 <= 0.0;\n                bool _15221 = !_15220;\n                bool _15227;\n                if (_15221)\n                {\n                    _15227 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15227 = _15220;\n                }\n                float _15228;\n                if (_15227)\n                {\n                    _15228 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _15228 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _15212, 80.0));\n                }\n                bool _15255;\n                if (_15221)\n                {\n                    _15255 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15255 = _15220;\n                }\n                float _15256;\n                if (_15255)\n                {\n                    _15256 = fa_mesh_fs_params[8].y * _15212;\n                }\n                else\n                {\n                    _15256 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _15212, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _15281 = _15217 <= 0.0;\n                bool _15288;\n                if (!_15281)\n                {\n                    _15288 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15288 = _15281;\n                }\n                float _15289;\n                if (_15288)\n                {\n                    _15289 = fa_mesh_fs_params[8].y * _15217;\n                }\n                else\n                {\n                    _15289 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _15217, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _15316;\n                if (abs(_15207) < 0.001000000047497451305389404296875)\n                {\n                    _15316 = _15228;\n                }\n                else\n                {\n                    _15316 = (_15289 - _15256) / _15207;\n                }\n                tau += (_15138 * max(_15316, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_15126 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _15369 = 1.0 - fa_tr_blend;\n        result /= vec3(_15369);\n        _15430 *= _15369;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_91 = result;\n        vec3 _15386 = fa_retro_depth(param_91);\n        result = _15386;\n    }\n    fa_frag_color = vec4(result, _15430);\n}\n\n",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _169 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_169 >> 16) & 255), float((_169 >> 8) & 255), float(_169 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _338 = int(fa_skin[0].y);\n    return (_338 == (-2)) ? fa_anim_header : _338;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _348 = fa_morph_header();\n    if (_348 < 0)\n    {\n        return;\n    }\n    int param = _348;\n    vec4 _357 = fa_pal_texel(param);\n    int _363 = min(int(_357.x), 64);\n    int _367 = int(_357.y);\n    int _372 = max(int(_357.z), 1);\n    int _376 = int(_357.w);\n    int _379 = _376 & 1;\n    int _380 = 1 + _379;\n    int _384 = _380 + ((_376 >> 1) & 1);\n    if (gl_VertexID >= _367)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _424;\n    for (int i = 0; i < _363; i++)\n    {\n        int param_1 = (_348 + 1) + (i >> 1);\n        vec4 _419 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _424 = _419.xy;\n        }\n        else\n        {\n            _424 = _419.zw;\n        }\n        int _442 = ((int(_424.x) * _367) + gl_VertexID) * _384;\n        int param_2 = _442;\n        int param_3 = _372;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _424.y);\n        if (shading)\n        {\n            if (_379 != 0)\n            {\n                int param_4 = _442 + 1;\n                int param_5 = _372;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _424.y);\n            }\n            if ((_376 & 2) != 0)\n            {\n                int param_6 = _442 + _380;\n                int param_7 = _372;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _424.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _501 = tangent;\n    vec3 _503 = _501.xyz + dt;\n    tangent.x = _503.x;\n    tangent.y = _503.y;\n    tangent.z = _503.z;\n    bool _517;\n    if (shading)\n    {\n        _517 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _517 = shading;\n    }\n    if (_517)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_376 & 2) != 0)\n        {\n            vec4 _533 = tangent;\n            vec4 _535 = tangent;\n            vec4 _540 = tangent;\n            vec3 _542 = _540.xyz * inversesqrt(max(dot(_533.xyz, _535.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _542.x;\n            tangent.y = _542.y;\n            tangent.z = _542.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _219 = cross(model[1].xyz, model[2].xyz);\n    float _223 = (dot(model[0].xyz, _219) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_219 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _223, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _223), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _97 = fa_mesh_vs_params[11].x > 0.0;\n    bool _104;\n    if (_97)\n    {\n        _104 = p.w > 0.0;\n    }\n    else\n    {\n        _104 = _97;\n    }\n    if (_104)\n    {\n        vec2 _118 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        vec2 _134 = (floor(((_119.xy / vec2(_122)) * _118) + vec2(0.5)) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _146;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _574 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _733 = _574.world_pos;\n    fa_world_pos = _733;\n    fa_world_normal = _574.world_normal;\n    fa_world_tangent = _574.world_tangent;\n    fa_vertex_color = _574.color;\n    vec4 _601 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_733, 1.0);\n    vec4 clip = _601;\n    vec4 param_6 = _601;\n    vec4 _604 = fa_retro_snap(param_6);\n    clip = _604;\n    vec2 param_7 = _574.uv;\n    vec4 param_8 = _604;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _158 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_158 >> 16) & 255), float((_158 >> 8) & 255), float(_158 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _312 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _312) & 65535u);\n    return float((weights[i >> 1] >> _312) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _359 = int(fa_skin[1].x);\n    if (_359 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _376 = uintBitsToFloat(weights[i]);\n            int _389 = base + ((int(joints[i]) + ((_376 < 0.0) ? 256 : 0)) * 3);\n            float _392 = abs(_376);\n            int param = _389;\n            r0 += (fa_pal_texel(param) * _392);\n            int param_1 = _389 + 1;\n            r1 += (fa_pal_texel(param_1) * _392);\n            int param_2 = _389 + 2;\n            r2 += (fa_pal_texel(param_2) * _392);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _359)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _443 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_443 == 0.0)\n            {\n                break;\n            }\n            int _454 = base + (param_6 * 3);\n            total += _443;\n            int param_7 = _454;\n            r0 += (fa_pal_texel(param_7) * _443);\n            int param_8 = _454 + 1;\n            r1 += (fa_pal_texel(param_8) * _443);\n            int param_9 = _454 + 2;\n            r2 += (fa_pal_texel(param_9) * _443);\n        }\n        if ((_359 < 8) && (total > 0.0))\n        {\n            vec4 _492 = vec4(total);\n            r0 /= _492;\n            r1 /= _492;\n            r2 /= _492;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _208 = cross(model[1].xyz, model[2].xyz);\n    float _212 = (dot(model[0].xyz, _208) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_208 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _212, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _212), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _86 = fa_mesh_vs_params[11].x > 0.0;\n    bool _93;\n    if (_86)\n    {\n        _93 = p.w > 0.0;\n    }\n    else\n    {\n        _93 = _86;\n    }\n    if (_93)\n    {\n        vec2 _107 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _108 = p;\n        float _111 = p.w;\n        float _122 = p.w;\n        vec2 _123 = (floor(((_108.xy / vec2(_111)) * _107) + vec2(0.5)) / _107) * _122;\n        p.x = _123.x;\n        p.y = _123.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _135;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _135 = uv * p.w;\n    }\n    else\n    {\n        _135 = uv;\n    }\n    return _135;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _566 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _720 = _566.world_pos;\n    fa_world_pos = _720;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_vertex_color = _566.color;\n    vec4 _593 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_720, 1.0);\n    vec4 clip = _593;\n    vec4 param_6 = _593;\n    vec4 _596 = fa_retro_snap(param_6);\n    clip = _596;\n    vec2 param_7 = _566.uv;\n    vec4 param_8 = _596;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _678 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _678;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _597 = int(fa_skin[0].y);\n    return (_597 == (-2)) ? fa_anim_header : _597;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _607 = fa_morph_header();\n    if (_607 < 0)\n    {\n        return;\n    }\n    int param = _607;\n    vec4 _616 = fa_pal_texel(param);\n    int _622 = min(int(_616.x), 64);\n    int _626 = int(_616.y);\n    int _631 = max(int(_616.z), 1);\n    int _635 = int(_616.w);\n    int _638 = _635 & 1;\n    int _639 = 1 + _638;\n    int _643 = _639 + ((_635 >> 1) & 1);\n    if (gl_VertexID >= _626)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _683;\n    for (int i = 0; i < _622; i++)\n    {\n        int param_1 = (_607 + 1) + (i >> 1);\n        vec4 _678 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _683 = _678.xy;\n        }\n        else\n        {\n            _683 = _678.zw;\n        }\n        int _701 = ((int(_683.x) * _626) + gl_VertexID) * _643;\n        int param_2 = _701;\n        int param_3 = _631;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _683.y);\n        if (shading)\n        {\n            if (_638 != 0)\n            {\n                int param_4 = _701 + 1;\n                int param_5 = _631;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _683.y);\n            }\n            if ((_635 & 2) != 0)\n            {\n                int param_6 = _701 + _639;\n                int param_7 = _631;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _683.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _760 = tangent;\n    vec3 _762 = _760.xyz + dt;\n    tangent.x = _762.x;\n    tangent.y = _762.y;\n    tangent.z = _762.z;\n    bool _776;\n    if (shading)\n    {\n        _776 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _776 = shading;\n    }\n    if (_776)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_635 & 2) != 0)\n        {\n            vec4 _792 = tangent;\n            vec4 _794 = tangent;\n            vec4 _799 = tangent;\n            vec3 _801 = _799.xyz * inversesqrt(max(dot(_792.xyz, _794.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _801.x;\n            tangent.y = _801.y;\n            tangent.z = _801.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _338 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _338) & 65535u);\n    return float((weights[i >> 1] >> _338) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _385 = int(fa_skin[1].x);\n    if (_385 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _402 = uintBitsToFloat(weights[i]);\n            int _415 = base + ((int(joints[i]) + ((_402 < 0.0) ? 256 : 0)) * 3);\n            float _418 = abs(_402);\n            int param = _415;\n            r0 += (fa_pal_texel(param) * _418);\n            int param_1 = _415 + 1;\n            r1 += (fa_pal_texel(param_1) * _418);\n            int param_2 = _415 + 2;\n            r2 += (fa_pal_texel(param_2) * _418);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _385)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _469 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_469 == 0.0)\n            {\n                break;\n            }\n            int _480 = base + (param_6 * 3);\n            total += _469;\n            int param_7 = _480;\n            r0 += (fa_pal_texel(param_7) * _469);\n            int param_8 = _480 + 1;\n            r1 += (fa_pal_texel(param_8) * _469);\n            int param_9 = _480 + 2;\n            r2 += (fa_pal_texel(param_9) * _469);\n        }\n        if ((_385 < 8) && (total > 0.0))\n        {\n            vec4 _518 = vec4(total);\n            r0 /= _518;\n            r1 /= _518;\n            r2 /= _518;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _234 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _234) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_234 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _112 = fa_mesh_vs_params[11].x > 0.0;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        vec2 _133 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        vec2 _149 = (floor(((_134.xy / vec2(_137)) * _133) + vec2(0.5)) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _161;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _833 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1002 = _833.world_pos;\n    fa_world_pos = _1002;\n    fa_world_normal = _833.world_normal;\n    fa_world_tangent = _833.world_tangent;\n    fa_vertex_color = _833.color;\n    vec4 _860 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1002, 1.0);\n    vec4 clip = _860;\n    vec4 param_6 = _860;\n    vec4 _863 = fa_retro_snap(param_6);\n    clip = _863;\n    vec2 param_7 = _833.uv;\n    vec4 param_8 = _863;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _965 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _965;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _612 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_612, 1.0);\n    fa_world_pos = _612;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 _392 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 clip = _392;\n    vec4 param_6 = _392;\n    vec4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _462 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_612 + (fa_prev_model() * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _668;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _668 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _668 = uv;\n    }\n    return _668;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _218;\n    if (info.x < 0.0)\n    {\n        _218 = (-1.0) - info.x;\n    }\n    else\n    {\n        _218 = info.x;\n    }\n    int _229 = int(_218);\n    int param = _229 + (level >> 1);\n    vec4 _236 = fa_vt_texel(param);\n    vec2 _241;\n    if ((level & 1) == 0)\n    {\n        _241 = _236.xy;\n    }\n    else\n    {\n        _241 = _236.zw;\n    }\n    vec2 _260 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _263 = fract(uv);\n    vec2 _278 = min(floor((_263 * _260) * vec2(0.0078125)), ceil(_260 * vec2(0.0078125)) - vec2(1.0));\n    int _294 = (int(_241.x) + (int(_278.y) * int(_241.y))) + int(_278.x);\n    int param_1 = (_229 + 8) + (_294 >> 2);\n    vec4 _303 = fa_vt_texel(param_1);\n    int _307 = _294 & 3;\n    float _311;\n    if (_307 == 0)\n    {\n        _311 = _303.x;\n    }\n    else\n    {\n        float _319;\n        if (_307 == 1)\n        {\n            _319 = _303.y;\n        }\n        else\n        {\n            float _327;\n            if (_307 == 2)\n            {\n                _327 = _303.z;\n            }\n            else\n            {\n                _327 = _303.w;\n            }\n            _319 = _327;\n        }\n        _311 = _319;\n    }\n    float _341 = max(_311 - 1.0, 0.0);\n    float _346 = floor(_341 * 0.000244140625);\n    float _351 = _341 - (_346 * 4096.0);\n    float _356 = floor(_351 * 0.015625);\n    vec2 _372 = max(floor(info.yz * exp2(-_346)), vec2(1.0));\n    return vec4((((vec2(_351 - (_356 * 64.0), _356) * 136.0) + vec2(4.0)) + clamp((_263 * _372) - (min(floor(_278 * exp2(float(level) - _346)), ceil(_372 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _372 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _429 = dx * info.yz;\n    vec2 _434 = dy * info.yz;\n    float _438 = dot(_429, _429);\n    float _442 = dot(_434, _434);\n    float _464 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _475 = clamp((0.5 * log2(max(max(min(_438, _442), max(_438, _442) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _464);\n    float _478 = floor(_475);\n    weight = _475 - _478;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_478);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_478 + 1.0, _464));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _505 = dx * tap.zw;\n    vec2 _510 = dy * tap.zw;\n    float _518 = max(length(_505), length(_510)) * side;\n    float _522;\n    if (_518 > 4.0)\n    {\n        _522 = 4.0 / _518;\n    }\n    else\n    {\n        _522 = 1.0;\n    }\n    return vec4(_505 * _522, _510 * _522);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _564 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _570 = min(_564, vec2(128.0) - _564);\n    vec3 _585 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _595 = bvec3(min(_570.x, _570.y) < 2.0);\n    return vec4(vec3(_595.x ? vec3(0.0).x : _585.x, _595.y ? vec3(0.0).y : _585.y, _595.z ? vec3(0.0).z : _585.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _652 = fa_linear_to_srgb(param);\n        c = _652;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _660 = fa_srgb_to_linear(param_1);\n            c = _660;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _108;\n    if (i.front_facing)\n    {\n        _108 = i.world_normal;\n    }\n    else\n    {\n        _108 = -i.world_normal;\n    }\n    vec3 _132 = normalize(i.world_tangent.xyz - (_108 * dot(_108, i.world_tangent.xyz)));\n    vec3 _160 = normalize(((_132 * m.x) + ((cross(_108, _132) * i.world_tangent.w) * m.y)) + (_108 * m.z));\n    vec3 _163;\n    if (i.front_facing)\n    {\n        _163 = _160;\n    }\n    else\n    {\n        _163 = -_160;\n    }\n    return _163;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _695 = dFdx(i.uv);\n    vec2 _699 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _695;\n        vec2 param_3 = _699;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _695;\n        vec2 param_9 = _699;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _740 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _695;\n        vec2 param_13 = _699;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _751 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _740.xy, _740.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _751.xy, _751.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _810 = fa_tex_fix(param_21, param_22);\n    vec4 _1912 = base_t;\n    _1912.x = _810.x;\n    _1912.y = _810.y;\n    _1912.z = _810.z;\n    base_t = _1912;\n    vec4 _825 = (_1912 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1844 = i.world_normal;\n    vec2 _1867 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _847 = dFdx(i.uv);\n        vec2 _851 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _847;\n            vec2 param_26 = _851;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _847;\n            vec2 param_32 = _851;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _890 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _847;\n            vec2 param_36 = _851;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _901 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _890.xy, _890.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _901.xy, _901.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _960 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_960 * 2.0) - vec3(1.0);\n        bool _967 = fa_mesh_fs_params[58].w > 0.5;\n        bool _974;\n        if (_967)\n        {\n            _974 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _974 = _967;\n        }\n        if (_974)\n        {\n            _1867 = m.xy;\n        }\n        else\n        {\n            vec3 _983 = m;\n            vec2 _985 = _983.xy * fa_mesh_fs_params[6].x;\n            vec3 _1921 = _983;\n            _1921.x = _985.x;\n            _1921.y = _985.y;\n            m = _1921;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1921;\n            _1844 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _999 = dFdx(i.uv);\n    vec2 _1003 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _999;\n        vec2 param_51 = _1003;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _999;\n        vec2 param_57 = _1003;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1042 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _999;\n        vec2 param_61 = _1003;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1053 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1042.xy, _1042.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1053.xy, _1053.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1111 = fa_tex_fix(param_69, param_70);\n    vec4 _1925 = mrt;\n    _1925.x = _1111.x;\n    _1925.y = _1111.y;\n    _1925.z = _1111.z;\n    mrt = _1925;\n    vec2 _1137 = dFdx(i.uv);\n    vec2 _1141 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1137;\n        vec2 param_74 = _1141;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1137;\n        vec2 param_80 = _1141;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1180 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1137;\n        vec2 param_84 = _1141;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1191 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1180.xy, _1180.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1191.xy, _1191.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1251 = fa_tex_fix(param_92, param_93);\n    vec2 _1263 = dFdx(i.uv);\n    vec2 _1267 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1263;\n        vec2 param_97 = _1267;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1263;\n        vec2 param_103 = _1267;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1306 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1263;\n        vec2 param_107 = _1267;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1317 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1306.xy, _1306.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1317.xy, _1317.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1381 = fa_tex_fix(param_115, param_116);\n    float _1849 = fa_mesh_fs_params[20].x;\n    float _1850 = fa_mesh_fs_params[20].y;\n    float _1853 = fa_mesh_fs_params[20].z;\n    float _1852 = fa_mesh_fs_params[21].w;\n    float _1855 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1849 *= _1251.y;\n            _1850 *= _1251.z;\n            _1852 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1853 *= mrt.x;\n            _1855 *= mrt.w;\n        }\n    }\n    return Surface(_825.xyz, _825.w, _1844, clamp(fa_mesh_fs_params[5].x * _1111.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1111.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1251.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1381), _1849, _1850, fa_mesh_fs_params[21].xyz, _1852, _1853, fa_mesh_fs_params[20].w, _1855, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1867);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo = vec3(fa_mesh_fs_params[12].w * (-0.25));\n    s.alpha = 1.0;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1715 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1715 = -_1715;\n    }\n    vec2 param = fa_uv;\n    vec2 _1549 = fa_retro_uv(param);\n    bool _1557 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1565;\n    if (_1557)\n    {\n        _1565 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1565 = _1557;\n    }\n    vec4 _1566;\n    if (_1565)\n    {\n        _1566 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1566 = fa_mesh_fs_params[0];\n    }\n    vec3 _1579 = normalize(_1566.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1715, fa_world_tangent, _1549, fa_vertex_color, _1579, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1715, fa_world_tangent, _1549, fa_vertex_color, _1579, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1594 = normalize(param_3.normal);\n    vec3 _1609 = normalize(vec3(dot(fa_pre_r0, _1594), dot(fa_pre_r1, _1594), dot(fa_pre_r2, _1594)));\n    float _1621 = _1609.z;\n    vec2 e = _1609.xy / vec2((abs(_1609.x) + abs(_1609.y)) + abs(_1621));\n    if (_1621 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1664 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1671;\n    if (_1664)\n    {\n        _1671 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1671 = _1664;\n    }\n    if (_1671)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_180",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _364 = int(fa_skin[0].y);\n    return (_364 == (-2)) ? fa_anim_header : _364;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _374 = fa_morph_header();\n    if (_374 < 0)\n    {\n        return;\n    }\n    int param = _374;\n    vec4 _383 = fa_pal_texel(param);\n    int _389 = min(int(_383.x), 64);\n    int _393 = int(_383.y);\n    int _398 = max(int(_383.z), 1);\n    int _402 = int(_383.w);\n    int _405 = _402 & 1;\n    int _406 = 1 + _405;\n    int _410 = _406 + ((_402 >> 1) & 1);\n    if (gl_VertexID >= _393)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _450;\n    for (int i = 0; i < _389; i++)\n    {\n        int param_1 = (_374 + 1) + (i >> 1);\n        vec4 _445 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _450 = _445.xy;\n        }\n        else\n        {\n            _450 = _445.zw;\n        }\n        int _468 = ((int(_450.x) * _393) + gl_VertexID) * _410;\n        int param_2 = _468;\n        int param_3 = _398;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _450.y);\n        if (shading)\n        {\n            if (_405 != 0)\n            {\n                int param_4 = _468 + 1;\n                int param_5 = _398;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _450.y);\n            }\n            if ((_402 & 2) != 0)\n            {\n                int param_6 = _468 + _406;\n                int param_7 = _398;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _450.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _527 = tangent;\n    vec3 _529 = _527.xyz + dt;\n    tangent.x = _529.x;\n    tangent.y = _529.y;\n    tangent.z = _529.z;\n    bool _543;\n    if (shading)\n    {\n        _543 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _543 = shading;\n    }\n    if (_543)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_402 & 2) != 0)\n        {\n            vec4 _559 = tangent;\n            vec4 _561 = tangent;\n            vec4 _566 = tangent;\n            vec3 _568 = _566.xyz * inversesqrt(max(dot(_559.xyz, _561.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _568.x;\n            tangent.y = _568.y;\n            tangent.z = _568.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _119 = fa_mesh_vs_params[11].x > 0.0;\n    bool _126;\n    if (_119)\n    {\n        _126 = p.w > 0.0;\n    }\n    else\n    {\n        _126 = _119;\n    }\n    if (_126)\n    {\n        vec2 _140 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        vec2 _156 = (floor(((_141.xy / vec2(_144)) * _140) + vec2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _168;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _595 = fa_pal_texel(param);\n    int _600 = min(int(_595.x), 64);\n    int _604 = int(_595.y);\n    int _609 = max(int(_595.z), 1);\n    int _613 = int(_595.w);\n    int _621 = (1 + (_613 & 1)) + ((_613 >> 1) & 1);\n    if (gl_VertexID >= _604)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _652;\n    for (int i = 0; i < _600; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _647 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _652 = _647.xy;\n        }\n        else\n        {\n            _652 = _647.zw;\n        }\n        int param_2 = ((int(_652.x) * _604) + gl_VertexID) * _621;\n        int param_3 = _609;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _652.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _688 = int(fa_skin[0].z);\n    int hp = _688;\n    if (_688 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _801;\n    if (has_prev)\n    {\n        _801 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _801 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _816 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1088 = _816.world_pos;\n    mat4 _820 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _827 = vec4(_1088, 1.0);\n    fa_world_pos = _1088;\n    fa_world_normal = _816.world_normal;\n    fa_world_tangent = _816.world_tangent;\n    fa_vertex_color = _816.color;\n    vec4 _846 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _827;\n    vec4 clip = _846;\n    vec4 param_6 = _846;\n    vec4 _852 = fa_retro_snap(param_6);\n    clip = _852;\n    vec2 param_7 = _816.uv;\n    vec4 param_8 = _852;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_820 * _827).z;\n    fa_pre_r0 = vec3(_820[0].x, _820[1].x, _820[2].x);\n    fa_pre_r1 = vec3(_820[0].y, _820[1].y, _820[2].y);\n    fa_pre_r2 = vec3(_820[0].z, _820[1].z, _820[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_801)\n    {\n        vec4 _915 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _827).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1088 + (fa_prev_model() * _915).xyz) - (model * _915).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_180",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _183 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_183 >> 16) & 255), float((_183 >> 8) & 255), float(_183 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _341 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _341) & 65535u);\n    return float((weights[i >> 1] >> _341) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _387 = int(fa_skin[1].x);\n    if (_387 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _404 = uintBitsToFloat(weights[i]);\n            int _417 = base + ((int(joints[i]) + ((_404 < 0.0) ? 256 : 0)) * 3);\n            float _420 = abs(_404);\n            int param = _417;\n            r0 += (fa_pal_texel(param) * _420);\n            int param_1 = _417 + 1;\n            r1 += (fa_pal_texel(param_1) * _420);\n            int param_2 = _417 + 2;\n            r2 += (fa_pal_texel(param_2) * _420);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _387)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _471 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_471 == 0.0)\n            {\n                break;\n            }\n            int _482 = base + (param_6 * 3);\n            total += _471;\n            int param_7 = _482;\n            r0 += (fa_pal_texel(param_7) * _471);\n            int param_8 = _482 + 1;\n            r1 += (fa_pal_texel(param_8) * _471);\n            int param_9 = _482 + 2;\n            r2 += (fa_pal_texel(param_9) * _471);\n        }\n        if ((_387 < 8) && (total > 0.0))\n        {\n            vec4 _520 = vec4(total);\n            r0 /= _520;\n            r1 /= _520;\n            r2 /= _520;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _111 = fa_mesh_vs_params[11].x > 0.0;\n    bool _118;\n    if (_111)\n    {\n        _118 = p.w > 0.0;\n    }\n    else\n    {\n        _118 = _111;\n    }\n    if (_118)\n    {\n        vec2 _132 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _133 = p;\n        float _136 = p.w;\n        float _147 = p.w;\n        vec2 _148 = (floor(((_133.xy / vec2(_136)) * _132) + vec2(0.5)) / _132) * _147;\n        p.x = _148.x;\n        p.y = _148.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _160;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _160 = uv * p.w;\n    }\n    else\n    {\n        _160 = uv;\n    }\n    return _160;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _605 = int(fa_skin[1].x);\n    if (_605 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _622 = uintBitsToFloat(weights[i]);\n            int _634 = base + ((int(joints[i]) + ((_622 < 0.0) ? 256 : 0)) * 3);\n            float _637 = abs(_622);\n            int param = _634;\n            r0 += (fa_prev_pal_texel(param) * _637);\n            int param_1 = _634 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _637);\n            int param_2 = _634 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _637);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _605)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _688 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_688 == 0.0)\n            {\n                break;\n            }\n            int _699 = base + (param_6 * 3);\n            total += _688;\n            int param_7 = _699;\n            r0 += (fa_prev_pal_texel(param_7) * _688);\n            int param_8 = _699 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _688);\n            int param_9 = _699 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _688);\n        }\n        if ((_605 < 8) && (total > 0.0))\n        {\n            vec4 _737 = vec4(total);\n            r0 /= _737;\n            r1 /= _737;\n            r2 /= _737;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1045 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1045;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _859;\n    if (has_prev)\n    {\n        _859 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _859 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _874 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1150 = _874.world_pos;\n    mat4 _878 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _885 = vec4(_1150, 1.0);\n    fa_world_pos = _1150;\n    fa_world_normal = _874.world_normal;\n    fa_world_tangent = _874.world_tangent;\n    fa_vertex_color = _874.color;\n    vec4 _904 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _885;\n    vec4 clip = _904;\n    vec4 param_6 = _904;\n    vec4 _910 = fa_retro_snap(param_6);\n    clip = _910;\n    vec2 param_7 = _874.uv;\n    vec4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_878 * _885).z;\n    fa_pre_r0 = vec3(_878[0].x, _878[1].x, _878[2].x);\n    fa_pre_r1 = vec3(_878[0].y, _878[1].y, _878[2].y);\n    fa_pre_r2 = vec3(_878[0].z, _878[1].z, _878[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_859)\n    {\n        vec4 _974 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _885).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1150 + (fa_prev_model() * _974).xyz) - (model * _974).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1105 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1105;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_180",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _214 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_214 >> 16) & 255), float((_214 >> 8) & 255), float(_214 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _847 = int(fa_skin[0].y);\n    return (_847 == (-2)) ? fa_anim_header : _847;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _857 = fa_morph_header();\n    if (_857 < 0)\n    {\n        return;\n    }\n    int param = _857;\n    vec4 _866 = fa_pal_texel(param);\n    int _872 = min(int(_866.x), 64);\n    int _876 = int(_866.y);\n    int _881 = max(int(_866.z), 1);\n    int _885 = int(_866.w);\n    int _888 = _885 & 1;\n    int _889 = 1 + _888;\n    int _893 = _889 + ((_885 >> 1) & 1);\n    if (gl_VertexID >= _876)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _933;\n    for (int i = 0; i < _872; i++)\n    {\n        int param_1 = (_857 + 1) + (i >> 1);\n        vec4 _928 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _933 = _928.xy;\n        }\n        else\n        {\n            _933 = _928.zw;\n        }\n        int _951 = ((int(_933.x) * _876) + gl_VertexID) * _893;\n        int param_2 = _951;\n        int param_3 = _881;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _933.y);\n        if (shading)\n        {\n            if (_888 != 0)\n            {\n                int param_4 = _951 + 1;\n                int param_5 = _881;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _933.y);\n            }\n            if ((_885 & 2) != 0)\n            {\n                int param_6 = _951 + _889;\n                int param_7 = _881;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _933.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1010 = tangent;\n    vec3 _1012 = _1010.xyz + dt;\n    tangent.x = _1012.x;\n    tangent.y = _1012.y;\n    tangent.z = _1012.z;\n    bool _1026;\n    if (shading)\n    {\n        _1026 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1026 = shading;\n    }\n    if (_1026)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_885 & 2) != 0)\n        {\n            vec4 _1042 = tangent;\n            vec4 _1044 = tangent;\n            vec4 _1049 = tangent;\n            vec3 _1051 = _1049.xyz * inversesqrt(max(dot(_1042.xyz, _1044.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1051.x;\n            tangent.y = _1051.y;\n            tangent.z = _1051.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _372 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _372) & 65535u);\n    return float((weights[i >> 1] >> _372) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _418 = int(fa_skin[1].x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = uintBitsToFloat(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0))\n        {\n            vec4 _551 = vec4(total);\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _270 = cross(model[1].xyz, model[2].xyz);\n    float _274 = (dot(model[0].xyz, _270) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_270 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _274, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _274), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _142 = fa_mesh_vs_params[11].x > 0.0;\n    bool _149;\n    if (_142)\n    {\n        _149 = p.w > 0.0;\n    }\n    else\n    {\n        _149 = _142;\n    }\n    if (_149)\n    {\n        vec2 _163 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        vec2 _179 = (floor(((_164.xy / vec2(_167)) * _163) + vec2(0.5)) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _191;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _636 = int(fa_skin[1].x);\n    if (_636 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _653 = uintBitsToFloat(weights[i]);\n            int _665 = base + ((int(joints[i]) + ((_653 < 0.0) ? 256 : 0)) * 3);\n            float _668 = abs(_653);\n            int param = _665;\n            r0 += (fa_prev_pal_texel(param) * _668);\n            int param_1 = _665 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _668);\n            int param_2 = _665 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _668);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _636)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _719 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_719 == 0.0)\n            {\n                break;\n            }\n            int _730 = base + (param_6 * 3);\n            total += _719;\n            int param_7 = _730;\n            r0 += (fa_prev_pal_texel(param_7) * _719);\n            int param_8 = _730 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _719);\n            int param_9 = _730 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _719);\n        }\n        if ((_636 < 8) && (total > 0.0))\n        {\n            vec4 _768 = vec4(total);\n            r0 /= _768;\n            r1 /= _768;\n            r2 /= _768;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1078 = fa_pal_texel(param);\n    int _1083 = min(int(_1078.x), 64);\n    int _1087 = int(_1078.y);\n    int _1092 = max(int(_1078.z), 1);\n    int _1096 = int(_1078.w);\n    int _1104 = (1 + (_1096 & 1)) + ((_1096 >> 1) & 1);\n    if (gl_VertexID >= _1087)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1135;\n    for (int i = 0; i < _1083; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1130 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1135 = _1130.xy;\n        }\n        else\n        {\n            _1135 = _1130.zw;\n        }\n        int param_2 = ((int(_1135.x) * _1087) + gl_VertexID) * _1104;\n        int param_3 = _1092;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1135.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1171 = int(fa_skin[0].z);\n    int hp = _1171;\n    if (_1171 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1464 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1464) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1279;\n    if (has_prev)\n    {\n        _1279 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1279 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1294 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1587 = _1294.world_pos;\n    mat4 _1298 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1305 = vec4(_1587, 1.0);\n    fa_world_pos = _1587;\n    fa_world_normal = _1294.world_normal;\n    fa_world_tangent = _1294.world_tangent;\n    fa_vertex_color = _1294.color;\n    vec4 _1324 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1305;\n    vec4 clip = _1324;\n    vec4 param_6 = _1324;\n    vec4 _1330 = fa_retro_snap(param_6);\n    clip = _1330;\n    vec2 param_7 = _1294.uv;\n    vec4 param_8 = _1330;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_1298 * _1305).z;\n    fa_pre_r0 = vec3(_1298[0].x, _1298[1].x, _1298[2].x);\n    fa_pre_r1 = vec3(_1298[0].y, _1298[1].y, _1298[2].y);\n    fa_pre_r2 = vec3(_1298[0].z, _1298[1].z, _1298[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1279)\n    {\n        vec4 _1393 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1305).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1587 + (fa_prev_model() * _1393).xyz) - (model * _1393).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1546 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1546;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_180",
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
    }
  }
}
