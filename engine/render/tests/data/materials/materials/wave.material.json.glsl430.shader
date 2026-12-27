{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "deeac43456ac9813a25e83bad4156030f2536224c398b61dff35f80c798ddae5",
  "slang": "glsl430",
  "params": [
    "speed"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _144 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_144 >> 16) & 255), float((_144 >> 8) & 255), float(_144 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _206 = cross(model[1].xyz, model[2].xyz);\n    float _210 = (dot(model[0].xyz, _206) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_206 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _210, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _210), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _71 = fa_mesh_vs_params[11].x > 0.0;\n    bool _78;\n    if (_71)\n    {\n        _78 = p.w > 0.0;\n    }\n    else\n    {\n        _78 = _71;\n    }\n    if (_78)\n    {\n        vec2 _92 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _93 = p;\n        float _96 = p.w;\n        float _107 = p.w;\n        vec2 _108 = (floor(((_93.xy / vec2(_96)) * _92) + vec2(0.5)) / _92) * _107;\n        p.x = _108.x;\n        p.y = _108.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _120;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _120 = uv * p.w;\n    }\n    else\n    {\n        _120 = uv;\n    }\n    return _120;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _294 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _436 = _294.uv;\n    VertexData param_6 = _294;\n    vertex(param_6);\n    _436 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _325 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _325;\n    vec4 param_7 = _325;\n    vec4 _328 = fa_retro_snap(param_7);\n    clip = _328;\n    vec2 param_8 = _436;\n    vec4 param_9 = _328;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6545[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[71];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _10192;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _10192 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10192 = uv;\n    }\n    return _10192;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1830 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1837;\n    if (!_1830)\n    {\n        _1837 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1837 = _1830;\n    }\n    bool _1845;\n    if (!_1837)\n    {\n        _1845 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1845 = _1837;\n    }\n    bool _1852;\n    if (!_1845)\n    {\n        _1852 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1852 = _1845;\n    }\n    bool _1859;\n    if (!_1852)\n    {\n        _1859 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1859 = _1852;\n    }\n    if (_1859)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1869 = vec4(world_pos, 1.0);\n    float _1875 = dot(fa_mesh_fs_params[16], _1869);\n    if (!(_1875 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1897 = vec2(dot(fa_mesh_fs_params[14], _1869), dot(fa_mesh_fs_params[15], _1869)) / vec2(_1875);\n    int _1901 = int(fa_mesh_fs_params[18].x);\n    int _1905 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1905) + clamp(int(floor(((_1897.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1905 - 1)) * _1901)) + clamp(int(floor(((_1897.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1901 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1981 = fa_cluster_texel(param);\n    return ivec2(int(_1981.x), int(_1981.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _8525 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _8528 = fwidth(_8525);\n    bool _8531 = fa_mesh_fs_params[25].y > 0.5;\n    bool _8538;\n    if (!_8531)\n    {\n        _8538 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _8538 = _8531;\n    }\n    if (_8538)\n    {\n        fa_rt_slope = min(1.5 * _8528, 0.100000001490116119384765625 * _8525);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _8553 = fa_cluster_lookup(param);\n    fa_cl_slot = _8553.x;\n    fa_cl_local = _8553.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _9770;\n    if (info.x < 0.0)\n    {\n        _9770 = (-1.0) - info.x;\n    }\n    else\n    {\n        _9770 = info.x;\n    }\n    int _9781 = int(_9770);\n    int param = _9781 + (level >> 1);\n    vec4 _9788 = fa_vt_texel(param);\n    vec2 _9793;\n    if ((level & 1) == 0)\n    {\n        _9793 = _9788.xy;\n    }\n    else\n    {\n        _9793 = _9788.zw;\n    }\n    vec2 _9811 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _9814 = fract(uv);\n    vec2 _9828 = min(floor((_9814 * _9811) * vec2(0.0078125)), ceil(_9811 * vec2(0.0078125)) - vec2(1.0));\n    int _9844 = (int(_9793.x) + (int(_9828.y) * int(_9793.y))) + int(_9828.x);\n    int param_1 = (_9781 + 8) + (_9844 >> 2);\n    vec4 _9852 = fa_vt_texel(param_1);\n    int _9855 = _9844 & 3;\n    float _9859;\n    if (_9855 == 0)\n    {\n        _9859 = _9852.x;\n    }\n    else\n    {\n        float _9867;\n        if (_9855 == 1)\n        {\n            _9867 = _9852.y;\n        }\n        else\n        {\n            float _9875;\n            if (_9855 == 2)\n            {\n                _9875 = _9852.z;\n            }\n            else\n            {\n                _9875 = _9852.w;\n            }\n            _9867 = _9875;\n        }\n        _9859 = _9867;\n    }\n    float _9889 = max(_9859 - 1.0, 0.0);\n    float _9894 = floor(_9889 * 0.000244140625);\n    float _9899 = _9889 - (_9894 * 4096.0);\n    float _9903 = floor(_9899 * 0.015625);\n    vec2 _9919 = max(floor(info.yz * exp2(-_9894)), vec2(1.0));\n    return vec4((((vec2(_9899 - (_9903 * 64.0), _9903) * 136.0) + vec2(4.0)) + clamp((_9814 * _9919) - (min(floor(_9828 * exp2(float(level) - _9894)), ceil(_9919 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _9919 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _9972 = dx * info.yz;\n    vec2 _9977 = dy * info.yz;\n    float _9981 = dot(_9972, _9972);\n    float _9985 = dot(_9977, _9977);\n    float _10006 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10015 = clamp((0.5 * log2(max(max(min(_9981, _9985), max(_9981, _9985) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _10006);\n    float _10018 = floor(_10015);\n    weight = _10015 - _10018;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_10018);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_10018 + 1.0, _10006));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _10045 = dx * tap.zw;\n    vec2 _10050 = dy * tap.zw;\n    float _10058 = max(length(_10045), length(_10050)) * side;\n    float _10062;\n    if (_10058 > 4.0)\n    {\n        _10062 = 4.0 / _10058;\n    }\n    else\n    {\n        _10062 = 1.0;\n    }\n    return vec4(_10045 * _10062, _10050 * _10062);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _10104 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _10110 = min(_10104, vec2(128.0) - _10104);\n    vec3 _10123 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _10131 = bvec3(min(_10110.x, _10110.y) < 2.0);\n    return vec4(vec3(_10131.x ? vec3(0.0).x : _10123.x, _10131.y ? vec3(0.0).y : _10123.y, _10131.z ? vec3(0.0).z : _10123.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _10176 = fa_linear_to_srgb(param);\n        c = _10176;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _10184 = fa_srgb_to_linear(param_1);\n            c = _10184;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _685;\n    if (i.front_facing)\n    {\n        _685 = i.world_normal;\n    }\n    else\n    {\n        _685 = -i.world_normal;\n    }\n    vec3 _709 = normalize(i.world_tangent.xyz - (_685 * dot(_685, i.world_tangent.xyz)));\n    vec3 _736 = normalize(((_709 * m.x) + ((cross(_685, _709) * i.world_tangent.w) * m.y)) + (_685 * m.z));\n    vec3 _739;\n    if (i.front_facing)\n    {\n        _739 = _736;\n    }\n    else\n    {\n        _739 = -_736;\n    }\n    return _739;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _10321 = dFdx(i.uv);\n    vec2 _10325 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[62].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[62];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _10321;\n        vec2 param_3 = _10325;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _10321;\n        vec2 param_9 = _10325;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[62].w;\n        vec4 _10365 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _10321;\n        vec2 param_13 = _10325;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[62].w;\n        vec4 _10376 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _10365.xy, _10365.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _10376.xy, _10376.zw), vec4(param_7));\n        if (fa_mesh_fs_params[62].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[62];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _10435 = fa_tex_fix(param_21, param_22);\n    vec4 _14341 = base_t;\n    _14341.x = _10435.x;\n    _14341.y = _10435.y;\n    _14341.z = _10435.z;\n    base_t = _14341;\n    vec4 _10449 = (_14341 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _14001 = i.world_normal;\n    vec2 _14024 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _10469 = dFdx(i.uv);\n        vec2 _10473 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[63].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[63];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _10469;\n            vec2 param_26 = _10473;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _10469;\n            vec2 param_32 = _10473;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[63].w;\n            vec4 _10512 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _10469;\n            vec2 param_36 = _10473;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[63].w;\n            vec4 _10523 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _10512.xy, _10512.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _10523.xy, _10523.zw), vec4(param_30));\n            if (fa_mesh_fs_params[63].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[63];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _10582 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_10582 * 2.0) - vec3(1.0);\n        bool _10589 = fa_mesh_fs_params[57].w > 0.5;\n        bool _10596;\n        if (_10589)\n        {\n            _10596 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _10596 = _10589;\n        }\n        if (_10596)\n        {\n            _14024 = m.xy;\n        }\n        else\n        {\n            vec3 _10605 = m;\n            vec2 _10607 = _10605.xy * fa_mesh_fs_params[6].x;\n            vec3 _14350 = _10605;\n            _14350.x = _10607.x;\n            _14350.y = _10607.y;\n            m = _14350;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _14350;\n            _14001 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _10621 = dFdx(i.uv);\n    vec2 _10625 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[64].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[64];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _10621;\n        vec2 param_51 = _10625;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _10621;\n        vec2 param_57 = _10625;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[64].w;\n        vec4 _10664 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _10621;\n        vec2 param_61 = _10625;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[64].w;\n        vec4 _10675 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _10664.xy, _10664.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _10675.xy, _10675.zw), vec4(param_55));\n        if (fa_mesh_fs_params[64].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[64];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _10733 = fa_tex_fix(param_69, param_70);\n    vec4 _14354 = mrt;\n    _14354.x = _10733.x;\n    _14354.y = _10733.y;\n    _14354.z = _10733.z;\n    mrt = _14354;\n    vec2 _10757 = dFdx(i.uv);\n    vec2 _10761 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[65];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _10757;\n        vec2 param_74 = _10761;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _10757;\n        vec2 param_80 = _10761;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[65].w;\n        vec4 _10800 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _10757;\n        vec2 param_84 = _10761;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[65].w;\n        vec4 _10811 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _10800.xy, _10800.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _10811.xy, _10811.zw), vec4(param_78));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[65];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _10870 = fa_tex_fix(param_92, param_93);\n    vec2 _10882 = dFdx(i.uv);\n    vec2 _10886 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[66];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _10882;\n        vec2 param_97 = _10886;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _10882;\n        vec2 param_103 = _10886;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[66].w;\n        vec4 _10925 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _10882;\n        vec2 param_107 = _10886;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[66].w;\n        vec4 _10936 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _10925.xy, _10925.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _10936.xy, _10936.zw), vec4(param_101));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[66];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _11000 = fa_tex_fix(param_115, param_116);\n    float _14006 = fa_mesh_fs_params[20].x;\n    float _14007 = fa_mesh_fs_params[20].y;\n    float _14010 = fa_mesh_fs_params[20].z;\n    float _14009 = fa_mesh_fs_params[21].w;\n    float _14012 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _14006 *= _10870.y;\n            _14007 *= _10870.z;\n            _14009 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _14010 *= mrt.x;\n            _14012 *= mrt.w;\n        }\n    }\n    return Surface(_10449.xyz, _10449.w, _14001, clamp(fa_mesh_fs_params[5].x * _10733.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _10733.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_10870.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _11000), _14006, _14007, fa_mesh_fs_params[21].xyz, _14009, _14010, fa_mesh_fs_params[20].w, _14012, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _14024);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2061 = rect.zw - rect.xy;\n    vec2 _2065 = _2061 * atlas;\n    vec2 _2069 = ddx * _2065;\n    vec2 _2073 = ddy * _2065;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2061), clamp(0.5 * log2(max(max(dot(_2069, _2069), dot(_2073, _2073)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2106 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2113;\n    if (!_2106)\n    {\n        _2113 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2113 = _2106;\n    }\n    if (_2113)\n    {\n        return;\n    }\n    vec3 _2119 = dFdx(world_pos);\n    vec3 _2122 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2126 = fa_cluster_texel(param);\n    int _2130 = int(_2126.w);\n    if (_2130 < 1)\n    {\n        return;\n    }\n    int _2140 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2140;\n    vec4 _2144 = fa_light_texel(param_1);\n    vec2 _2147 = _2144.yz;\n    int _2151 = int(_2144.w);\n    int param_2 = _2140 + 1;\n    vec4 _2156 = fa_light_texel(param_2);\n    float _2157 = _2156.x;\n    int _2163 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2167 = int(_2126.z);\n    vec3 _2432;\n    for (int k = 0; k < _2130; k++)\n    {\n        int _2180 = _2167 + k;\n        int param_3 = _2151 + (_2180 >> 2);\n        int _2197 = (_2140 + 2) + (int(fa_light_texel(param_3)[_2180 & 3]) * 7);\n        int param_4 = _2197 + 6;\n        vec4 _2202 = fa_light_texel(param_4);\n        if (((int(_2202.w + 0.5) >> _2163) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2197;\n        vec4 _2217 = fa_light_texel(param_5);\n        int param_6 = _2197 + 1;\n        vec4 _2222 = fa_light_texel(param_6);\n        int param_7 = _2197 + 2;\n        vec4 _2227 = fa_light_texel(param_7);\n        vec3 _2230 = _2217.xyz;\n        float _2235 = dot(_2230, world_pos) + _2217.w;\n        vec3 _2237 = _2222.xyz;\n        float _2242 = dot(_2237, world_pos) + _2222.w;\n        vec3 _2244 = _2227.xyz;\n        float _2249 = dot(_2244, world_pos) + _2227.w;\n        bool _2254 = abs(_2235) > 0.5;\n        bool _2262;\n        if (!_2254)\n        {\n            _2262 = abs(_2242) > 0.5;\n        }\n        else\n        {\n            _2262 = _2254;\n        }\n        bool _2270;\n        if (!_2262)\n        {\n            _2270 = abs(_2249) > 0.5;\n        }\n        else\n        {\n            _2270 = _2262;\n        }\n        if (_2270)\n        {\n            continue;\n        }\n        float _2285 = clamp(dot(geo_normal, normalize(_2244)) * _2202.z, 0.0, 1.0);\n        if (_2285 <= 0.0)\n        {\n            continue;\n        }\n        float _2305 = (clamp((0.5 - abs(_2249)) * 10.0, 0.0, 1.0) * _2285) * _2202.x;\n        vec2 _2313 = vec2(_2235 + 0.5, 0.5 - _2242);\n        vec2 _2323 = vec2(dot(_2230, _2119), dot(_2237, _2119));\n        vec2 _2333 = vec2(dot(_2230, _2122), dot(_2237, _2122));\n        int param_8 = _2197 + 5;\n        vec4 _2338 = fa_light_texel(param_8);\n        int param_9 = _2197 + 3;\n        vec4 _2343 = fa_light_texel(param_9);\n        int param_10 = _2197 + 4;\n        vec4 _2348 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2338.xyz;\n        bool _2358 = _2343.z > _2343.x;\n        if (_2358)\n        {\n            vec4 param_11 = _2343;\n            vec2 param_12 = _2313;\n            vec2 param_13 = _2147;\n            vec2 param_14 = _2323;\n            vec2 param_15 = _2333;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2157 > 0.5) && (_2157 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2384 = fa_dc_to_linear(param_16);\n                vec4 _14102 = tx;\n                _14102.x = _2384.x;\n                _14102.y = _2384.y;\n                _14102.z = _2384.z;\n                tx = _14102;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2305 * tex_a) * _2338.w, 0.0, 1.0)));\n        if (_2348.z > _2348.x)\n        {\n            vec4 param_17 = _2348;\n            vec2 param_18 = _2313;\n            vec2 param_19 = _2147;\n            vec2 param_20 = _2323;\n            vec2 param_21 = _2333;\n            vec4 _2428 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2157 > 1.5)\n            {\n                vec3 param_22 = _2428.xyz;\n                vec3 _2438 = fa_dc_to_srgb(param_22);\n                _2432 = _2438;\n            }\n            else\n            {\n                _2432 = _2428.xyz;\n            }\n            vec3 _2447 = (_2432 * 2.0) - vec3(1.0);\n            vec2 _2452 = _2447.xy * _2202.y;\n            vec3 _2474 = (normalize(_2230) * _2452.x) + (normalize(_2237) * _2452.y);\n            vec3 _2477 = normalize(normal);\n            normal = normalize(mix(_2477, normalize((_2477 * max(_2447.z, 0.0500000007450580596923828125)) + (_2474 - (_2477 * dot(_2477, _2474)))), vec3(clamp(_2305 * (_2358 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _11329 = ix < org.x;\n    bool _11338;\n    if (!_11329)\n    {\n        _11338 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11338 = _11329;\n    }\n    bool _11346;\n    if (!_11338)\n    {\n        _11346 = iz < org.y;\n    }\n    else\n    {\n        _11346 = _11338;\n    }\n    bool _11355;\n    if (!_11346)\n    {\n        _11355 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11355 = _11346;\n    }\n    if (_11355)\n    {\n        return 0.0;\n    }\n    int _11365 = ((ix & 31) * 32) + (iz & 31);\n    int _11370 = base + (_11365 >> 2);\n    vec4 _11381 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_11370 & 1023, _11370 >> 10), 0);\n    int _11384 = _11365 & 3;\n    float _11388;\n    if (_11384 == 0)\n    {\n        _11388 = _11381.x;\n    }\n    else\n    {\n        float _11396;\n        if (_11384 == 1)\n        {\n            _11396 = _11381.y;\n        }\n        else\n        {\n            float _11404;\n            if (_11384 == 2)\n            {\n                _11404 = _11381.z;\n            }\n            else\n            {\n                _11404 = _11381.w;\n            }\n            _11396 = _11404;\n        }\n        _11388 = _11396;\n    }\n    return float(y < (_11388 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[67].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _11434 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _11439 = _11434.xz - vec2(0.5);\n    vec2 _11442 = floor(_11439);\n    vec2 _11446 = _11439 - _11442;\n    int _11450 = int(_11442.x);\n    int _11454 = int(_11442.y);\n    int _11458 = int(fa_mesh_fs_params[67].x);\n    ivec2 _11466 = ivec2(int(fa_mesh_fs_params[67].y), int(fa_mesh_fs_params[67].z));\n    int param = _11450;\n    int param_1 = _11454;\n    float _11474 = _11434.y;\n    float param_2 = _11474;\n    int param_3 = _11458;\n    ivec2 param_4 = _11466;\n    int _11482 = _11450 + 1;\n    int param_5 = _11482;\n    int param_6 = _11454;\n    float param_7 = _11474;\n    int param_8 = _11458;\n    ivec2 param_9 = _11466;\n    int _11496 = _11454 + 1;\n    int param_10 = _11450;\n    int param_11 = _11496;\n    float param_12 = _11474;\n    int param_13 = _11458;\n    ivec2 param_14 = _11466;\n    int param_15 = _11482;\n    int param_16 = _11496;\n    float param_17 = _11474;\n    int param_18 = _11458;\n    ivec2 param_19 = _11466;\n    float _11526 = _11446.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _11526), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _11526), _11446.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[68].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _11116 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _11126 = _11116 + vec3(dot(_11116, _11116.yzx + vec3(33.3300018310546875)));\n    return fract((_11126.x + _11126.y) * _11126.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _11140 = floor(p);\n    vec2 _11143 = fract(p);\n    vec2 _11151 = (_11143 * _11143) * (vec2(3.0) - (_11143 * 2.0));\n    vec2 _11156 = mod(_11140, vec2(period));\n    vec2 _11163 = mod(_11140 + vec2(1.0), vec2(period));\n    vec2 param = _11156;\n    vec2 param_1 = vec2(_11163.x, _11156.y);\n    float _11175 = _11151.x;\n    vec2 param_2 = vec2(_11156.x, _11163.y);\n    vec2 param_3 = _11163;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _11175), mix(fa_hash21(param_2), fa_hash21(param_3), _11175), _11151.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _11218 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_11218 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _11226 = xz * 3.0;\n    vec2 _11232 = mod(floor(_11226), vec2(3840.0));\n    vec2 param = _11232 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _11250 = fract(_11226) - vec2(0.5);\n    vec2 param_1 = _11232 + vec2(3.0);\n    vec2 param_2 = _11232 + vec2(29.0);\n    vec2 _11268 = _11250 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _11232 + vec2(17.0);\n    float _11280 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _11283 = length(_11268);\n    float _11288 = _11283 - (_11280 * 0.3499999940395355224609375);\n    return (_11268 / vec2(max(_11283, 9.9999997473787516355514526367188e-05))) * ((sin(_11288 * 70.0) * (((1.0 - _11280) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_11288)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_11250.x), abs(_11250.y))))) * _11218);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _11542 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _11542;\n    float _11546 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _11546;\n    float _11550 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _11550;\n    if (((_11542 <= 0.0) && (_11546 <= 0.0)) && (_11550 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _11568 = 1.0 - fa_shelter(param);\n    float _11570 = wet;\n    float _11571 = _11570 * _11568;\n    wet = _11571;\n    float _11573 = snow;\n    float _11574 = _11573 * _11568;\n    snow = _11574;\n    float _11576 = pud;\n    float _11577 = _11576 * _11568;\n    pud = _11577;\n    if (((_11571 <= 0.0) && (_11574 <= 0.0)) && (_11577 <= 0.0))\n    {\n        return;\n    }\n    vec3 _11592 = s.normal;\n    float _11596 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_11592).y);\n    float _11599 = s.metallic;\n    float _11601 = 1.0 - clamp(_11599, 0.0, 1.0);\n    float _11605 = 1.0 - _11596;\n    float _11606 = wet * _11605;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _11606) * _11601));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _11606);\n    float _11629 = (0.300000011920928955078125 * _11606) * _11601;\n    if (_11629 > s.clearcoat)\n    {\n        s.clearcoat = _11629;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _11642;\n    if (pud > 0.0)\n    {\n        _11642 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _11642 = 0.0;\n    }\n    if (_11642 > 0.0)\n    {\n        vec2 _11660 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _11660 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_11660 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _11693 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _11642) * _11605;\n        if (_11693 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_11693));\n            float _11708 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_11708 > 0.0)\n            {\n                vec2 param_5 = _11660;\n                float param_6 = _11708;\n                float param_7 = fa_footprint;\n                vec2 _11720 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_11720.x, 0.0, _11720.y) * _11693);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _11693));\n            s.metallic *= (1.0 - _11693);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _11693);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _11693);\n            s.clearcoat = max(s.clearcoat, _11693);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_11596 * 0.949999988079071044921875));\n    s.metallic *= _11605;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _11596);\n    s.clearcoat *= _11605;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6470 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6478 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6481 = int(_6470);\n    int _6484 = int(_6478);\n    float _6494 = _6478 - float(_6484);\n    int _6549 = (_6481 * 9) + _6484;\n    int _6569 = ((_6481 + 1) * 9) + _6484;\n    return mix(mix(_6545[_6549], _6545[_6549 + 1], _6494), mix(_6545[_6569], _6545[_6569 + 1], _6494), _6470 - float(_6481));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _13910 = false;\n    float _13911 = 1.0;\n    float _13912 = 1.0;\n    float _13913 = 1.0;\n    float _13914 = 0.0;\n    float _13915 = 0.0;\n    float _13916 = 0.0;\n    float _13917 = 0.0;\n    float _13919 = 1.0;\n    bool _13920 = false;\n    vec3 _13921 = vec3(0.0);\n    float _13922 = 1.0;\n    float _13923 = 1.0;\n    float _13924 = 1.0;\n    float _13925 = 0.0;\n    float _13926 = 0.0;\n    vec3 _13927 = vec3(1.0, 0.0, 0.0);\n    vec3 _13928 = vec3(0.0, 0.0, 1.0);\n    float _13929 = 1.0;\n    float _13930 = 1.0;\n    bool _13931 = false;\n    float _13932 = 0.0;\n    vec3 _13933 = vec3(1.0, 0.0, 0.0);\n    float _13934 = 0.0;\n    float _13935 = 0.0;\n    vec3 _13936 = vec3(1.0);\n    float _13937 = 0.0;\n    float _6628 = clamp(s.specular, 0.0, 1.0);\n    float _6632 = clamp(s.ior, 1.0, 3.0);\n    bool _6637 = (_6628 != 1.0) || (_6632 != 1.5);\n    bool _6645;\n    if (!_6637)\n    {\n        _6645 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6645 = _6637;\n    }\n    if (_6645)\n    {\n        float _6653 = (_6632 - 1.0) / (_6632 + 1.0);\n        f0 = mix(min(vec3(_6653 * _6653) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6628, s.albedo, vec3(metallic));\n        _13911 = mix(_6628, 1.0, metallic);\n        _13910 = true;\n    }\n    float _6680 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6680 > 0.0)\n    {\n        float _6688 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13914 = _6680;\n        _13915 = _6688;\n        float _6695 = _6688 * _6688;\n        _13916 = _6695;\n        _13917 = _6695 * _6695;\n        float _6707 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13919 = _6707;\n        _13912 = 1.0 - (_6680 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6707, 0.0, 1.0), 5.0))));\n        _13910 = true;\n    }\n    vec3 _6726 = max(s.sheen_color, vec3(0.0));\n    float _6735 = max(_6726.x, max(_6726.y, _6726.z));\n    if (_6735 > 0.0)\n    {\n        float _6743 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13920 = true;\n        _13921 = _6726;\n        _13922 = _6743;\n        _13923 = _6743 * _6743;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6743;\n        float _6760 = fa_sheen_albedo(param, param_1);\n        _13925 = _6760;\n        _13924 = 1.0 - min(_6735 * _6760, 1.0);\n        _13910 = true;\n    }\n    _13913 = _13912 * _13924;\n    float _6779 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6779 != 0.0)\n    {\n        vec3 _6794 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6794;\n        if (dot(_6794, _6794) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6806 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6806.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6806.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6806.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6810 = t;\n        vec3 _6811 = normalize(_6810);\n        t = _6811;\n        vec3 _6836 = normalize((_6811 * cos(s.anisotropy_rotation)) + ((cross(n, _6811) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _13927 = _6836;\n        _13928 = cross(n, _6836);\n        float _6846 = roughness * roughness;\n        float _6852 = mix(_6846, 1.0, _6779 * _6779);\n        bool _6854 = _6779 > 0.0;\n        _13929 = _6854 ? _6852 : _6846;\n        _13930 = _6854 ? _6846 : _6852;\n        _13926 = _6779;\n        _13910 = true;\n    }\n    float _6871 = clamp(s.hair, 0.0, 1.0);\n    if (_6871 > 0.0)\n    {\n        vec3 _6886 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6886;\n        if (dot(_6886, _6886) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6897 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6897.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6897.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6897.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6901 = t_1;\n        vec3 _6902 = normalize(_6901);\n        t_1 = _6902;\n        vec3 _6911 = cross(n, _6902) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13933 = normalize((t_1 * s.hair_flow.x) + (_6911 * s.hair_flow.y));\n        }\n        else\n        {\n            _13933 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6911 * sin(s.anisotropy_rotation)));\n        }\n        _13931 = true;\n        _13932 = _6871;\n        _13934 = clamp(s.hair_shift, -1.0, 1.0);\n        _13935 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13936 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _13937 = clamp(s.hair_wrap, 0.0, 1.0) * _6871;\n        _13910 = true;\n    }\n    return FaLayers(_13910, _13911, _13912, _13913, _13914, _13915, _13916, _13917, i.world_normal, _13919, _13920, _13921, _13922, _13923, _13924, _13925, _13926, _13927, _13928, _13929, _13930, _13931, _13932, _13933, _13934, _13935, _13936, _13937);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5630 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5630;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6282 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6287 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6282 > 0.0005000000237487256526947021484375)\n    {\n        if (_6287)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6282;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6282;\n        }\n    }\n    bool _6337 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6337)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6368 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6368)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6287 || _6337) || _6368)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5650 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5653 = _5650.x;\n    float _5655 = _5650.z;\n    vec2 e = vec2(_5653, _5655);\n    if (_5650.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5655)) * ((_5653 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5653)) * ((_5655 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _11808 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _11813 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _11818 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _11823 = fa_light_texel(param_3);\n    bool _11826 = _11823.z < 0.5;\n    bool _11834;\n    if (!_11826)\n    {\n        _11834 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _11834 = _11826;\n    }\n    if (_11834)\n    {\n        return vec3(0.0);\n    }\n    float _11841 = max(_11808.w, 9.9999997473787516355514526367188e-05);\n    vec3 _11844 = _11813.xyz;\n    vec3 _11848 = _11808.xyz;\n    vec3 _11852 = (fa_world_pos - _11848) / vec3(_11841);\n    vec3 _11861 = min(_11852 + vec3(0.5), (_11844 - vec3(0.5)) - _11852);\n    float _11870 = min(_11861.x, min(_11861.y, _11861.z));\n    if (!(_11870 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _11885 = _11844 - vec3(1.0);\n    vec3 _11886 = clamp(_11852, vec3(0.0), _11885);\n    vec3 _11894 = min(floor(_11886), max(_11844 - vec3(2.0), vec3(0.0)));\n    vec3 _11898 = _11886 - _11894;\n    vec3 _11909 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _11841));\n    int _11914 = int(_11818.y + 0.5);\n    float _11919 = 0.3257350027561187744140625 * n.y;\n    float _11923 = 0.3257350027561187744140625 * n.z;\n    float _11927 = 0.3257350027561187744140625 * n.x;\n    float _11934 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11941 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11950 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11957 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11970 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _11977 = 8 + int(_11823.w);\n    float _12004;\n    float _12017;\n    float _12031;\n    for (int k = 0; k < _11977; k++)\n    {\n        float _11990 = float(k & 1);\n        float _11994 = float((k >> 1) & 1);\n        float _11998 = float((k >> 2) & 1);\n        if (_11990 > 0.5)\n        {\n            _12004 = _11898.x;\n        }\n        else\n        {\n            _12004 = 1.0 - _11898.x;\n        }\n        if (_11994 > 0.5)\n        {\n            _12017 = _11898.y;\n        }\n        else\n        {\n            _12017 = 1.0 - _11898.y;\n        }\n        if (_11998 > 0.5)\n        {\n            _12031 = _11898.z;\n        }\n        else\n        {\n            _12031 = 1.0 - _11898.z;\n        }\n        float _12041 = (_12004 * _12017) * _12031;\n        if (!(_12041 > 0.0))\n        {\n            continue;\n        }\n        vec3 _12054 = min(_11894 + vec3(_11990, _11994, _11998), _11885);\n        int _12074 = int(((_11818.x + _12054.x) + (_11813.x * (_12054.y + (_11813.y * _12054.z)))) + 0.5);\n        vec2 _12088 = vec2(float(_12074 % _11914) * 10.0, 1024.0 + (float(_12074 / _11914) * 11.0));\n        vec2 param_4 = _12088 + vec2(9.5, 10.5);\n        vec4 _12096 = fa_gi_fetch(param_4);\n        bool _12099 = _12096.y < 0.5;\n        bool _12108;\n        if (!_12099)\n        {\n            _12108 = _12096.x > _11823.y;\n        }\n        else\n        {\n            _12108 = _12099;\n        }\n        if (_12108)\n        {\n            continue;\n        }\n        vec3 _12120 = _11909 - (_11848 + (_12054 * _11841));\n        float _12123 = length(_12120);\n        vec3 _12129 = _12120 / vec3(max(_12123, 9.9999997473787516355514526367188e-05));\n        float _12139 = max(9.9999997473787516355514526367188e-05, (dot(-_12129, n) + 1.0) * 0.5);\n        float w = _12041 * (_12139 * _12139);\n        vec3 param_5 = _12129;\n        vec2 param_6 = (_12088 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _12158 = fa_gi_fetch(param_6);\n        float _12165 = _12123 / max(_11818.z, 9.9999997473787516355514526367188e-05);\n        float _12168 = _12158.x;\n        if (_12165 > _12168)\n        {\n            float _12181 = max(_12158.y - (_12168 * _12168), 0.0);\n            float _12186 = _12165 - _12168;\n            float _12195 = _12181 / max(_12181 + (_12186 * _12186), 9.9999999600419720025001879548654e-13);\n            w *= ((_12195 * _12195) * _12195);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _12088 + vec2(0.5, 10.5);\n        vec2 param_8 = _12088 + vec2(1.5, 10.5);\n        vec2 param_9 = _12088 + vec2(2.5, 10.5);\n        vec2 param_10 = _12088 + vec2(3.5, 10.5);\n        vec2 param_11 = _12088 + vec2(4.5, 10.5);\n        vec2 param_12 = _12088 + vec2(5.5, 10.5);\n        vec2 param_13 = _12088 + vec2(6.5, 10.5);\n        vec2 param_14 = _12088 + vec2(7.5, 10.5);\n        vec2 param_15 = _12088 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _11919)) + (fa_gi_fetch(param_9).xyz * _11923)) + (fa_gi_fetch(param_10).xyz * _11927)) + (fa_gi_fetch(param_11).xyz * _11934)) + (fa_gi_fetch(param_12).xyz * _11941)) + (fa_gi_fetch(param_13).xyz * _11950)) + (fa_gi_fetch(param_14).xyz * _11957)) + (fa_gi_fetch(param_15).xyz * _11970)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_11870 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _12319;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _12319 = _11823.x;\n    }\n    else\n    {\n        _12319 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_11818.w * _12319);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _12340 = fa_mesh_fs_params[70].x > 0.0;\n    bool _12348;\n    if (_12340)\n    {\n        _12348 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _12348 = _12340;\n    }\n    vec4 _12349;\n    if (_12348)\n    {\n        _12349 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _12349 = fa_mesh_fs_params[0];\n    }\n    vec3 _12361 = normalize(_12349.xyz - fa_world_pos);\n    int _12366 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _12371 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _12371) && (k < 8); k++)\n    {\n        int param = _12366 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _12361;\n        vec3 _12396 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12401 = param_3 * left;\n        acc += (_12396 * _12401);\n        left -= _12401;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _12430 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _12430;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _12471 = vec4(fa_world_pos, 1.0);\n        vec2 _12490 = vec2(dot(fa_mesh_fs_params[26], _12471), dot(fa_mesh_fs_params[27], _12471)) / vec2(max(dot(fa_mesh_fs_params[28], _12471), 9.9999997473787516355514526367188e-05));\n        float _12499;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _12499 = (_12490.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _12499 = 0.5 - (_12490.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_12490.x * 0.5) + 0.5, _12499) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8458;\n    if (fa_lm.z > 0.5)\n    {\n        _8458 = 0.0;\n    }\n    else\n    {\n        _8458 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _8471 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_8458 >= 1.0) && (!_8471))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _8486 = fa_light_texel(param_1);\n    bool _8501;\n    if (_8471)\n    {\n        _8501 = (int(_8486.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _8501 = _8471;\n    }\n    if (_8501)\n    {\n        return 0.0;\n    }\n    bool _8506 = _8458 < 1.0;\n    bool _8512;\n    if (_8506)\n    {\n        _8512 = _8486.w > 0.5;\n    }\n    else\n    {\n        _8512 = _8506;\n    }\n    return _8512 ? _8458 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _8767 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _8773;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _8773 = normalize(_8767);\n    }\n    else\n    {\n        _8773 = normalize(_8767 - world_pos);\n    }\n    vec3 _8788;\n    if (dot(gn, _8773) < 0.0)\n    {\n        _8788 = -gn;\n    }\n    else\n    {\n        _8788 = gn;\n    }\n    return _8788;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1056 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1069 = (c - (ru * hx)) - p;\n        vec3 _1075 = ru * (2.0 * hx);\n        float _1081 = max(dot(_1075, _1075), 9.9999999392252902907785028219223e-09);\n        float _1085 = dot(_1069, _1075);\n        float t = clamp((-_1085) / _1081, 0.0, 1.0);\n        if (_1056)\n        {\n            float _1100 = dot(r, _1075);\n            float _1106 = _1081 - (_1100 * _1100);\n            if (abs(_1106) > (9.9999997473787516355514526367188e-06 * _1081))\n            {\n                t = clamp(((dot(r, _1069) * _1100) - _1085) / _1106, 0.0, 1.0);\n            }\n        }\n        return (p + _1069) + (_1075 * t);\n    }\n    vec3 q = p;\n    float _1138 = dot(r, axis);\n    bool _1146;\n    if (_1056)\n    {\n        _1146 = abs(_1138) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1146 = _1056;\n    }\n    if (_1146)\n    {\n        float _1156 = dot(c - p, axis) / _1138;\n        if (_1156 > 0.0)\n        {\n            q = p + (r * _1156);\n        }\n    }\n    vec3 _1169 = q - c;\n    vec2 xy = vec2(dot(_1169, ru), dot(_1169, uu));\n    if (shape > 0.5)\n    {\n        float _1184 = length(xy);\n        if (_1184 > hx)\n        {\n            xy *= (hx / _1184);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _751 = abs(d);\n    float _753 = _751.x;\n    float _755 = _751.y;\n    bool _756 = _753 >= _755;\n    bool _764;\n    if (_756)\n    {\n        _764 = _753 >= _751.z;\n    }\n    else\n    {\n        _764 = _756;\n    }\n    int _765;\n    if (_764)\n    {\n        _765 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _779;\n        if (_755 >= _751.z)\n        {\n            _779 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _779 = (d.z > 0.0) ? 4 : 5;\n        }\n        _765 = _779;\n    }\n    return _765;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _975 = dot(d, right);\n    float _979 = dot(d, up);\n    float _990;\n    if (((_975 * _975) + (_979 * _979)) > 1.0000000133514319600180897396058e-10)\n    {\n        _990 = atan(_979, _975) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _990 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_990 - floor(_990)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1222 = fa_light_base(param);\n    bool _1226 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1222;\n    vec4 _1230 = fa_light_texel(param_1);\n    int param_2 = _1222 + 1;\n    vec4 _1235 = fa_light_texel(param_2);\n    float _1238 = _1235.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1250 = _1226 && (_1238 > 2.5);\n    fa_light_is_area = _1250;\n    bool _1252 = _1238 < 0.5;\n    vec3 l;\n    if (_1252)\n    {\n        l = normalize(_1230.xyz);\n        if (_1226)\n        {\n            int param_3 = _1222 + 6;\n            vec4 _1266 = fa_light_texel(param_3);\n            if (_1266.z > 0.5)\n            {\n                int param_4 = _1222 + 4;\n                vec4 _1276 = fa_light_texel(param_4);\n                int param_5 = _1222 + 5;\n                vec4 _1281 = fa_light_texel(param_5);\n                vec2 param_6 = _1266.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1276.xyz) * _1276.w, (-dot(world_pos, _1281.xyz)) * _1281.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1311 = _1230.xyz;\n        vec3 _1313 = _1311 - world_pos;\n        vec3 to_light = _1313;\n        float _1316 = length(_1313);\n        float reach = _1316;\n        bool front = true;\n        if (_1250)\n        {\n            int param_8 = _1222 + 7;\n            reach = max(_1316 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1222 + 4;\n            vec4 _1340 = fa_light_texel(param_9);\n            int param_10 = _1222 + 5;\n            vec4 _1345 = fa_light_texel(param_10);\n            int param_11 = _1222 + 6;\n            vec4 _1350 = fa_light_texel(param_11);\n            float _1351 = _1350.w;\n            int param_12 = _1222 + 2;\n            vec3 _1358 = normalize(fa_light_texel(param_12).xyz);\n            bool _1360 = _1351 > 1.5;\n            bool _1368;\n            if (!_1360)\n            {\n                _1368 = dot(_1358, to_light) < 0.0;\n            }\n            else\n            {\n                _1368 = _1360;\n            }\n            front = _1368;\n            vec3 r = vec3(0.0);\n            bool _1375 = fa_mesh_fs_params[70].x > 0.0;\n            bool _1386;\n            if (_1375)\n            {\n                _1386 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n            }\n            else\n            {\n                _1386 = _1375;\n            }\n            vec4 _1387;\n            if (_1386)\n            {\n                _1387 = fa_mesh_fs_params[69];\n            }\n            else\n            {\n                _1387 = fa_mesh_fs_params[0];\n            }\n            vec3 _1400 = _1387.xyz - world_pos;\n            bool _1404 = dot(n, n) > 0.5;\n            bool _1412;\n            if (_1404)\n            {\n                _1412 = dot(_1400, _1400) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1412 = _1404;\n            }\n            if (_1412)\n            {\n                r = reflect(-normalize(_1400), normalize(n));\n            }\n            vec3 param_13 = _1311;\n            vec3 param_14 = _1358;\n            vec3 param_15 = _1340.xyz;\n            vec3 param_16 = _1345.xyz;\n            float param_17 = _1340.w;\n            float param_18 = _1345.w;\n            float param_19 = _1351;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1448 = length(to_light);\n        dist = _1448;\n        l = to_light / vec3(max(_1448, 9.9999997473787516355514526367188e-05));\n        float _1462 = reach / max(_1230.w, 0.001000000047497451305389404296875);\n        float _1468 = clamp(1.0 - (_1462 * _1462), 0.0, 1.0);\n        float _1470;\n        if (front)\n        {\n            _1470 = _1468 * _1468;\n        }\n        else\n        {\n            _1470 = 0.0;\n        }\n        atten = _1470;\n        bool _1481 = _1238 < 2.5;\n        if ((_1238 > 1.5) && _1481)\n        {\n            int param_22 = _1222 + 2;\n            vec4 _1489 = fa_light_texel(param_22);\n            float _1499 = _1489.w;\n            int param_23 = _1222 + 3;\n            vec4 _1504 = fa_light_texel(param_23);\n            float _1505 = _1504.x;\n            float cos_inner = _1505;\n            if (_1505 > 1.5)\n            {\n                cos_inner = mix(_1499, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1499, cos_inner, dot(-l, normalize(_1489.xyz)));\n        }\n        if (_1226 && (_1238 < 1.5))\n        {\n            int param_24 = _1222 + 6;\n            vec4 _1529 = fa_light_texel(param_24);\n            if (_1529.z > 0.5)\n            {\n                vec3 _1537 = -to_light;\n                int param_25 = _1222 + 4;\n                int param_26 = _1222 + 5;\n                vec3 _1551 = fa_light_texel(param_25).xyz;\n                vec3 _1555 = fa_light_texel(param_26).xyz;\n                vec3 _1564 = vec3(dot(_1537, _1551), dot(_1537, _1555), dot(_1537, cross(_1551, _1555)));\n                vec3 param_27 = _1564;\n                int _1568 = fa_cube_face(param_27);\n                int param_28 = _1568;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1595 = vec2(dot(_1564, cross(param_29, param_30)), dot(_1564, param_30)) / vec2(max(dot(_1564, param_29), 9.9999997473787516355514526367188e-05));\n                int _1599 = _1568 / 3;\n                vec2 param_31 = _1529.xy + (vec2(float(_1568 - (_1599 * 3)), float(_1599)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1595.x), 0.5 - (0.5 * _1595.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1222 + 7;\n            vec4 _1629 = fa_light_texel(param_33);\n            if (_1629.z > 0.5)\n            {\n                int param_34 = _1222 + 2;\n                int param_35 = _1222 + 4;\n                int param_36 = _1222 + 5;\n                vec2 param_37 = _1629.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1226 && _1481)\n            {\n                int param_42 = _1222 + 6;\n                vec4 _1676 = fa_light_texel(param_42);\n                int param_43 = _1222 + 7;\n                vec4 _1681 = fa_light_texel(param_43);\n                bool _1684 = _1676.z > 0.5;\n                bool _1691;\n                if (!_1684)\n                {\n                    _1691 = _1681.z > 0.5;\n                }\n                else\n                {\n                    _1691 = _1684;\n                }\n                if (_1691)\n                {\n                    int param_44 = _1222 + 2;\n                    vec4 _1698 = fa_light_texel(param_44);\n                    vec3 _1702 = normalize(_1698.xyz);\n                    int param_45 = _1222 + 4;\n                    vec4 _1707 = fa_light_texel(param_45);\n                    int param_46 = _1222 + 5;\n                    vec4 _1712 = fa_light_texel(param_46);\n                    if (_1684)\n                    {\n                        vec3 _1720 = -to_light;\n                        float _1727 = _1698.w;\n                        float _1743 = 0.5 / max(dot(_1720, _1702) * (sqrt(max(1.0 - (_1727 * _1727), 0.0)) / max(_1727, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1676.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1720, _1707.xyz) * _1743), 0.5 - (dot(_1720, _1712.xyz) * _1743));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1681.z > 0.5)\n                    {\n                        vec2 param_49 = _1681.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1702;\n                        vec3 param_52 = _1707.xyz;\n                        vec3 param_53 = _1712.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _13898 = _1235.xyz * atten;\n    if (_1226)\n    {\n        _13898 *= fa_light_tint;\n    }\n    int _1812;\n    if (_1252)\n    {\n        _1812 = 0;\n    }\n    else\n    {\n        _1812 = ((_1238 > 1.5) && (_1238 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _13898, atten, 1.0, dist, _1812);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2556;\n    if (i == 0)\n    {\n        _2556 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2574;\n        if (i == 1)\n        {\n            _2574 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2582;\n            if (i == 2)\n            {\n                _2582 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2582 = fa_shadows[24].w;\n            }\n            _2574 = _2582;\n        }\n        _2556 = _2574;\n    }\n    return _2556;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3025 = fa_vsm_texel(param);\n    int _3028 = entry & 3;\n    float _3031;\n    if (_3028 == 0)\n    {\n        _3031 = _3025.x;\n    }\n    else\n    {\n        float _3039;\n        if (_3028 == 1)\n        {\n            _3039 = _3025.y;\n        }\n        else\n        {\n            float _3047;\n            if (_3028 == 2)\n            {\n                _3047 = _3025.z;\n            }\n            else\n            {\n                _3047 = _3025.w;\n            }\n            _3039 = _3047;\n        }\n        _3031 = _3039;\n    }\n    return _3031;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3074 = 0.125 * exp2(float(level));\n    float _3080 = exp2(float(got - level));\n    float _3103 = _3074 * _3080;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3074)) + vec2(0.5))) / vec2(_3080)) * _3103), _3103, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3122 = 0.125 * exp2(float(level));\n    vec2 _3131 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3122));\n    float _3133 = _3131.x;\n    bool _3134 = _3133 < 0.0;\n    bool _3141;\n    if (!_3134)\n    {\n        _3141 = _3131.y < 0.0;\n    }\n    else\n    {\n        _3141 = _3134;\n    }\n    bool _3148;\n    if (!_3141)\n    {\n        _3148 = _3133 >= 64.0;\n    }\n    else\n    {\n        _3148 = _3141;\n    }\n    bool _3155;\n    if (!_3148)\n    {\n        _3155 = _3131.y >= 64.0;\n    }\n    else\n    {\n        _3155 = _3148;\n    }\n    if (_3155)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3171 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3131)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3171.y * 64) + _3171.x;\n    float _3183 = fa_vsm_entry(param, param_1);\n    if (_3183 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3195 = (int(_3183 + 0.5) >> 14) & 15;\n    if (_3195 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3195;\n        vec2 param_4 = _3131;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3183);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3131 * _3122), _3122, _3183);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3232 = int(found.w + 0.5);\n    int _3240 = (_3232 & 16383) - 1;\n    int _3246 = int(fa_shadows[44].w + 0.5);\n    float _3250 = found.z * 0.0078125;\n    float _3255;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3255 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3255 = found.z * 0.01171875;\n    }\n    float _3268 = _3255 * b.z;\n    int _3294 = _3240 / _3246;\n    vec2 _3305 = vec2(float(_3240 - (_3294 * _3246)), float(_3294)) * 136.0;\n    uv = ((_3305 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3268)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3305 + vec2(0.5)) / fa_shadows[46].xy, (_3305 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3339 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3344;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3344 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3344 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3268)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3344 * (1.0 + (0.5 * b.w))) / _3339), _3250, _3339, ((_3250 * min(b.w, 3.0)) * 0.5) / _3339);\n    fa_vsm_fresh = float(_3232 >> 18);\n    return (_3232 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2872 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2877 = clamp(dot(n, l), 0.0, 1.0);\n    float _2883 = sqrt(1.0 - (_2877 * _2877));\n    float _2891 = min(_2883 / max(_2877, 0.20000000298023223876953125), 4.0);\n    float _2896;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2896 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2896 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2921 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2896 * _2883)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2921.xy;\n    z = vec4(0.0);\n    float _2929 = _2921.x;\n    bool _2932 = _2929 < rect.x;\n    bool _2941;\n    if (!_2932)\n    {\n        _2941 = _2929 > rect.z;\n    }\n    else\n    {\n        _2941 = _2932;\n    }\n    bool _2950;\n    if (!_2941)\n    {\n        _2950 = _2921.y < rect.y;\n    }\n    else\n    {\n        _2950 = _2941;\n    }\n    bool _2959;\n    if (!_2950)\n    {\n        _2959 = _2921.y > rect.w;\n    }\n    else\n    {\n        _2959 = _2950;\n    }\n    bool _2966;\n    if (!_2959)\n    {\n        _2966 = _2921.z > 1.0;\n    }\n    else\n    {\n        _2966 = _2959;\n    }\n    if (_2966)\n    {\n        return false;\n    }\n    float _2975;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2975 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2975 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2921.z - ((_2975 * (1.0 + (0.5 * _2891))) / _2872), fa_shadows[ci * 1 + 20].x, _2872, ((fa_shadows[ci * 1 + 20].x * min(_2891, 3.0)) * 0.5) / _2872);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2615 = fa_shadow_depth(param, param_1);\n    float _2619;\n    if (conv.x < 0.5)\n    {\n        _2619 = _2615;\n    }\n    else\n    {\n        _2619 = (conv.y * conv.z) / (conv.z - (_2615 * (conv.z - conv.y)));\n    }\n    return _2619;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2517;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[70].x)\n    {\n        _2517 = fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _2517 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2517, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2665 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2671 = vec2(cos(_2665), sin(_2665));\n    vec2 dir = _2671;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2680;\n        if (k < 0.0)\n        {\n            _2680 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2680 = k;\n        }\n        float _2703 = clamp((_2680 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2721 = sqrt((float(i) + 0.5) * 0.0625) * _2703;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2721));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2735 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2735 < (zr - (_2721 * plane)))\n            {\n                sum += _2735;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2763 = sum / cnt;\n        float _2773;\n        if (k < 0.0)\n        {\n            _2773 = (-k) / max(_2763, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2773 = k;\n        }\n        fa_shadow_want = ((max(zr - _2763, 0.0) * unit) * _2773) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2671;\n    }\n    float lit = 0.0;\n    int _2807 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2807; i_1++)\n    {\n        float _2826 = sqrt((float(i_1) + 0.5) / float(_2807)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2826));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2826 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2807);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4328 = int(fa_shadows[25].x + 0.5);\n    if (_4328 < 1)\n    {\n        return 1.0;\n    }\n    bool _4337 = fa_shadows[29].y > 0.5;\n    float _4347 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4350;\n    if (_4337)\n    {\n        _4350 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4328 - 1;\n        _4350 = fa_shadow_split_at(param);\n    }\n    if (_4347 > _4350)\n    {\n        return 1.0;\n    }\n    int _4372 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4337)\n    {\n        int _4389 = int(fa_shadows[45].w + 0.5);\n        float _4404 = log2(max(((fa_shadows[45].x * _4347) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4409 = clamp(int(floor(_4404)), 0, _4389);\n        own = _4409;\n        if (((fa_shadows[25].y > 0.0) && (_4404 > 0.0)) && (_4409 < _4389))\n        {\n            t = clamp((fract(_4404) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4434 = (_4372 == 2) && (own < _4389);\n        wide = _4434;\n        int _4436;\n        if (_4434)\n        {\n            _4436 = min((own + 2), _4389);\n        }\n        else\n        {\n            _4436 = own;\n        }\n        m = _4436;\n        end = _4389 + 1;\n        tries = _4389 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4452 = _4328 > 1;\n        bool _4459;\n        if (_4452)\n        {\n            _4459 = _4347 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4459 = _4452;\n        }\n        if (_4459)\n        {\n            m = 1;\n        }\n        bool _4463 = _4328 > 2;\n        bool _4470;\n        if (_4463)\n        {\n            _4470 = _4347 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4470 = _4463;\n        }\n        if (_4470)\n        {\n            m = 2;\n        }\n        bool _4474 = _4328 > 3;\n        bool _4481;\n        if (_4474)\n        {\n            _4481 = _4347 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4481 = _4474;\n        }\n        if (_4481)\n        {\n            m = 3;\n        }\n        int _4485 = min(_4328, 4);\n        end = _4485;\n        tries = _4485;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4337)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4521 = clamp(dot(n, l), 0.0, 1.0);\n        float _4527 = sqrt(1.0 - (_4521 * _4521));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4527, min(_4527 / max(_4521, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4620;\n    int _4691;\n    float _4719;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4337)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4574 = fa_vsm_page_at(param_1, param_2);\n            float _4576 = _4574.w;\n            bool _4577 = _4576 >= 0.0;\n            has = _4577;\n            none = (_4576 > (-1.5)) && (!_4577);\n            if (_4577)\n            {\n                vec4 param_3 = _4574;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4597 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4597;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4613 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4613;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4620 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4620 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4372;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4620;\n            float _4662 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4662;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4691 = end;\n            }\n            else\n            {\n                _4691 = m + 1;\n            }\n            m = _4691;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4337)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4719 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4719 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4738 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4719, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4347 - (fa_shadow_split_at(param_29) - _4738)) / _4738, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4337)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4337)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4787 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4347 - (fa_shadows[24].x - _4787)) / _4787, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4808;\n        if ((found + 1) < _4328)\n        {\n            _4808 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4808 = 1.0;\n        }\n        s = mix(s, _4808, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4980 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4986;\n    if (_4980)\n    {\n        _4986 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4986 = _4980;\n    }\n    if (_4986)\n    {\n        float _5000 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5008 = vec4(fa_world_pos, 1.0);\n        float _5014 = dot(fa_mesh_fs_params[28], _5008);\n        if (_5014 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5033 = vec2(dot(fa_mesh_fs_params[26], _5008), dot(fa_mesh_fs_params[27], _5008)) / vec2(_5014);\n            float _5038 = (_5033.x * 0.5) + 0.5;\n            float _5042;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5042 = (_5033.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5042 = 0.5 - (_5033.y * 0.5);\n            }\n            bool _5058 = _5038 >= 0.0;\n            bool _5064;\n            if (_5058)\n            {\n                _5064 = _5038 < 1.0;\n            }\n            else\n            {\n                _5064 = _5058;\n            }\n            bool _5070;\n            if (_5064)\n            {\n                _5070 = _5042 >= 0.0;\n            }\n            else\n            {\n                _5070 = _5064;\n            }\n            bool _5076;\n            if (_5070)\n            {\n                _5076 = _5042 < 1.0;\n            }\n            else\n            {\n                _5076 = _5070;\n            }\n            if (_5076)\n            {\n                vec4 _5101 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5038, _5042) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _5104 = _5101.w > 0.5;\n                bool _5120;\n                if (_5104)\n                {\n                    _5120 = abs(_5000 - _5101.x) <= (((0.00200000009499490261077880859375 * _5000) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5120 = _5104;\n                }\n                if (_5120)\n                {\n                    rt_hit = true;\n                    rt_vis = _5101.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5127 = !rt_hit;\n    bool _5134;\n    if (!_5127)\n    {\n        _5134 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5134 = _5127;\n    }\n    if (_5134)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _5143 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5143;\n    }\n    if (rt_hit)\n    {\n        float _5150;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _5150 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5150 = rt_vis;\n        }\n        return _5150;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _5173 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _5176 = _5173.w > 0.5;\n    bool _5186;\n    if (_5176)\n    {\n        _5186 = abs(d - _5173.x) <= tol;\n    }\n    else\n    {\n        _5186 = _5176;\n    }\n    if (_5186)\n    {\n        best = min(best, mod(floor(_5173.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3403 = int(face.y + 0.5);\n    int _3414 = 32 >> _3403;\n    int _3417 = 32 >> ((want < _3403) ? _3403 : want);\n    int n = _3417;\n    vec2 _3429 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3441 = ivec2(clamp(floor(_3429 * float(_3417)), vec2(0.0), vec2(float(_3417 - 1))));\n    ivec2 page = _3441;\n    int _3459 = (((((_3414 * _3414) - (_3417 * _3417)) * 4) / 3) + (_3441.y * _3417)) + _3441.x;\n    int param = int(face.x + 0.5) + (_3459 >> 2);\n    vec4 _3469 = fa_light_texel(param);\n    int _3472 = _3459 & 3;\n    float _3476;\n    if (_3472 == 0)\n    {\n        _3476 = _3469.x;\n    }\n    else\n    {\n        float _3484;\n        if (_3472 == 1)\n        {\n            _3484 = _3469.y;\n        }\n        else\n        {\n            float _3492;\n            if (_3472 == 2)\n            {\n                _3492 = _3469.z;\n            }\n            else\n            {\n                _3492 = _3469.w;\n            }\n            _3484 = _3492;\n        }\n        _3476 = _3484;\n    }\n    if (_3476 < 0.5)\n    {\n        return -1;\n    }\n    int _3511 = int(_3476 + 0.5);\n    int _3515 = (_3511 >> 14) & 15;\n    int _3517 = 32 >> _3515;\n    n = _3517;\n    float _3520 = float(_3517);\n    page = ivec2(clamp(floor(_3429 * _3520), vec2(0.0), vec2(float(_3517 - 1))));\n    int _3532 = (_3511 & 16383) - 1;\n    int _3537 = int(fa_shadows[44].w + 0.5);\n    float _3548 = ((2.0 * face.z) * q.z) / (_3520 * 128.0);\n    float _3553;\n    if (biases.y > 0.0)\n    {\n        _3553 = biases.y;\n    }\n    else\n    {\n        _3553 = 1.5 * _3548;\n    }\n    vec3 _3567 = q + (dq * _3553);\n    float _3575 = _3567.z;\n    int _3595 = _3532 / _3537;\n    vec2 _3605 = vec2(float(_3532 - (_3595 * _3537)), float(_3595)) * 136.0;\n    uv = ((_3605 + vec2(4.0)) + clamp(((((_3567.xy / vec2((2.0 * face.z) * max(_3575, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3605 + vec2(0.5)) / fa_shadows[46].xy, (_3605 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3635;\n    if (biases.x > 0.0)\n    {\n        _3635 = biases.x;\n    }\n    else\n    {\n        _3635 = 1.5 * _3548;\n    }\n    z = vec4(_3575 - (_3635 * (1.0 + (0.5 * biases.z))), _3548, (_3548 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3511 >> 18);\n    return _3515;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3669 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3676;\n    if (!_3669)\n    {\n        _3676 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3676 = _3669;\n    }\n    if (_3676)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3689 = fa_light_texel(param);\n    float _3690 = _3689.x;\n    if (_3690 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3699 = int(_3690 + 0.5);\n    int param_1 = _3699;\n    vec4 _3703 = fa_light_texel(param_1);\n    int param_2 = _3699 + 1;\n    vec4 _3708 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3711 = _3703.y;\n    if (_3711 > 0.0)\n    {\n        float _3728 = 1.0 - smoothstep(0.75 * _3711, _3711, length(world - fa_shadows[27].xyz));\n        fade = _3728;\n        if (_3728 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3736 = _3703.x;\n    bool _3737 = _3736 > 2.5;\n    int face = 0;\n    bool _3741 = _3736 > 3.5;\n    bool _3753;\n    if (!_3741)\n    {\n        bool _3746 = !_3737;\n        bool _3752;\n        if (_3746)\n        {\n            _3752 = _3736 > 1.5;\n        }\n        else\n        {\n            _3752 = _3746;\n        }\n        _3753 = _3752;\n    }\n    else\n    {\n        _3753 = _3741;\n    }\n    if (_3753)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3767 = clamp(dot(n, l), 0.0, 1.0);\n    float _3773 = sqrt(1.0 - (_3767 * _3767));\n    int _3778 = int(_3703.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3737)\n    {\n        int param_4 = _3699 + 2;\n        vec4 _3797 = fa_light_texel(param_4);\n        int param_5 = (_3699 + 3) + face;\n        vec4 _3804 = fa_light_texel(param_5);\n        if (_3804.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3815 = world - lpos;\n        vec3 axis;\n        if (_3741)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3815;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3773;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3699 + 4;\n            vec3 _3845 = fa_light_texel(param_12).xyz;\n            int param_13 = _3699 + 5;\n            vec3 _3851 = fa_light_texel(param_13).xyz;\n            int param_14 = _3699 + 6;\n            vec3 _3857 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3815, _3845), dot(_3815, _3851), dot(_3815, _3857));\n            vec3 _3877 = vec3(dot(n, _3845), dot(n, _3851), dot(n, _3857));\n            axis = _3877;\n            dq = _3877 * _3773;\n        }\n        planes = _3797.xy;\n        bool _3887 = q.z < _3797.x;\n        bool _3896;\n        if (!_3887)\n        {\n            _3896 = q.z > planes.y;\n        }\n        else\n        {\n            _3896 = _3887;\n        }\n        bool _3909;\n        if (!_3896)\n        {\n            _3909 = abs(q.x) > (_3797.w * q.z);\n        }\n        else\n        {\n            _3909 = _3896;\n        }\n        bool _3922;\n        if (!_3909)\n        {\n            _3922 = abs(q.y) > (_3797.w * q.z);\n        }\n        else\n        {\n            _3922 = _3909;\n        }\n        if (_3922)\n        {\n            return 1.0;\n        }\n        float _3929 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3708.xy, min(sqrt(1.0 - (_3929 * _3929)) / max(abs(dot(n, _3815)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3804.xy, _3797.w, 0.0);\n        int _4002 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3797.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3708.z)), int(_3804.z + 0.5), 5);\n        own = _4002;\n        bool _4007 = (_3778 == 2) && (_4002 < 5);\n        wide = _4007;\n        tries = _4007 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4016 = (_3699 + 2) + (face * 6);\n        int param_15 = _4016;\n        int param_16 = _4016 + 1;\n        int param_17 = _4016 + 3;\n        vec4 _4030 = fa_light_texel(param_17);\n        int param_18 = _4016 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4016 + 5;\n        vec4 _4039 = fa_light_texel(param_19);\n        float _4051 = _4039.x * max(dot(_4030, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4068 = clamp(dot(n, _4030.xyz), -1.0, 1.0);\n        float _4087 = min(sqrt(1.0 - (_4068 * _4068)) / max(abs(dot(n, world - lpos)) / max(dot(_4030, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4090 = _3708.y;\n        float _4092;\n        if (_4090 > 0.0)\n        {\n            _4092 = _4090;\n        }\n        else\n        {\n            _4092 = 1.5 * _4051;\n        }\n        vec4 _4112 = vec4(world + (n * (_4092 * _3773)), 1.0);\n        float _4116 = dot(_4030, _4112);\n        if (_4116 < _4039.y)\n        {\n            return 1.0;\n        }\n        vec2 _4133 = vec2(dot(fa_light_texel(param_15), _4112), dot(fa_light_texel(param_16), _4112)) / vec2(_4116);\n        uv = _4133;\n        bool _4138 = _4133.x < rect.x;\n        bool _4147;\n        if (!_4138)\n        {\n            _4147 = uv.x > rect.z;\n        }\n        else\n        {\n            _4147 = _4138;\n        }\n        bool _4156;\n        if (!_4147)\n        {\n            _4156 = uv.y < rect.y;\n        }\n        else\n        {\n            _4156 = _4147;\n        }\n        bool _4165;\n        if (!_4156)\n        {\n            _4165 = uv.y > rect.w;\n        }\n        else\n        {\n            _4165 = _4156;\n        }\n        if (_4165)\n        {\n            return 1.0;\n        }\n        float _4171 = _3708.x;\n        float _4173;\n        if (_4171 > 0.0)\n        {\n            _4173 = _4171;\n        }\n        else\n        {\n            _4173 = 1.5 * _4051;\n        }\n        z = vec4(_4116 - (_4173 * (1.0 + (0.5 * _4087))), _4051, (_4051 * min(_4087, 3.0)) * 0.5, 0.0);\n        planes = _4039.yz;\n    }\n    float s = -1.0;\n    int _4213;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4245;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3737)\n        {\n            if (wide)\n            {\n                _4213 = min((own + 2), 5);\n            }\n            else\n            {\n                _4213 = own;\n            }\n            int param_20 = _4213;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4234 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4234;\n            if (_4234 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4245 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4245 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3778;\n        float param_37 = _3703.w;\n        float param_38 = _4245;\n        float _4288 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4288 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4288;\n        if (_3737)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4308;\n    if (s < 0.0)\n    {\n        _4308 = 1.0;\n    }\n    else\n    {\n        _4308 = mix(1.0, s, fade);\n    }\n    return _4308;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5206 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5212;\n    if (_5206)\n    {\n        _5212 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5212 = _5206;\n    }\n    bool _5218;\n    if (_5212)\n    {\n        _5218 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5218 = _5212;\n    }\n    if (_5218)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5230 = fa_light_texel(param);\n        float _5231 = _5230.z;\n        if (_5231 > 0.5)\n        {\n            traced = true;\n            float _5244 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5250 = ((0.00200000009499490261077880859375 * _5244) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5256 = vec4(world, 1.0);\n            float _5261 = dot(fa_mesh_fs_params[28], _5256);\n            if (_5261 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5278 = vec2(dot(fa_mesh_fs_params[26], _5256), dot(fa_mesh_fs_params[27], _5256)) / vec2(_5261);\n                float _5283 = (_5278.x * 0.5) + 0.5;\n                float _5287;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5287 = (_5278.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5287 = 0.5 - (_5278.y * 0.5);\n                }\n                bool _5303 = _5283 >= 0.0;\n                bool _5309;\n                if (_5303)\n                {\n                    _5309 = _5283 < 1.0;\n                }\n                else\n                {\n                    _5309 = _5303;\n                }\n                bool _5315;\n                if (_5309)\n                {\n                    _5315 = _5287 >= 0.0;\n                }\n                else\n                {\n                    _5315 = _5309;\n                }\n                bool _5321;\n                if (_5315)\n                {\n                    _5321 = _5287 < 1.0;\n                }\n                else\n                {\n                    _5321 = _5315;\n                }\n                if (_5321)\n                {\n                    ivec2 _5328 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5339 = clamp(ivec2(vec2(_5283, _5287) * fa_mesh_fs_params[24].zw), ivec2(0), _5328 - ivec2(1));\n                    float _5343;\n                    if (_5231 < 1.5)\n                    {\n                        _5343 = 1.0;\n                    }\n                    else\n                    {\n                        _5343 = (_5231 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5358 = texelFetch(fa_screen_tex_fa_shadow_smp, _5339, 0);\n                    bool _5361 = _5358.w > 0.5;\n                    bool _5371;\n                    if (_5361)\n                    {\n                        _5371 = abs(_5244 - _5358.x) <= _5250;\n                    }\n                    else\n                    {\n                        _5371 = _5361;\n                    }\n                    if (_5371)\n                    {\n                        best = mod(floor(_5358.z / _5343), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5339 + ivec2(-1);\n                        ivec2 param_2 = _5328;\n                        float param_3 = _5244;\n                        float param_4 = _5250;\n                        float param_5 = _5343;\n                        float param_6 = best;\n                        float _5396 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5396;\n                        ivec2 param_7 = _5339 + ivec2(0, -1);\n                        ivec2 param_8 = _5328;\n                        float param_9 = _5244;\n                        float param_10 = _5250;\n                        float param_11 = _5343;\n                        float param_12 = _5396;\n                        float _5411 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5411;\n                        ivec2 param_13 = _5339 + ivec2(1, -1);\n                        ivec2 param_14 = _5328;\n                        float param_15 = _5244;\n                        float param_16 = _5250;\n                        float param_17 = _5343;\n                        float param_18 = _5411;\n                        float _5426 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5426;\n                        ivec2 param_19 = _5339 + ivec2(-1, 0);\n                        ivec2 param_20 = _5328;\n                        float param_21 = _5244;\n                        float param_22 = _5250;\n                        float param_23 = _5343;\n                        float param_24 = _5426;\n                        float _5441 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5441;\n                        ivec2 param_25 = _5339 + ivec2(1, 0);\n                        ivec2 param_26 = _5328;\n                        float param_27 = _5244;\n                        float param_28 = _5250;\n                        float param_29 = _5343;\n                        float param_30 = _5441;\n                        float _5456 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5456;\n                        ivec2 param_31 = _5339 + ivec2(-1, 1);\n                        ivec2 param_32 = _5328;\n                        float param_33 = _5244;\n                        float param_34 = _5250;\n                        float param_35 = _5343;\n                        float param_36 = _5456;\n                        float _5471 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5471;\n                        ivec2 param_37 = _5339 + ivec2(0, 1);\n                        ivec2 param_38 = _5328;\n                        float param_39 = _5244;\n                        float param_40 = _5250;\n                        float param_41 = _5343;\n                        float param_42 = _5471;\n                        float _5486 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5486;\n                        ivec2 param_43 = _5339 + ivec2(1);\n                        ivec2 param_44 = _5328;\n                        float param_45 = _5244;\n                        float param_46 = _5250;\n                        float param_47 = _5343;\n                        float param_48 = _5486;\n                        float _5501 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5501;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5504 = !traced;\n    bool _5511;\n    if (!_5504)\n    {\n        _5511 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5511 = _5504;\n    }\n    if (_5511)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5524 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5524;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7656 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7663;\n    if (!_7656)\n    {\n        _7663 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7663 = _7656;\n    }\n    if (_7663)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7676 = fa_light_texel(param);\n    float _7677 = _7676.y;\n    float len = _7677;\n    if (_7677 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7687 = fa_mesh_fs_params[70].x > 0.0;\n    bool _7695;\n    if (_7687)\n    {\n        _7695 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _7695 = _7687;\n    }\n    vec4 _7696;\n    if (_7695)\n    {\n        _7696 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _7696 = fa_mesh_fs_params[0];\n    }\n    float _7707 = length(world - _7696.xyz);\n    float _7716 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7707);\n    if (_7716 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7722 = len;\n    float _7725 = min(_7722, 0.89999997615814208984375 * dist);\n    len = _7725;\n    float _7730 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7707);\n    float _7735 = _7730 + (0.5 * _7725);\n    vec3 _7741 = world + (gn * _7730);\n    float _7743 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7804;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7758 = (float(k) + _7743) * 0.083333335816860198974609375;\n        vec3 _7766 = _7741 + (l * (_7758 * len));\n        vec4 _7772 = vec4(_7766, 1.0);\n        float _7777 = dot(fa_mesh_fs_params[28], _7772);\n        if (_7777 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7795 = vec2(dot(fa_mesh_fs_params[26], _7772), dot(fa_mesh_fs_params[27], _7772)) / vec2(_7777);\n        float _7799 = _7795.x * 0.5;\n        float _7800 = _7799 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7804 = (_7795.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7804 = 0.5 - (_7795.y * 0.5);\n        }\n        bool _7820 = _7800 < 0.0;\n        bool _7827;\n        if (!_7820)\n        {\n            _7827 = _7800 >= 1.0;\n        }\n        else\n        {\n            _7827 = _7820;\n        }\n        bool _7834;\n        if (!_7827)\n        {\n            _7834 = _7804 < 0.0;\n        }\n        else\n        {\n            _7834 = _7827;\n        }\n        bool _7841;\n        if (!_7834)\n        {\n            _7841 = _7804 >= 1.0;\n        }\n        else\n        {\n            _7841 = _7834;\n        }\n        if (_7841)\n        {\n            break;\n        }\n        vec4 _7865 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7800, _7804) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7865.w < 0.5)\n        {\n            continue;\n        }\n        float _7883 = (dot(fa_mesh_fs_params[29].xyz, _7766) + fa_mesh_fs_params[29].w) - _7865.x;\n        if ((_7883 > _7730) && (_7883 < _7735))\n        {\n            occ = max(occ, (1.0 - (_7758 * _7758)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7800, 0.5 - _7799), min(_7804, 1.0 - _7804))));\n        }\n    }\n    return 1.0 - (occ * _7716);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8579 = fa_baked_keep(param);\n    if (_8579 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _8605 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _13981 = _8605.color;\n    float _13982 = _8605.attenuation;\n    float _13983 = _8605.shadow;\n    bool _8609 = shadow_always || fa_light_is_area;\n    bool _8616;\n    if (!_8609)\n    {\n        _8616 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _8616 = _8609;\n    }\n    bool _8625;\n    if (!_8616)\n    {\n        _8625 = dot(seen, _8605.direction) > 0.0;\n    }\n    else\n    {\n        _8625 = _8616;\n    }\n    bool _8634;\n    if (!_8625)\n    {\n        _8634 = dot(coat, _8605.direction) > 0.0;\n    }\n    else\n    {\n        _8634 = _8625;\n    }\n    bool _8641;\n    if (_8634)\n    {\n        _8641 = _8605.type == 0;\n    }\n    else\n    {\n        _8641 = _8634;\n    }\n    if (_8641 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _8605.direction;\n        float _8652 = fa_shadow_factor(param_5, param_6);\n        _13983 = _8652;\n        _13981 *= _8652;\n    }\n    else\n    {\n        bool _8667;\n        if (_8634)\n        {\n            _8667 = _8605.type != 0;\n        }\n        else\n        {\n            _8667 = _8634;\n        }\n        bool _8673;\n        if (_8667)\n        {\n            _8673 = _13982 > 0.0;\n        }\n        else\n        {\n            _8673 = _8667;\n        }\n        if (_8673)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _8605.direction;\n            float _8692 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _13983 = _8692;\n            _13981 *= _8692;\n        }\n    }\n    bool _8706;\n    if (_8634)\n    {\n        _8706 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _8706 = _8634;\n    }\n    bool _8712;\n    if (_8706)\n    {\n        _8712 = _13982 > 0.0;\n    }\n    else\n    {\n        _8712 = _8706;\n    }\n    if (_8712)\n    {\n        float _8719;\n        if (_8605.type == 0)\n        {\n            _8719 = 1000000000.0;\n        }\n        else\n        {\n            _8719 = _8605._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _8605.direction;\n        float param_18 = _8719;\n        float _8737 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _13983 *= _8737;\n        _13981 *= _8737;\n    }\n    float _8750 = _13982;\n    float _8751 = _8750 * _8579;\n    _13982 = _8751;\n    vec3 _8755 = _13981;\n    vec3 _8756 = _8755 * _8579;\n    _13981 = _8756;\n    return LightSample(_8605.direction, _8756, _8751, _13983, _8605._distance, _8605.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _8827 = v - (n * dot(v, n));\n    vec3 t = _8827;\n    float _8831 = dot(_8827, _8827);\n    float l2 = _8831;\n    if (_8831 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _8841;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8841 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8841 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _8841;\n        l2 = dot(_8841, _8841);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9228;\n    if ((j == 0) || (j == 7))\n    {\n        _9228 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9238;\n        if ((j == 3) || (j == 4))\n        {\n            _9238 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9238 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9228 = _9238;\n    }\n    float _9259;\n    if ((j == 1) || (j == 2))\n    {\n        _9259 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9268;\n        if ((j == 5) || (j == 6))\n        {\n            _9268 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9268 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9259 = _9268;\n    }\n    return (pc + (ex * _9228)) + (ey * _9259);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _8876 = dot(a, a);\n    float _8880 = dot(b, b);\n    if ((_8876 < 1.0000000195414813782625560981111e-24) || (_8880 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8894 = a * inversesqrt(_8876);\n    vec3 _8899 = b * inversesqrt(_8880);\n    float _8903 = dot(_8894, _8899);\n    float _8906 = abs(_8903);\n    float g = (((((((((((0.0416471660137176513671875 * _8906) - 0.1924748718738555908203125) * _8906) + 0.4179156124591827392578125) * _8906) - 0.616057217121124267578125) * _8906) + 0.777722418308258056640625) * _8906) - 0.999542415142059326171875) * _8906) + 1.570791721343994140625;\n    if (_8903 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_8903 * _8903), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8894, _8899) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _8963 = a.z > 0.0;\n    bool _8967 = b.z > 0.0;\n    if (_8963 && _8967)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8963 != _8967)\n        {\n            vec3 _9002 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9002.z = 0.0;\n            if (_8963)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _9002;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9002;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _9002;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9002;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9051 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9077 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9103 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9129 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9051;\n    vec3 param_1 = _9077;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9077;\n    vec3 param_7 = _9103;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9103;\n    vec3 param_13 = _9129;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9129;\n    vec3 param_19 = _9051;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9297 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9315;\n    for (int k = 0; k < (2 * _9297); k++)\n    {\n        bool _9312 = k >= _9297;\n        if (_9312)\n        {\n            _9315 = k - _9297;\n        }\n        else\n        {\n            _9315 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9297 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9361 = 2 * _9315;\n            int param_4 = _9361 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9361 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9361 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9398 = bvec4(_9312);\n        vec4 param_16 = vec4(_9398.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9398.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9398.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9398.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9409 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9312)\n        {\n            vec2 _14307 = sum;\n            _14307.y = _14307.y + _9409;\n            sum = _14307;\n        }\n        else\n        {\n            vec2 _14310 = sum;\n            _14310.x = _14310.x + _9409;\n            sum = _14310;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9433 = fa_light_base(param);\n    int param_1 = _9433;\n    int param_2 = _9433 + 1;\n    int param_3 = _9433 + 2;\n    int param_4 = _9433 + 4;\n    vec4 _9455 = fa_light_texel(param_4);\n    int param_5 = _9433 + 5;\n    vec4 _9460 = fa_light_texel(param_5);\n    int param_6 = _9433 + 6;\n    vec4 _9465 = fa_light_texel(param_6);\n    float _9466 = _9465.w;\n    vec3 _9471 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9473 = _9466 < 1.5;\n    bool _9480;\n    if (_9473)\n    {\n        _9480 = dot(normalize(fa_light_texel(param_3).xyz), _9471) >= 0.0;\n    }\n    else\n    {\n        _9480 = _9473;\n    }\n    if (_9480)\n    {\n        return vec3(0.0);\n    }\n    bool _9489 = (_9466 > 0.5) && _9473;\n    float _9493 = _9489 ? 1.0539000034332275390625 : 1.0;\n    vec3 _9496 = _9455.xyz;\n    float _9498 = _9455.w;\n    vec3 _9504 = _9460.xyz;\n    float _9506 = _9460.w;\n    vec3 up = _9504 * (_9506 * _9493);\n    float _9512;\n    if (_9489)\n    {\n        _9512 = (3.1415927410125732421875 * _9498) * _9498;\n    }\n    else\n    {\n        _9512 = (4.0 * _9498) * _9506;\n    }\n    if (_9466 > 1.5)\n    {\n        vec3 _9538 = cross(_9496, -_9471);\n        vec3 perp = _9538;\n        float _9542 = dot(_9538, _9538);\n        vec3 _9545;\n        if (_9542 > 1.0000000133514319600180897396058e-10)\n        {\n            _9545 = perp * inversesqrt(_9542);\n        }\n        else\n        {\n            _9545 = _9504;\n        }\n        perp = _9545;\n        up = _9545 * _9506;\n    }\n    float _9566 = max(_9512, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _9576 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _9576;\n    vec3 param_10 = n;\n    vec3 param_11 = _9471;\n    vec3 param_12 = _9576;\n    vec3 param_13 = n;\n    vec3 param_14 = _9496 * (_9498 * _9493);\n    vec3 param_15 = _9576;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _9607 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _9607;\n    vec2 param_21 = _9607 + vec2(64.0, 0.0);\n    vec4 _9617 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9466;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _9629 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9629.x) + (((f0 * _9617.x) + ((vec3(f90) - f0) * _9617.y)) * _9629.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9471, _9471)) + _9566) / _9566) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7267 = 1.0 / alpha;\n    return ((2.0 + _7267) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7267)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7302 = max(dot(L.nc, l), 0.0);\n    float _7308 = max(dot(L.nc, h), 0.0);\n    float _7317 = ((_7308 * _7308) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7317) * _7317)) * (0.5 / max(mix((2.0 * _7302) * L.coat_ndv, _7302 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7302)) * _7302;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _9666;\n    if (L.sheen_on)\n    {\n        _9666 = L.sheen_scale;\n    }\n    else\n    {\n        _9666 = 1.0;\n    }\n    vec3 result = base * (L.keep * _9666);\n    vec3 _9679 = normalize(l + v);\n    int param = li;\n    vec3 _9690 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9699 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9679), 0.0);\n        float param_3 = _9699;\n        float param_4 = ndv;\n        result += ((L.sheen * _9690) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9699)) * _9699) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _9679;\n        float param_8 = max(dot(v, _9679), 0.0);\n        result += (_9690 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7170 = tdh / at;\n    float _7174 = bdh / ab;\n    float _7186 = ((_7170 * _7170) + (_7174 * _7174)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7186) * _7186);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7370 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7374 = max(_7370 * 0.25, 1.0);\n    float _7396 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7400 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7396) * pow(sqrt(max(1.0 - (_7396 * _7396), 0.0)), _7370)) * (_7370 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7400) * pow(sqrt(max(1.0 - (_7400 * _7400), 0.0)), _7374)) * (_7374 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7447 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7460 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7526 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7526) * _7526);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7460 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7447);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7460;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7460 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7447, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7447));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6434 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6437 = _6434.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6437 * _6437, exp2((-9.27999973297119140625) * ndv)) * _6437) + _6434.y)) + _6434.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5869 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5876 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5883 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5889 = dot(bx.xyz, d);\n    float _5893 = dot(by.xyz, d);\n    float _5897 = dot(bz.xyz, d);\n    float _5903;\n    if (_5889 > 9.9999999747524270787835121154785e-07)\n    {\n        _5903 = (1.0 - _5869) / _5889;\n    }\n    else\n    {\n        float _5917;\n        if (_5889 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5917 = ((-1.0) - _5869) / _5889;\n        }\n        else\n        {\n            _5917 = 1000000015047466219876688855040.0;\n        }\n        _5903 = _5917;\n    }\n    float tx = _5903;\n    float _5934;\n    if (_5893 > 9.9999999747524270787835121154785e-07)\n    {\n        _5934 = (1.0 - _5876) / _5893;\n    }\n    else\n    {\n        float _5947;\n        if (_5893 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5947 = ((-1.0) - _5876) / _5893;\n        }\n        else\n        {\n            _5947 = 1000000015047466219876688855040.0;\n        }\n        _5934 = _5947;\n    }\n    float ty = _5934;\n    float _5963;\n    if (_5897 > 9.9999999747524270787835121154785e-07)\n    {\n        _5963 = (1.0 - _5883) / _5897;\n    }\n    else\n    {\n        float _5976;\n        if (_5897 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5976 = ((-1.0) - _5883) / _5897;\n        }\n        else\n        {\n            _5976 = 1000000015047466219876688855040.0;\n        }\n        _5963 = _5976;\n    }\n    float _5988 = tx;\n    float _5991 = (_5988 > 0.0) ? _5988 : 1000000015047466219876688855040.0;\n    tx = _5991;\n    float _5992 = ty;\n    float _5995 = (_5992 > 0.0) ? _5992 : 1000000015047466219876688855040.0;\n    ty = _5995;\n    float _6005 = min(_5991, min(_5995, (_5963 > 0.0) ? _5963 : 1000000015047466219876688855040.0));\n    if (_6005 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6021 = (fa_world_pos + (d * _6005)) - posw.xyz;\n    vec3 _6026;\n    if (dot(_6021, _6021) > 1.0000000133514319600180897396058e-10)\n    {\n        _6026 = normalize(_6021);\n    }\n    else\n    {\n        _6026 = d;\n    }\n    return _6026;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5702;\n    if (lv == 0)\n    {\n        _5702 = 0.0;\n    }\n    else\n    {\n        _5702 = res + 2.0;\n    }\n    float _5712;\n    if (lv == 0)\n    {\n        _5712 = 0.0;\n    }\n    else\n    {\n        _5712 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5702, _5712)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5758;\n    if (res > 64.5)\n    {\n        _5758 = 5.0;\n    }\n    else\n    {\n        _5758 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5773 = clamp(rough, 0.0, 1.0) * (_5758 - 1.0);\n    int _5780 = int(min(floor(_5773), _5758 - 2.0));\n    float _5785 = _5773 - float(_5780);\n    vec3 param = d;\n    vec2 _5789 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5780;\n    vec2 param_4 = _5789;\n    vec3 _5799 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5785 < 0.00200000009499490261077880859375)\n    {\n        return _5799;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5780 + 1;\n    vec2 param_8 = _5789;\n    return mix(_5799, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5785));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6052 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6056 = _6052 > 0.0005000000237487256526947021484375;\n    bool _6062;\n    if (_6056)\n    {\n        _6062 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6062 = _6056;\n    }\n    if (_6062)\n    {\n        float _6068 = rough * rough;\n        float _6097 = 0.60000002384185791015625 * _6068;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6068)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6097, 0.0500000007450580596923828125 + _6097, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6068 * 0.60000002384185791015625)) * _6052;\n    }\n    vec4 _6161;\n    vec4 _6182;\n    vec4 _6196;\n    vec4 _6210;\n    vec4 _6224;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6052;\n        bool _6151;\n        if (_6056)\n        {\n            _6151 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6151 = _6056;\n        }\n        bool run = _6151;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6161 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6161 = fa_mesh_fs_params[47];\n            }\n            origin = _6161.xy;\n            res = _6161.z;\n            wgt = _6161.w;\n            run = _6161.w > 0.0;\n            if (t == 1)\n            {\n                _6182 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6182 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6196 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6196 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6210 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6210 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6224 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6224 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6182;\n                vec4 param_2 = _6196;\n                vec4 param_3 = _6210;\n                vec4 param_4 = _6224;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6990 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6990, _6990) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6990), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7018;\n            if (L.aniso >= 0.0)\n            {\n                _7018 = L.b;\n            }\n            else\n            {\n                _7018 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7018, v), _7018), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7049 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7049.x) + (vec3(L.f90) * _7049.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7119 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7119.x) + _7119.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _7986 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _7990 = fa_xm_origin(param_1);\n    vec2 _7996 = (uv * _7986) - vec2(0.5);\n    vec2 _7999 = fract(_7996);\n    vec2 _8002 = floor(_7996);\n    vec2 param_2 = _7986;\n    vec2 param_3 = _7990;\n    vec2 param_4 = _8002;\n    vec2 param_5 = _7986;\n    vec2 param_6 = _7990;\n    vec2 param_7 = _8002 + vec2(1.0, 0.0);\n    vec2 param_8 = _7986;\n    vec2 param_9 = _7990;\n    vec2 param_10 = _8002 + vec2(0.0, 1.0);\n    vec2 param_11 = _7986;\n    vec2 param_12 = _7990;\n    vec2 param_13 = _8002 + vec2(1.0);\n    vec3 _8044 = vec3(_7999.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8044), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8044), vec3(_7999.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8063 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8067 = clamp(lod, 0.0, _8063);\n    int _8071 = int(floor(_8067));\n    int param = _8071;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8081 = float(_8071);\n    float _8082 = _8067 - _8081;\n    bool _8084 = _8082 > 0.001000000047497451305389404296875;\n    bool _8091;\n    if (_8084)\n    {\n        _8091 = _8081 < _8063;\n    }\n    else\n    {\n        _8091 = _8084;\n    }\n    if (_8091)\n    {\n        int param_2 = _8071 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8082));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8117 = fa_env_brdf(param, param_1);\n    vec3 _8141 = ((vec3(1.0) - clamp((f0 * _8117.x) + (vec3(f90) * _8117.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8141;\n    float _8147 = max(s.thickness, 0.0);\n    bool _8152 = _8147 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8152)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8147);\n    }\n    bool _8177 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8183;\n    if (_8177)\n    {\n        _8183 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8183 = _8177;\n    }\n    bool _8190;\n    if (!_8183)\n    {\n        _8190 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8190 = _8183;\n    }\n    if (_8190)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8205 = vec4(fa_world_pos, 1.0);\n    float _8210 = dot(fa_mesh_fs_params[28], _8205);\n    vec2 uv0 = vec2(0.5);\n    if (_8210 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8228 = vec2(dot(fa_mesh_fs_params[26], _8205), dot(fa_mesh_fs_params[27], _8205)) / vec2(_8210);\n        float _8236;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8236 = (_8228.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8236 = 0.5 - (_8228.y * 0.5);\n        }\n        uv0 = vec2((_8228.x * 0.5) + 0.5, _8236);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8257 = fa_xm_size(param_2);\n        vec2 _8265 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8257);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8265), 0).w > 0.5)\n        {\n            int _8285 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8308 = abs(dx) > _8285;\n                    bool _8316;\n                    if (!_8308)\n                    {\n                        _8316 = abs(dy) > _8285;\n                    }\n                    else\n                    {\n                        _8316 = _8308;\n                    }\n                    if (_8316)\n                    {\n                        continue;\n                    }\n                    vec4 _8337 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8265 + vec2(float(dx), float(dy)), vec2(0.0), _8257 - vec2(1.0))), 0);\n                    if (_8337.w > 0.5)\n                    {\n                        acc += _8337.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8141 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8152)\n    {\n        vec4 _8385 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8147), 1.0);\n        float _8390 = dot(fa_mesh_fs_params[28], _8385);\n        uv = vec2(0.5);\n        if (_8390 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8407 = vec2(dot(fa_mesh_fs_params[26], _8385), dot(fa_mesh_fs_params[27], _8385)) / vec2(_8390);\n            float _8415;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8415 = (_8407.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8415 = 0.5 - (_8407.y * 0.5);\n            }\n            uv = vec2((_8407.x * 0.5) + 0.5, _8415);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4852 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4855;\n            if (_4852 == 0)\n            {\n                _4855 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4863;\n                if (_4852 == 1)\n                {\n                    _4863 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4871;\n                    if (_4852 == 2)\n                    {\n                        _4871 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4879;\n                        if (_4852 == 3)\n                        {\n                            _4879 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4889 = bvec3(_4852 == 4);\n                            _4879 = vec3(_4889.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4889.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4889.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4871 = _4879;\n                    }\n                    _4863 = _4871;\n                }\n                _4855 = _4863;\n            }\n            paint = mix(_4855, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4911 = int(fa_shadows[25].x + 0.5);\n    float _4921 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4924 = _4911 > 0;\n    bool _4933;\n    if (_4924)\n    {\n        int param = _4911 - 1;\n        _4933 = _4921 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4933 = _4924;\n    }\n    if (_4933)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4937 = _4911 > 1;\n        bool _4944;\n        if (_4937)\n        {\n            _4944 = _4921 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4944 = _4937;\n        }\n        if (_4944)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4948 = _4911 > 2;\n        bool _4955;\n        if (_4948)\n        {\n            _4955 = _4921 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4955 = _4948;\n        }\n        if (_4955)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4959 = _4911 > 3;\n        bool _4966;\n        if (_4959)\n        {\n            _4966 = _4921 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4966 = _4959;\n        }\n        if (_4966)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _10208 = ivec2(frag) & ivec2(3);\n    int _10211 = _10208.x;\n    int _10214 = _10208.y;\n    int _10215 = _10214 & 1;\n    int _10228 = _10214 >> 1;\n    return (float((4 * ((2 * ((_10211 & 1) ^ _10215)) + _10215)) + ((2 * ((_10211 >> 1) ^ _10228)) + _10228)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _10251 = fa_mesh_fs_params[54].z > 0.5;\n    if (_10251)\n    {\n        vec3 param = c;\n        vec3 _10256 = fa_linear_to_srgb(param);\n        c = _10256;\n    }\n    float _10261 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _10266;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _10276;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[70].x)\n        {\n            _10276 = fa_mesh_fs_params[70].x;\n        }\n        else\n        {\n            _10276 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_10276, 0.0);\n        _10266 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10266 = 0.5;\n    }\n    c = floor((c * _10261) + vec3(_10266)) / vec3(_10261);\n    if (_10251)\n    {\n        vec3 param_2 = c;\n        vec3 _10306 = fa_srgb_to_linear(param_2);\n        c = _10306;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _13502 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13502 = -_13502;\n    }\n    vec2 param = fa_uv;\n    vec2 _12605 = fa_retro_uv(param);\n    bool _12612 = fa_mesh_fs_params[70].x > 0.0;\n    bool _12620;\n    if (_12612)\n    {\n        _12620 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _12620 = _12612;\n    }\n    vec4 _12621;\n    if (_12620)\n    {\n        _12621 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _12621 = fa_mesh_fs_params[0];\n    }\n    vec3 _12633 = normalize(_12621.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _13502, fa_world_tangent, _12605, fa_vertex_color, _12633, gl_FrontFacing);\n    Surface _12641 = fa_standard_surface(param_2);\n    vec3 _13533 = _12641.albedo;\n    float _13534 = _12641.alpha;\n    vec3 _13535 = _12641.normal;\n    float _13536 = _12641.metallic;\n    float _13537 = _12641.roughness;\n    float _13538 = _12641.occlusion;\n    vec3 _13539 = _12641.emission;\n    float _13540 = _12641.clearcoat;\n    float _13541 = _12641.clearcoat_roughness;\n    vec3 _13542 = _12641.sheen_color;\n    float _13543 = _12641.sheen_roughness;\n    float _13544 = _12641.anisotropy;\n    float _13545 = _12641.anisotropy_rotation;\n    float _13546 = _12641.specular;\n    float _13547 = _12641.ior;\n    vec3 _13548 = _12641.specular_color;\n    float _13549 = _12641.transmission;\n    float _13550 = _12641.thickness;\n    vec3 _13551 = _12641.attenuation_color;\n    float _13552 = _12641.attenuation_distance;\n    float _13553 = _12641.hair;\n    float _13554 = _12641.hair_shift;\n    float _13555 = _12641.hair_secondary_shift;\n    vec3 _13556 = _12641.hair_secondary_color;\n    float _13557 = _12641.hair_wrap;\n    vec2 _13558 = _12641.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _13502, fa_world_tangent, _12605, fa_vertex_color, _12633, gl_FrontFacing);\n    Surface param_4 = _12641;\n    surface(param_3, param_4);\n    _13533 = param_4.albedo;\n    _13534 = param_4.alpha;\n    _13535 = param_4.normal;\n    _13536 = param_4.metallic;\n    _13537 = param_4.roughness;\n    _13538 = param_4.occlusion;\n    _13539 = param_4.emission;\n    _13540 = param_4.clearcoat;\n    _13541 = param_4.clearcoat_roughness;\n    _13542 = param_4.sheen_color;\n    _13543 = param_4.sheen_roughness;\n    _13544 = param_4.anisotropy;\n    _13545 = param_4.anisotropy_rotation;\n    _13546 = param_4.specular;\n    _13547 = param_4.ior;\n    _13548 = param_4.specular_color;\n    _13549 = param_4.transmission;\n    _13550 = param_4.thickness;\n    _13551 = param_4.attenuation_color;\n    _13552 = param_4.attenuation_distance;\n    _13553 = param_4.hair;\n    _13554 = param_4.hair_shift;\n    _13555 = param_4.hair_secondary_shift;\n    _13556 = param_4.hair_secondary_color;\n    _13557 = param_4.hair_wrap;\n    _13558 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _13502;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _13533 = param_7;\n    _13535 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_13533, _13534, _13535, _13536, _13537, _13538, _13539, _13540, _13541, _13542, _13543, _13544, _13545, _13546, _13547, _13548, _13549, _13550, _13551, _13552, _13553, _13554, _13555, _13556, _13557, _13558);\n        vec3 param_10 = _13502;\n        fa_apply_weather(param_9, param_10);\n        _13533 = param_9.albedo;\n        _13534 = param_9.alpha;\n        _13535 = param_9.normal;\n        _13536 = param_9.metallic;\n        _13537 = param_9.roughness;\n        _13538 = param_9.occlusion;\n        _13539 = param_9.emission;\n        _13540 = param_9.clearcoat;\n        _13541 = param_9.clearcoat_roughness;\n        _13542 = param_9.sheen_color;\n        _13543 = param_9.sheen_roughness;\n        _13544 = param_9.anisotropy;\n        _13545 = param_9.anisotropy_rotation;\n        _13546 = param_9.specular;\n        _13547 = param_9.ior;\n        _13548 = param_9.specular_color;\n        _13549 = param_9.transmission;\n        _13550 = param_9.thickness;\n        _13551 = param_9.attenuation_color;\n        _13552 = param_9.attenuation_distance;\n        _13553 = param_9.hair;\n        _13554 = param_9.hair_shift;\n        _13555 = param_9.hair_secondary_shift;\n        _13556 = param_9.hair_secondary_color;\n        _13557 = param_9.hair_wrap;\n        _13558 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _13533;\n    }\n    else\n    {\n        vec3 _12693 = normalize(_13535);\n        float _12700 = clamp(_13536, 0.0, 1.0);\n        float _12704 = clamp(_13537, 0.0500000007450580596923828125, 1.0);\n        float _12708 = _12704 * _12704;\n        float _12712 = _12708 * _12708;\n        float _12717 = max(dot(_12693, _12633), 9.9999997473787516355514526367188e-05);\n        float _12723 = 1.0 - _12700;\n        float _12724 = clamp(_13549, 0.0, 1.0) * _12723;\n        vec3 _12733 = (_13533 * _12723) * (1.0 - _12724);\n        vec3 _12740 = mix(vec3(0.039999999105930328369140625), _13533, vec3(_12700));\n        vec3 f0 = _12740;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _13502, fa_world_tangent, _12605, fa_vertex_color, _12633, gl_FrontFacing);\n        Surface param_12 = Surface(_13533, _13534, _13535, _13536, _13537, _13538, _13539, _13540, _13541, _13542, _13543, _13544, _13545, _13546, _13547, _13548, _13549, _13550, _13551, _13552, _13553, _13554, _13555, _13556, _13557, _13558);\n        vec3 param_13 = _12693;\n        vec3 param_14 = _12633;\n        float param_15 = _12700;\n        float param_16 = _12704;\n        vec3 param_17 = _12740;\n        FaLayers _12756 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _12693;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _12733) * _13538;\n        if (_12756.on)\n        {\n            lit *= _12756.base_scale;\n        }\n        int _12778 = fa_cl_ndir + fa_cl_local;\n        vec3 _12831;\n        float _12902;\n        for (int ln = 0; ln < _12778; ln++)\n        {\n            int param_19 = ln;\n            int _12791 = fa_cl_light(param_19);\n            int param_20 = _12791;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _13502;\n            bool _12804 = fa_mesh_fs_params[58].x > 0.0;\n            bool _12811;\n            if (_12804)\n            {\n                int param_21 = _12791;\n                _12811 = fa_light_type(param_21) < 2.5;\n            }\n            else\n            {\n                _12811 = _12804;\n            }\n            if (_12811)\n            {\n                int param_22 = _12791;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _13502;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            bool _12830;\n            if (_12756.on)\n            {\n                _12830 = _12756.coat > 0.0;\n            }\n            else\n            {\n                _12830 = _12756.on;\n            }\n            if (_12830)\n            {\n                _12831 = _12756.nc;\n            }\n            else\n            {\n                _12831 = _12693;\n            }\n            bool _12851;\n            if (!_12804)\n            {\n                _12851 = _12756.on && _12756.hair_on;\n            }\n            else\n            {\n                _12851 = _12804;\n            }\n            int param_25 = _12791;\n            vec3 param_26 = fa_world_pos;\n            vec3 param_27 = sgn;\n            vec3 param_28 = _12693;\n            vec3 param_29 = _12831;\n            bool param_30 = _12851;\n            LightSample _12866 = fa_light_shadowed(param_25, param_26, param_27, param_28, param_29, param_30);\n            float _12873 = dot(_12693, _12866.direction);\n            float _12874 = max(_12873, 0.0);\n            float _12880 = _12866.attenuation * _12866.shadow;\n            vec3 _12885 = normalize(_12866.direction + _12633);\n            float _12890 = max(dot(_12693, _12885), 0.0);\n            float _12895 = max(dot(_12633, _12885), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_12756.on)\n                {\n                    _12902 = _12756.f90;\n                }\n                else\n                {\n                    _12902 = 1.0;\n                }\n                int param_31 = _12791;\n                vec3 param_32 = fa_world_pos;\n                vec3 param_33 = _12693;\n                vec3 param_34 = _12633;\n                vec3 param_35 = _12733;\n                vec3 param_36 = f0;\n                float param_37 = _12902;\n                float param_38 = _12704;\n                float param_39 = _12717;\n                float param_40 = _12880;\n                vec3 area = fa_area_shade(param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40);\n                if (_12756.on)\n                {\n                    FaLayers param_41 = _12756;\n                    vec3 param_42 = area;\n                    int param_43 = _12791;\n                    vec3 param_44 = _12693;\n                    vec3 param_45 = _12633;\n                    vec3 param_46 = _12866.direction;\n                    float param_47 = _12717;\n                    float param_48 = _12880;\n                    area = fa_area_layers(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_12756.on)\n                {\n                    FaLayers param_49 = _12756;\n                    vec3 param_50 = _12733;\n                    vec3 param_51 = f0;\n                    vec3 param_52 = _12693;\n                    vec3 param_53 = _12633;\n                    vec3 param_54 = _12866.direction;\n                    vec3 param_55 = _12885;\n                    float param_56 = _12874;\n                    float param_57 = _12717;\n                    float param_58 = _12890;\n                    float param_59 = _12895;\n                    float param_60 = _12708;\n                    float param_61 = _12712;\n                    int param_62 = _12791;\n                    lit += (fa_layers_light(param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61) * ((fa_light_rgb(param_62) * fa_light_tint) * _12880));\n                }\n                else\n                {\n                    float _13004 = ((_12890 * _12890) * (_12712 - 1.0)) + 1.0;\n                    int param_63 = _12791;\n                    lit += (((_12733 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _12895, 5.0))) * (((_12712 / ((3.1415927410125732421875 * _13004) * _13004)) * (0.5 / max(mix((2.0 * _12874) * _12717, _12874 + _12717, _12708), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _12874))) * (fa_light_rgb(param_63) * fa_light_tint)) * (_12874 * _12880));\n                }\n            }\n            if (_12804 && (!fa_light_is_area))\n            {\n                float _13072 = clamp(-_12873, 0.0, 1.0);\n                if (_13072 > 0.0)\n                {\n                    int param_64 = _12791;\n                    lit += (((_12733 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_64) * fa_light_tint)) * (((_12880 * _13072) * pow(clamp(dot(_12633, -_12866.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_65 = _12756;\n        vec3 param_66 = _12693;\n        vec3 param_67 = _12633;\n        vec3 param_68 = f0;\n        float param_69 = _12704;\n        float param_70 = _13538;\n        lit += fa_layers_ibl(param_65, param_66, param_67, param_68, param_69, param_70);\n        if (_12724 > 0.0)\n        {\n            float _13133;\n            if (_12756.on)\n            {\n                _13133 = _12756.f90;\n            }\n            else\n            {\n                _13133 = 1.0;\n            }\n            float _13141;\n            if (_12756.on)\n            {\n                _13141 = _12756.base_scale;\n            }\n            else\n            {\n                _13141 = 1.0;\n            }\n            Surface param_71 = Surface(_13533, _13534, _13535, _13536, _13537, _13538, _13539, _13540, _13541, _13542, _13543, _13544, _13545, _13546, _13547, _13548, _13549, _13550, _13551, _13552, _13553, _13554, _13555, _13556, _13557, _13558);\n            vec3 param_72 = _12693;\n            vec3 param_73 = _12633;\n            float param_74 = _12704;\n            vec3 param_75 = f0;\n            float param_76 = _13133;\n            float param_77 = _13141;\n            float param_78 = _12724;\n            float param_79 = fa_tr_blend;\n            vec3 _13165 = fa_transmitted(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79);\n            fa_tr_blend = param_79;\n            lit += _13165;\n        }\n        result = lit;\n    }\n    vec3 _13172 = result;\n    vec3 _13173 = _13172 + _13539;\n    result = _13173;\n    vec3 param_80 = _13173;\n    vec3 param_81 = fa_world_pos;\n    result = fa_shadow_debug(param_80, param_81);\n    bool _13182 = fa_mesh_fs_params[7].w > 0.0;\n    bool _13189;\n    if (!_13182)\n    {\n        _13189 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _13189 = _13182;\n    }\n    if (_13189)\n    {\n        bool _13205;\n        if (_12612)\n        {\n            _13205 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n        }\n        else\n        {\n            _13205 = _12612;\n        }\n        vec4 _13206;\n        if (_13205)\n        {\n            _13206 = fa_mesh_fs_params[69];\n        }\n        else\n        {\n            _13206 = fa_mesh_fs_params[0];\n        }\n        vec3 _13216 = fa_world_pos - _13206.xyz;\n        float _13222 = dot(_13216, fa_mesh_fs_params[9].xyz);\n        bool _13226 = fa_mesh_fs_params[9].w > 0.5;\n        float _13227;\n        if (_13226)\n        {\n            _13227 = _13222;\n        }\n        else\n        {\n            _13227 = length(_13216);\n        }\n        float _13239 = _13227 - fa_mesh_fs_params[8].x;\n        if (_13239 > 0.0)\n        {\n            float _13248 = fa_mesh_fs_params[7].w * _13239;\n            float tau = _13248 * _13248;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _13264;\n                if (_13226)\n                {\n                    _13264 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _13222);\n                }\n                else\n                {\n                    bool _13284;\n                    if (_12612)\n                    {\n                        _13284 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n                    }\n                    else\n                    {\n                        _13284 = _12612;\n                    }\n                    vec4 _13285;\n                    if (_13284)\n                    {\n                        _13285 = fa_mesh_fs_params[69];\n                    }\n                    else\n                    {\n                        _13285 = fa_mesh_fs_params[0];\n                    }\n                    _13264 = _13285.y;\n                }\n                float _13304 = mix(_13264, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _13227, 0.0, 1.0));\n                float _13308 = fa_world_pos.y - _13304;\n                float _13313 = _13304 - fa_mesh_fs_params[8].z;\n                float _13318 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _13321 = _13313 <= 0.0;\n                bool _13322 = !_13321;\n                bool _13328;\n                if (_13322)\n                {\n                    _13328 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13328 = _13321;\n                }\n                float _13329;\n                if (_13328)\n                {\n                    _13329 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _13329 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _13313, 80.0));\n                }\n                bool _13356;\n                if (_13322)\n                {\n                    _13356 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13356 = _13321;\n                }\n                float _13357;\n                if (_13356)\n                {\n                    _13357 = fa_mesh_fs_params[8].y * _13313;\n                }\n                else\n                {\n                    _13357 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _13313, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _13382 = _13318 <= 0.0;\n                bool _13389;\n                if (!_13382)\n                {\n                    _13389 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13389 = _13382;\n                }\n                float _13390;\n                if (_13389)\n                {\n                    _13390 = fa_mesh_fs_params[8].y * _13318;\n                }\n                else\n                {\n                    _13390 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _13318, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _13417;\n                if (abs(_13308) < 0.001000000047497451305389404296875)\n                {\n                    _13417 = _13329;\n                }\n                else\n                {\n                    _13417 = (_13390 - _13357) / _13308;\n                }\n                tau += (_13239 * max(_13417, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_13227 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _13470 = 1.0 - fa_tr_blend;\n        result /= vec3(_13470);\n        _13534 *= _13470;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_82 = result;\n        vec3 _13487 = fa_retro_depth(param_82);\n        result = _13487;\n    }\n    fa_frag_color = vec4(result, _13534);\n}\n\n",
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
            "inst_name": "_170",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_879",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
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
            "inst_name": "_2568",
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
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10,
            "glsl_name": "fa_lightmap_fa_env_smp"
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _174 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_174 >> 16) & 255), float((_174 >> 8) & 255), float(_174 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _354 = int(fa_skin[0].y);\n    return (_354 == (-2)) ? fa_anim_header : _354;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _364 = fa_morph_header();\n    if (_364 < 0)\n    {\n        return;\n    }\n    int param = _364;\n    vec4 _373 = fa_pal_texel(param);\n    int _379 = min(int(_373.x), 64);\n    int _383 = int(_373.y);\n    int _388 = max(int(_373.z), 1);\n    int _392 = int(_373.w);\n    int _395 = _392 & 1;\n    int _396 = 1 + _395;\n    int _400 = _396 + ((_392 >> 1) & 1);\n    if (gl_VertexID >= _383)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _440;\n    for (int i = 0; i < _379; i++)\n    {\n        int param_1 = (_364 + 1) + (i >> 1);\n        vec4 _435 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _440 = _435.xy;\n        }\n        else\n        {\n            _440 = _435.zw;\n        }\n        int _458 = ((int(_440.x) * _383) + gl_VertexID) * _400;\n        int param_2 = _458;\n        int param_3 = _388;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _440.y);\n        if (shading)\n        {\n            if (_395 != 0)\n            {\n                int param_4 = _458 + 1;\n                int param_5 = _388;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _440.y);\n            }\n            if ((_392 & 2) != 0)\n            {\n                int param_6 = _458 + _396;\n                int param_7 = _388;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _440.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _517 = tangent;\n    vec3 _519 = _517.xyz + dt;\n    tangent.x = _519.x;\n    tangent.y = _519.y;\n    tangent.z = _519.z;\n    bool _533;\n    if (shading)\n    {\n        _533 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _533 = shading;\n    }\n    if (_533)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_392 & 2) != 0)\n        {\n            vec4 _549 = tangent;\n            vec4 _551 = tangent;\n            vec4 _556 = tangent;\n            vec3 _558 = _556.xyz * inversesqrt(max(dot(_549.xyz, _551.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _558.x;\n            tangent.y = _558.y;\n            tangent.z = _558.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _236 = cross(model[1].xyz, model[2].xyz);\n    float _240 = (dot(model[0].xyz, _236) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_236 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _240, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _240), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _102 = fa_mesh_vs_params[11].x > 0.0;\n    bool _109;\n    if (_102)\n    {\n        _109 = p.w > 0.0;\n    }\n    else\n    {\n        _109 = _102;\n    }\n    if (_109)\n    {\n        vec2 _123 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        vec2 _139 = (floor(((_124.xy / vec2(_127)) * _123) + vec2(0.5)) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _151;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _590 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _750 = _590.uv;\n    VertexData param_6 = _590;\n    vertex(param_6);\n    _750 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _621 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _621;\n    vec4 param_7 = _621;\n    vec4 _624 = fa_retro_snap(param_7);\n    clip = _624;\n    vec2 param_8 = _750;\n    vec4 param_9 = _624;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_200",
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
            "inst_name": "_351",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_879",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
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
            "inst_name": "_2568",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _163 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_163 >> 16) & 255), float((_163 >> 8) & 255), float(_163 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _328 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _328) & 65535u);\n    return float((weights[i >> 1] >> _328) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _375 = int(fa_skin[1].x);\n    if (_375 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _392 = uintBitsToFloat(weights[i]);\n            int _405 = base + ((int(joints[i]) + ((_392 < 0.0) ? 256 : 0)) * 3);\n            float _408 = abs(_392);\n            int param = _405;\n            r0 += (fa_pal_texel(param) * _408);\n            int param_1 = _405 + 1;\n            r1 += (fa_pal_texel(param_1) * _408);\n            int param_2 = _405 + 2;\n            r2 += (fa_pal_texel(param_2) * _408);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _375)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _459 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_459 == 0.0)\n            {\n                break;\n            }\n            int _470 = base + (param_6 * 3);\n            total += _459;\n            int param_7 = _470;\n            r0 += (fa_pal_texel(param_7) * _459);\n            int param_8 = _470 + 1;\n            r1 += (fa_pal_texel(param_8) * _459);\n            int param_9 = _470 + 2;\n            r2 += (fa_pal_texel(param_9) * _459);\n        }\n        if ((_375 < 8) && (total > 0.0))\n        {\n            vec4 _508 = vec4(total);\n            r0 /= _508;\n            r1 /= _508;\n            r2 /= _508;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _225 = cross(model[1].xyz, model[2].xyz);\n    float _229 = (dot(model[0].xyz, _225) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_225 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _229, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _229), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _91 = fa_mesh_vs_params[11].x > 0.0;\n    bool _98;\n    if (_91)\n    {\n        _98 = p.w > 0.0;\n    }\n    else\n    {\n        _98 = _91;\n    }\n    if (_98)\n    {\n        vec2 _112 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _113 = p;\n        float _116 = p.w;\n        float _127 = p.w;\n        vec2 _128 = (floor(((_113.xy / vec2(_116)) * _112) + vec2(0.5)) / _112) * _127;\n        p.x = _128.x;\n        p.y = _128.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _140;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _140 = uv * p.w;\n    }\n    else\n    {\n        _140 = uv;\n    }\n    return _140;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _582 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _737 = _582.uv;\n    VertexData param_6 = _582;\n    vertex(param_6);\n    _737 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _613 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _613;\n    vec4 param_7 = _613;\n    vec4 _616 = fa_retro_snap(param_7);\n    clip = _616;\n    vec2 param_8 = _737;\n    vec4 param_9 = _616;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _698 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _698;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_189",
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
            "inst_name": "_362",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_879",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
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
            "inst_name": "_2568",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _189 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_189 >> 16) & 255), float((_189 >> 8) & 255), float(_189 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _613 = int(fa_skin[0].y);\n    return (_613 == (-2)) ? fa_anim_header : _613;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _623 = fa_morph_header();\n    if (_623 < 0)\n    {\n        return;\n    }\n    int param = _623;\n    vec4 _632 = fa_pal_texel(param);\n    int _638 = min(int(_632.x), 64);\n    int _642 = int(_632.y);\n    int _647 = max(int(_632.z), 1);\n    int _651 = int(_632.w);\n    int _654 = _651 & 1;\n    int _655 = 1 + _654;\n    int _659 = _655 + ((_651 >> 1) & 1);\n    if (gl_VertexID >= _642)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _699;\n    for (int i = 0; i < _638; i++)\n    {\n        int param_1 = (_623 + 1) + (i >> 1);\n        vec4 _694 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _699 = _694.xy;\n        }\n        else\n        {\n            _699 = _694.zw;\n        }\n        int _717 = ((int(_699.x) * _642) + gl_VertexID) * _659;\n        int param_2 = _717;\n        int param_3 = _647;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _699.y);\n        if (shading)\n        {\n            if (_654 != 0)\n            {\n                int param_4 = _717 + 1;\n                int param_5 = _647;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _699.y);\n            }\n            if ((_651 & 2) != 0)\n            {\n                int param_6 = _717 + _655;\n                int param_7 = _647;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _699.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _776 = tangent;\n    vec3 _778 = _776.xyz + dt;\n    tangent.x = _778.x;\n    tangent.y = _778.y;\n    tangent.z = _778.z;\n    bool _792;\n    if (shading)\n    {\n        _792 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _792 = shading;\n    }\n    if (_792)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_651 & 2) != 0)\n        {\n            vec4 _808 = tangent;\n            vec4 _810 = tangent;\n            vec4 _815 = tangent;\n            vec3 _817 = _815.xyz * inversesqrt(max(dot(_808.xyz, _810.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _817.x;\n            tangent.y = _817.y;\n            tangent.z = _817.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _354 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _354) & 65535u);\n    return float((weights[i >> 1] >> _354) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _401 = int(fa_skin[1].x);\n    if (_401 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _418 = uintBitsToFloat(weights[i]);\n            int _431 = base + ((int(joints[i]) + ((_418 < 0.0) ? 256 : 0)) * 3);\n            float _434 = abs(_418);\n            int param = _431;\n            r0 += (fa_pal_texel(param) * _434);\n            int param_1 = _431 + 1;\n            r1 += (fa_pal_texel(param_1) * _434);\n            int param_2 = _431 + 2;\n            r2 += (fa_pal_texel(param_2) * _434);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _401)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _485 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_485 == 0.0)\n            {\n                break;\n            }\n            int _496 = base + (param_6 * 3);\n            total += _485;\n            int param_7 = _496;\n            r0 += (fa_pal_texel(param_7) * _485);\n            int param_8 = _496 + 1;\n            r1 += (fa_pal_texel(param_8) * _485);\n            int param_9 = _496 + 2;\n            r2 += (fa_pal_texel(param_9) * _485);\n        }\n        if ((_401 < 8) && (total > 0.0))\n        {\n            vec4 _534 = vec4(total);\n            r0 /= _534;\n            r1 /= _534;\n            r2 /= _534;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _251 = cross(model[1].xyz, model[2].xyz);\n    float _255 = (dot(model[0].xyz, _251) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_251 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _255, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _255), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _117 = fa_mesh_vs_params[11].x > 0.0;\n    bool _124;\n    if (_117)\n    {\n        _124 = p.w > 0.0;\n    }\n    else\n    {\n        _124 = _117;\n    }\n    if (_124)\n    {\n        vec2 _138 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _139 = p;\n        float _142 = p.w;\n        float _153 = p.w;\n        vec2 _154 = (floor(((_139.xy / vec2(_142)) * _138) + vec2(0.5)) / _138) * _153;\n        p.x = _154.x;\n        p.y = _154.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _166;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _166 = uv * p.w;\n    }\n    else\n    {\n        _166 = uv;\n    }\n    return _166;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _849 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1019 = _849.uv;\n    VertexData param_6 = _849;\n    vertex(param_6);\n    _1019 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _880 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _880;\n    vec4 param_7 = _880;\n    vec4 _883 = fa_retro_snap(param_7);\n    clip = _883;\n    vec2 param_8 = _1019;\n    vec4 param_9 = _883;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _985 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _985;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_215",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_879",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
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
            "inst_name": "_2568",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _229 = cross(model[1].xyz, model[2].xyz);\n    float _233 = (dot(model[0].xyz, _229) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_229 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _233, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _233), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _88 = fa_mesh_vs_params[11].x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        vec2 _109 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        vec2 _125 = (floor(((_110.xy / vec2(_113)) * _109) + vec2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _137;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _364;\n    if (has_prev)\n    {\n        _364 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _364 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _379 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _635 = _379.uv;\n    VertexData param_6 = _379;\n    vertex(param_6);\n    _635 = param_6.uv;\n    mat4 _387 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _394 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _413 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _394;\n    vec4 clip = _413;\n    vec4 param_7 = _413;\n    vec4 _419 = fa_retro_snap(param_7);\n    clip = _419;\n    vec2 param_8 = _635;\n    vec4 param_9 = _419;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_387 * _394).z;\n    fa_pre_r0 = vec3(_387[0].x, _387[1].x, _387[2].x);\n    fa_pre_r1 = vec3(_387[0].y, _387[1].y, _387[2].y);\n    fa_pre_r2 = vec3(_387[0].z, _387[1].z, _387[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_364)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _394).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[71];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _655;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _655 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _655 = uv;\n    }\n    return _655;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _195;\n    if (info.x < 0.0)\n    {\n        _195 = (-1.0) - info.x;\n    }\n    else\n    {\n        _195 = info.x;\n    }\n    int _207 = int(_195);\n    int param = _207 + (level >> 1);\n    vec4 _214 = fa_vt_texel(param);\n    vec2 _219;\n    if ((level & 1) == 0)\n    {\n        _219 = _214.xy;\n    }\n    else\n    {\n        _219 = _214.zw;\n    }\n    vec2 _238 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _241 = fract(uv);\n    vec2 _256 = min(floor((_241 * _238) * vec2(0.0078125)), ceil(_238 * vec2(0.0078125)) - vec2(1.0));\n    int _272 = (int(_219.x) + (int(_256.y) * int(_219.y))) + int(_256.x);\n    int param_1 = (_207 + 8) + (_272 >> 2);\n    vec4 _281 = fa_vt_texel(param_1);\n    int _285 = _272 & 3;\n    float _289;\n    if (_285 == 0)\n    {\n        _289 = _281.x;\n    }\n    else\n    {\n        float _297;\n        if (_285 == 1)\n        {\n            _297 = _281.y;\n        }\n        else\n        {\n            float _305;\n            if (_285 == 2)\n            {\n                _305 = _281.z;\n            }\n            else\n            {\n                _305 = _281.w;\n            }\n            _297 = _305;\n        }\n        _289 = _297;\n    }\n    float _319 = max(_289 - 1.0, 0.0);\n    float _324 = floor(_319 * 0.000244140625);\n    float _329 = _319 - (_324 * 4096.0);\n    float _334 = floor(_329 * 0.015625);\n    vec2 _350 = max(floor(info.yz * exp2(-_324)), vec2(1.0));\n    return vec4((((vec2(_329 - (_334 * 64.0), _334) * 136.0) + vec2(4.0)) + clamp((_241 * _350) - (min(floor(_256 * exp2(float(level) - _324)), ceil(_350 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _350 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _407 = dx * info.yz;\n    vec2 _412 = dy * info.yz;\n    float _416 = dot(_407, _407);\n    float _420 = dot(_412, _412);\n    float _442 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _453 = clamp((0.5 * log2(max(max(min(_416, _420), max(_416, _420) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _442);\n    float _456 = floor(_453);\n    weight = _453 - _456;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_456);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_456 + 1.0, _442));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _483 = dx * tap.zw;\n    vec2 _488 = dy * tap.zw;\n    float _496 = max(length(_483), length(_488)) * side;\n    float _500;\n    if (_496 > 4.0)\n    {\n        _500 = 4.0 / _496;\n    }\n    else\n    {\n        _500 = 1.0;\n    }\n    return vec4(_483 * _500, _488 * _500);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _542 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _548 = min(_542, vec2(128.0) - _542);\n    vec3 _563 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _574 = bvec3(min(_548.x, _548.y) < 2.0);\n    return vec4(vec3(_574.x ? vec3(0.0).x : _563.x, _574.y ? vec3(0.0).y : _563.y, _574.z ? vec3(0.0).z : _563.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _631 = fa_linear_to_srgb(param);\n        c = _631;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _639 = fa_srgb_to_linear(param_1);\n            c = _639;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _103;\n    if (i.front_facing)\n    {\n        _103 = i.world_normal;\n    }\n    else\n    {\n        _103 = -i.world_normal;\n    }\n    vec3 _127 = normalize(i.world_tangent.xyz - (_103 * dot(_103, i.world_tangent.xyz)));\n    vec3 _155 = normalize(((_127 * m.x) + ((cross(_103, _127) * i.world_tangent.w) * m.y)) + (_103 * m.z));\n    vec3 _158;\n    if (i.front_facing)\n    {\n        _158 = _155;\n    }\n    else\n    {\n        _158 = -_155;\n    }\n    return _158;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _682 = dFdx(i.uv);\n    vec2 _686 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[62].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[62];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _682;\n        vec2 param_3 = _686;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _682;\n        vec2 param_9 = _686;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[62].w;\n        vec4 _728 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _682;\n        vec2 param_13 = _686;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[62].w;\n        vec4 _739 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _728.xy, _728.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _739.xy, _739.zw), vec4(param_7));\n        if (fa_mesh_fs_params[62].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[62];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _798 = fa_tex_fix(param_21, param_22);\n    vec4 _1903 = base_t;\n    _1903.x = _798.x;\n    _1903.y = _798.y;\n    _1903.z = _798.z;\n    base_t = _1903;\n    vec4 _813 = (_1903 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1835 = i.world_normal;\n    vec2 _1858 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _835 = dFdx(i.uv);\n        vec2 _839 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[63].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[63];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _835;\n            vec2 param_26 = _839;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _835;\n            vec2 param_32 = _839;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[63].w;\n            vec4 _878 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _835;\n            vec2 param_36 = _839;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[63].w;\n            vec4 _889 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _878.xy, _878.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _889.xy, _889.zw), vec4(param_30));\n            if (fa_mesh_fs_params[63].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[63];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _948 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_948 * 2.0) - vec3(1.0);\n        bool _955 = fa_mesh_fs_params[57].w > 0.5;\n        bool _962;\n        if (_955)\n        {\n            _962 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _962 = _955;\n        }\n        if (_962)\n        {\n            _1858 = m.xy;\n        }\n        else\n        {\n            vec3 _971 = m;\n            vec2 _973 = _971.xy * fa_mesh_fs_params[6].x;\n            vec3 _1912 = _971;\n            _1912.x = _973.x;\n            _1912.y = _973.y;\n            m = _1912;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1912;\n            _1835 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _987 = dFdx(i.uv);\n    vec2 _991 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[64].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[64];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _987;\n        vec2 param_51 = _991;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _987;\n        vec2 param_57 = _991;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[64].w;\n        vec4 _1030 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _987;\n        vec2 param_61 = _991;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[64].w;\n        vec4 _1041 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1030.xy, _1030.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1041.xy, _1041.zw), vec4(param_55));\n        if (fa_mesh_fs_params[64].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[64];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1099 = fa_tex_fix(param_69, param_70);\n    vec4 _1916 = mrt;\n    _1916.x = _1099.x;\n    _1916.y = _1099.y;\n    _1916.z = _1099.z;\n    mrt = _1916;\n    vec2 _1125 = dFdx(i.uv);\n    vec2 _1129 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[65];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1125;\n        vec2 param_74 = _1129;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1125;\n        vec2 param_80 = _1129;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[65].w;\n        vec4 _1168 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1125;\n        vec2 param_84 = _1129;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[65].w;\n        vec4 _1179 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1168.xy, _1168.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1179.xy, _1179.zw), vec4(param_78));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[65];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1239 = fa_tex_fix(param_92, param_93);\n    vec2 _1251 = dFdx(i.uv);\n    vec2 _1255 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[66];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1251;\n        vec2 param_97 = _1255;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1251;\n        vec2 param_103 = _1255;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[66].w;\n        vec4 _1294 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1251;\n        vec2 param_107 = _1255;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[66].w;\n        vec4 _1305 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1294.xy, _1294.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1305.xy, _1305.zw), vec4(param_101));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[66];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1369 = fa_tex_fix(param_115, param_116);\n    float _1840 = fa_mesh_fs_params[20].x;\n    float _1841 = fa_mesh_fs_params[20].y;\n    float _1844 = fa_mesh_fs_params[20].z;\n    float _1843 = fa_mesh_fs_params[21].w;\n    float _1846 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1840 *= _1239.y;\n            _1841 *= _1239.z;\n            _1843 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1844 *= mrt.x;\n            _1846 *= mrt.w;\n        }\n    }\n    return Surface(_813.xyz, _813.w, _1835, clamp(fa_mesh_fs_params[5].x * _1099.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1099.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1239.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1369), _1840, _1841, fa_mesh_fs_params[21].xyz, _1843, _1844, fa_mesh_fs_params[20].w, _1846, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _1858);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1706 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1706 = -_1706;\n    }\n    vec2 param = fa_uv;\n    vec2 _1537 = fa_retro_uv(param);\n    bool _1545 = fa_mesh_fs_params[70].x > 0.0;\n    bool _1553;\n    if (_1545)\n    {\n        _1553 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _1553 = _1545;\n    }\n    vec4 _1554;\n    if (_1553)\n    {\n        _1554 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _1554 = fa_mesh_fs_params[0];\n    }\n    vec3 _1567 = normalize(_1554.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1706, fa_world_tangent, _1537, fa_vertex_color, _1567, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1706, fa_world_tangent, _1537, fa_vertex_color, _1567, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1582 = normalize(param_3.normal);\n    vec3 _1597 = normalize(vec3(dot(fa_pre_r0, _1582), dot(fa_pre_r1, _1582), dot(fa_pre_r2, _1582)));\n    float _1609 = _1597.z;\n    vec2 e = _1597.xy / vec2((abs(_1597.x) + abs(_1597.y)) + abs(_1609));\n    if (_1609 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1652 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1659;\n    if (_1652)\n    {\n        _1659 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1659 = _1652;\n    }\n    if (_1659)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_193",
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
            "inst_name": "_360",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _196 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_196 >> 16) & 255), float((_196 >> 8) & 255), float(_196 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _381 = int(fa_skin[0].y);\n    return (_381 == (-2)) ? fa_anim_header : _381;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _391 = fa_morph_header();\n    if (_391 < 0)\n    {\n        return;\n    }\n    int param = _391;\n    vec4 _400 = fa_pal_texel(param);\n    int _406 = min(int(_400.x), 64);\n    int _410 = int(_400.y);\n    int _415 = max(int(_400.z), 1);\n    int _419 = int(_400.w);\n    int _422 = _419 & 1;\n    int _423 = 1 + _422;\n    int _427 = _423 + ((_419 >> 1) & 1);\n    if (gl_VertexID >= _410)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _467;\n    for (int i = 0; i < _406; i++)\n    {\n        int param_1 = (_391 + 1) + (i >> 1);\n        vec4 _462 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _467 = _462.xy;\n        }\n        else\n        {\n            _467 = _462.zw;\n        }\n        int _485 = ((int(_467.x) * _410) + gl_VertexID) * _427;\n        int param_2 = _485;\n        int param_3 = _415;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _467.y);\n        if (shading)\n        {\n            if (_422 != 0)\n            {\n                int param_4 = _485 + 1;\n                int param_5 = _415;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _467.y);\n            }\n            if ((_419 & 2) != 0)\n            {\n                int param_6 = _485 + _423;\n                int param_7 = _415;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _467.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _544 = tangent;\n    vec3 _546 = _544.xyz + dt;\n    tangent.x = _546.x;\n    tangent.y = _546.y;\n    tangent.z = _546.z;\n    bool _560;\n    if (shading)\n    {\n        _560 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _560 = shading;\n    }\n    if (_560)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_419 & 2) != 0)\n        {\n            vec4 _576 = tangent;\n            vec4 _578 = tangent;\n            vec4 _583 = tangent;\n            vec3 _585 = _583.xyz * inversesqrt(max(dot(_576.xyz, _578.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _585.x;\n            tangent.y = _585.y;\n            tangent.z = _585.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _264 = cross(model[1].xyz, model[2].xyz);\n    float _268 = (dot(model[0].xyz, _264) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_264 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _268, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _268), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _124 = fa_mesh_vs_params[11].x > 0.0;\n    bool _131;\n    if (_124)\n    {\n        _131 = p.w > 0.0;\n    }\n    else\n    {\n        _131 = _124;\n    }\n    if (_131)\n    {\n        vec2 _145 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        vec2 _161 = (floor(((_146.xy / vec2(_149)) * _145) + vec2(0.5)) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _173;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _612 = fa_pal_texel(param);\n    int _617 = min(int(_612.x), 64);\n    int _621 = int(_612.y);\n    int _626 = max(int(_612.z), 1);\n    int _630 = int(_612.w);\n    int _638 = (1 + (_630 & 1)) + ((_630 >> 1) & 1);\n    if (gl_VertexID >= _621)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _669;\n    for (int i = 0; i < _617; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _664 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _669 = _664.xy;\n        }\n        else\n        {\n            _669 = _664.zw;\n        }\n        int param_2 = ((int(_669.x) * _621) + gl_VertexID) * _638;\n        int param_3 = _626;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _669.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _705 = int(fa_skin[0].z);\n    int hp = _705;\n    if (_705 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _818;\n    if (has_prev)\n    {\n        _818 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _818 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _833 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1111 = _833.uv;\n    VertexData param_6 = _833;\n    vertex(param_6);\n    _1111 = param_6.uv;\n    mat4 _841 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _848 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _867 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _848;\n    vec4 clip = _867;\n    vec4 param_7 = _867;\n    vec4 _873 = fa_retro_snap(param_7);\n    clip = _873;\n    vec2 param_8 = _1111;\n    vec4 param_9 = _873;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_841 * _848).z;\n    fa_pre_r0 = vec3(_841[0].x, _841[1].x, _841[2].x);\n    fa_pre_r1 = vec3(_841[0].y, _841[1].y, _841[2].y);\n    fa_pre_r2 = vec3(_841[0].z, _841[1].z, _841[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_818)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _848).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_228",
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
            "inst_name": "_378",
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
            "inst_name": "_814",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _188 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_188 >> 16) & 255), float((_188 >> 8) & 255), float(_188 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _358 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _358) & 65535u);\n    return float((weights[i >> 1] >> _358) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _404 = int(fa_skin[1].x);\n    if (_404 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _421 = uintBitsToFloat(weights[i]);\n            int _434 = base + ((int(joints[i]) + ((_421 < 0.0) ? 256 : 0)) * 3);\n            float _437 = abs(_421);\n            int param = _434;\n            r0 += (fa_pal_texel(param) * _437);\n            int param_1 = _434 + 1;\n            r1 += (fa_pal_texel(param_1) * _437);\n            int param_2 = _434 + 2;\n            r2 += (fa_pal_texel(param_2) * _437);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _404)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _488 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_488 == 0.0)\n            {\n                break;\n            }\n            int _499 = base + (param_6 * 3);\n            total += _488;\n            int param_7 = _499;\n            r0 += (fa_pal_texel(param_7) * _488);\n            int param_8 = _499 + 1;\n            r1 += (fa_pal_texel(param_8) * _488);\n            int param_9 = _499 + 2;\n            r2 += (fa_pal_texel(param_9) * _488);\n        }\n        if ((_404 < 8) && (total > 0.0))\n        {\n            vec4 _537 = vec4(total);\n            r0 /= _537;\n            r1 /= _537;\n            r2 /= _537;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _256 = cross(model[1].xyz, model[2].xyz);\n    float _260 = (dot(model[0].xyz, _256) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_256 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _260, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _260), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _116 = fa_mesh_vs_params[11].x > 0.0;\n    bool _123;\n    if (_116)\n    {\n        _123 = p.w > 0.0;\n    }\n    else\n    {\n        _123 = _116;\n    }\n    if (_123)\n    {\n        vec2 _137 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _138 = p;\n        float _141 = p.w;\n        float _152 = p.w;\n        vec2 _153 = (floor(((_138.xy / vec2(_141)) * _137) + vec2(0.5)) / _137) * _152;\n        p.x = _153.x;\n        p.y = _153.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _165;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _165 = uv * p.w;\n    }\n    else\n    {\n        _165 = uv;\n    }\n    return _165;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _622 = int(fa_skin[1].x);\n    if (_622 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _639 = uintBitsToFloat(weights[i]);\n            int _651 = base + ((int(joints[i]) + ((_639 < 0.0) ? 256 : 0)) * 3);\n            float _654 = abs(_639);\n            int param = _651;\n            r0 += (fa_prev_pal_texel(param) * _654);\n            int param_1 = _651 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _654);\n            int param_2 = _651 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _654);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _622)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _705 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_705 == 0.0)\n            {\n                break;\n            }\n            int _716 = base + (param_6 * 3);\n            total += _705;\n            int param_7 = _716;\n            r0 += (fa_prev_pal_texel(param_7) * _705);\n            int param_8 = _716 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _705);\n            int param_9 = _716 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _705);\n        }\n        if ((_622 < 8) && (total > 0.0))\n        {\n            vec4 _754 = vec4(total);\n            r0 /= _754;\n            r1 /= _754;\n            r2 /= _754;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1071 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1071;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _876;\n    if (has_prev)\n    {\n        _876 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _876 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _891 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1173 = _891.uv;\n    VertexData param_6 = _891;\n    vertex(param_6);\n    _1173 = param_6.uv;\n    mat4 _899 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _906 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _925 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _906;\n    vec4 clip = _925;\n    vec4 param_7 = _925;\n    vec4 _931 = fa_retro_snap(param_7);\n    clip = _931;\n    vec2 param_8 = _1173;\n    vec4 param_9 = _931;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_899 * _906).z;\n    fa_pre_r0 = vec3(_899[0].x, _899[1].x, _899[2].x);\n    fa_pre_r1 = vec3(_899[0].y, _899[1].y, _899[2].y);\n    fa_pre_r2 = vec3(_899[0].z, _899[1].z, _899[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_876)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _906).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1131 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1131;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_220",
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
            "inst_name": "_392",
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
            "inst_name": "_872",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _219 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_219 >> 16) & 255), float((_219 >> 8) & 255), float(_219 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _864 = int(fa_skin[0].y);\n    return (_864 == (-2)) ? fa_anim_header : _864;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _874 = fa_morph_header();\n    if (_874 < 0)\n    {\n        return;\n    }\n    int param = _874;\n    vec4 _883 = fa_pal_texel(param);\n    int _889 = min(int(_883.x), 64);\n    int _893 = int(_883.y);\n    int _898 = max(int(_883.z), 1);\n    int _902 = int(_883.w);\n    int _905 = _902 & 1;\n    int _906 = 1 + _905;\n    int _910 = _906 + ((_902 >> 1) & 1);\n    if (gl_VertexID >= _893)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _950;\n    for (int i = 0; i < _889; i++)\n    {\n        int param_1 = (_874 + 1) + (i >> 1);\n        vec4 _945 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _950 = _945.xy;\n        }\n        else\n        {\n            _950 = _945.zw;\n        }\n        int _968 = ((int(_950.x) * _893) + gl_VertexID) * _910;\n        int param_2 = _968;\n        int param_3 = _898;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _950.y);\n        if (shading)\n        {\n            if (_905 != 0)\n            {\n                int param_4 = _968 + 1;\n                int param_5 = _898;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _950.y);\n            }\n            if ((_902 & 2) != 0)\n            {\n                int param_6 = _968 + _906;\n                int param_7 = _898;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _950.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1027 = tangent;\n    vec3 _1029 = _1027.xyz + dt;\n    tangent.x = _1029.x;\n    tangent.y = _1029.y;\n    tangent.z = _1029.z;\n    bool _1043;\n    if (shading)\n    {\n        _1043 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1043 = shading;\n    }\n    if (_1043)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_902 & 2) != 0)\n        {\n            vec4 _1059 = tangent;\n            vec4 _1061 = tangent;\n            vec4 _1066 = tangent;\n            vec3 _1068 = _1066.xyz * inversesqrt(max(dot(_1059.xyz, _1061.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1068.x;\n            tangent.y = _1068.y;\n            tangent.z = _1068.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _389 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _389) & 65535u);\n    return float((weights[i >> 1] >> _389) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _435 = int(fa_skin[1].x);\n    if (_435 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _452 = uintBitsToFloat(weights[i]);\n            int _465 = base + ((int(joints[i]) + ((_452 < 0.0) ? 256 : 0)) * 3);\n            float _468 = abs(_452);\n            int param = _465;\n            r0 += (fa_pal_texel(param) * _468);\n            int param_1 = _465 + 1;\n            r1 += (fa_pal_texel(param_1) * _468);\n            int param_2 = _465 + 2;\n            r2 += (fa_pal_texel(param_2) * _468);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _435)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _519 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_519 == 0.0)\n            {\n                break;\n            }\n            int _530 = base + (param_6 * 3);\n            total += _519;\n            int param_7 = _530;\n            r0 += (fa_pal_texel(param_7) * _519);\n            int param_8 = _530 + 1;\n            r1 += (fa_pal_texel(param_8) * _519);\n            int param_9 = _530 + 2;\n            r2 += (fa_pal_texel(param_9) * _519);\n        }\n        if ((_435 < 8) && (total > 0.0))\n        {\n            vec4 _568 = vec4(total);\n            r0 /= _568;\n            r1 /= _568;\n            r2 /= _568;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _287 = cross(model[1].xyz, model[2].xyz);\n    float _291 = (dot(model[0].xyz, _287) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_287 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _291, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _291), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_vtime.x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _147 = fa_mesh_vs_params[11].x > 0.0;\n    bool _154;\n    if (_147)\n    {\n        _154 = p.w > 0.0;\n    }\n    else\n    {\n        _154 = _147;\n    }\n    if (_154)\n    {\n        vec2 _168 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _169 = p;\n        float _172 = p.w;\n        float _183 = p.w;\n        vec2 _184 = (floor(((_169.xy / vec2(_172)) * _168) + vec2(0.5)) / _168) * _183;\n        p.x = _184.x;\n        p.y = _184.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _196;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _196 = uv * p.w;\n    }\n    else\n    {\n        _196 = uv;\n    }\n    return _196;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _653 = int(fa_skin[1].x);\n    if (_653 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _670 = uintBitsToFloat(weights[i]);\n            int _682 = base + ((int(joints[i]) + ((_670 < 0.0) ? 256 : 0)) * 3);\n            float _685 = abs(_670);\n            int param = _682;\n            r0 += (fa_prev_pal_texel(param) * _685);\n            int param_1 = _682 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _685);\n            int param_2 = _682 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _685);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _653)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _736 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_736 == 0.0)\n            {\n                break;\n            }\n            int _747 = base + (param_6 * 3);\n            total += _736;\n            int param_7 = _747;\n            r0 += (fa_prev_pal_texel(param_7) * _736);\n            int param_8 = _747 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _736);\n            int param_9 = _747 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _736);\n        }\n        if ((_653 < 8) && (total > 0.0))\n        {\n            vec4 _785 = vec4(total);\n            r0 /= _785;\n            r1 /= _785;\n            r2 /= _785;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1095 = fa_pal_texel(param);\n    int _1100 = min(int(_1095.x), 64);\n    int _1104 = int(_1095.y);\n    int _1109 = max(int(_1095.z), 1);\n    int _1113 = int(_1095.w);\n    int _1121 = (1 + (_1113 & 1)) + ((_1113 >> 1) & 1);\n    if (gl_VertexID >= _1104)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1152;\n    for (int i = 0; i < _1100; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1147 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1152 = _1147.xy;\n        }\n        else\n        {\n            _1152 = _1147.zw;\n        }\n        int param_2 = ((int(_1152.x) * _1104) + gl_VertexID) * _1121;\n        int param_3 = _1109;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1152.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1188 = int(fa_skin[0].z);\n    int hp = _1188;\n    if (_1188 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1490 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1490) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1296;\n    if (has_prev)\n    {\n        _1296 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1296 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1311 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1610 = _1311.uv;\n    VertexData param_6 = _1311;\n    vertex(param_6);\n    _1610 = param_6.uv;\n    mat4 _1319 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1326 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _1345 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1326;\n    vec4 clip = _1345;\n    vec4 param_7 = _1345;\n    vec4 _1351 = fa_retro_snap(param_7);\n    clip = _1351;\n    vec2 param_8 = _1610;\n    vec4 param_9 = _1351;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_1319 * _1326).z;\n    fa_pre_r0 = vec3(_1319[0].x, _1319[1].x, _1319[2].x);\n    fa_pre_r1 = vec3(_1319[0].y, _1319[1].y, _1319[2].y);\n    fa_pre_r2 = vec3(_1319[0].z, _1319[1].z, _1319[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1296)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1326).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1572 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1572;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_251",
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
            "inst_name": "_423",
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
            "inst_name": "_1292",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_649",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 71,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _124 = cross(model[1].xyz, model[2].xyz);\n    float _129 = (dot(model[0].xyz, _124) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_124 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _129, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _129), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_88",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _86 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_86 >> 16) & 255), float((_86 >> 8) & 255), float(_86 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _277 = int(fa_skin[0].y);\n    return (_277 == (-2)) ? fa_anim_header : _277;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _287 = fa_morph_header();\n    if (_287 < 0)\n    {\n        return;\n    }\n    int param = _287;\n    vec4 _296 = fa_pal_texel(param);\n    int _302 = min(int(_296.x), 64);\n    int _306 = int(_296.y);\n    int _311 = max(int(_296.z), 1);\n    int _315 = int(_296.w);\n    int _318 = _315 & 1;\n    int _319 = 1 + _318;\n    int _323 = _319 + ((_315 >> 1) & 1);\n    if (gl_VertexID >= _306)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _363;\n    for (int i = 0; i < _302; i++)\n    {\n        int param_1 = (_287 + 1) + (i >> 1);\n        vec4 _358 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _363 = _358.xy;\n        }\n        else\n        {\n            _363 = _358.zw;\n        }\n        int _381 = ((int(_363.x) * _306) + gl_VertexID) * _323;\n        int param_2 = _381;\n        int param_3 = _311;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _363.y);\n        if (shading)\n        {\n            if (_318 != 0)\n            {\n                int param_4 = _381 + 1;\n                int param_5 = _311;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _363.y);\n            }\n            if ((_315 & 2) != 0)\n            {\n                int param_6 = _381 + _319;\n                int param_7 = _311;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _363.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _440 = tangent;\n    vec3 _442 = _440.xyz + dt;\n    tangent.x = _442.x;\n    tangent.y = _442.y;\n    tangent.z = _442.z;\n    bool _456;\n    if (shading)\n    {\n        _456 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _456 = shading;\n    }\n    if (_456)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_315 & 2) != 0)\n        {\n            vec4 _472 = tangent;\n            vec4 _474 = tangent;\n            vec4 _479 = tangent;\n            vec3 _481 = _479.xyz * inversesqrt(max(dot(_472.xyz, _474.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _481.x;\n            tangent.y = _481.y;\n            tangent.z = _481.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _154 = cross(model[1].xyz, model[2].xyz);\n    float _159 = (dot(model[0].xyz, _154) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_154 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _159, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _159), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_118",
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
            "inst_name": "_274",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _251 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _251) & 65535u);\n    return float((weights[i >> 1] >> _251) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _298 = int(fa_skin[1].x);\n    if (_298 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _315 = uintBitsToFloat(weights[i]);\n            int _328 = base + ((int(joints[i]) + ((_315 < 0.0) ? 256 : 0)) * 3);\n            float _331 = abs(_315);\n            int param = _328;\n            r0 += (fa_pal_texel(param) * _331);\n            int param_1 = _328 + 1;\n            r1 += (fa_pal_texel(param_1) * _331);\n            int param_2 = _328 + 2;\n            r2 += (fa_pal_texel(param_2) * _331);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _298)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _382 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_382 == 0.0)\n            {\n                break;\n            }\n            int _393 = base + (param_6 * 3);\n            total += _382;\n            int param_7 = _393;\n            r0 += (fa_pal_texel(param_7) * _382);\n            int param_8 = _393 + 1;\n            r1 += (fa_pal_texel(param_8) * _382);\n            int param_9 = _393 + 2;\n            r2 += (fa_pal_texel(param_9) * _382);\n        }\n        if ((_298 < 8) && (total > 0.0))\n        {\n            vec4 _431 = vec4(total);\n            r0 /= _431;\n            r1 /= _431;\n            r2 /= _431;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _76 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_76 >> 16) & 255), float((_76 >> 8) & 255), float(_76 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _143 = cross(model[1].xyz, model[2].xyz);\n    float _148 = (dot(model[0].xyz, _143) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_143 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _148, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _148), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _559 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _559;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "inst_name": "_99",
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
            "inst_name": "_107",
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
            "inst_name": "_285",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _277 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _277) & 65535u);\n    return float((weights[i >> 1] >> _277) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _324 = int(fa_skin[1].x);\n    if (_324 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _341 = uintBitsToFloat(weights[i]);\n            int _354 = base + ((int(joints[i]) + ((_341 < 0.0) ? 256 : 0)) * 3);\n            float _357 = abs(_341);\n            int param = _354;\n            r0 += (fa_pal_texel(param) * _357);\n            int param_1 = _354 + 1;\n            r1 += (fa_pal_texel(param_1) * _357);\n            int param_2 = _354 + 2;\n            r2 += (fa_pal_texel(param_2) * _357);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _324)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _408 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_408 == 0.0)\n            {\n                break;\n            }\n            int _419 = base + (param_6 * 3);\n            total += _408;\n            int param_7 = _419;\n            r0 += (fa_pal_texel(param_7) * _408);\n            int param_8 = _419 + 1;\n            r1 += (fa_pal_texel(param_8) * _408);\n            int param_9 = _419 + 2;\n            r2 += (fa_pal_texel(param_9) * _408);\n        }\n        if ((_324 < 8) && (total > 0.0))\n        {\n            vec4 _457 = vec4(total);\n            r0 /= _457;\n            r1 /= _457;\n            r2 /= _457;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _102 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_102 >> 16) & 255), float((_102 >> 8) & 255), float(_102 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _536 = int(fa_skin[0].y);\n    return (_536 == (-2)) ? fa_anim_header : _536;\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _546 = fa_morph_header();\n    if (_546 < 0)\n    {\n        return;\n    }\n    int param = _546;\n    vec4 _555 = fa_pal_texel(param);\n    int _561 = min(int(_555.x), 64);\n    int _565 = int(_555.y);\n    int _570 = max(int(_555.z), 1);\n    int _574 = int(_555.w);\n    int _577 = _574 & 1;\n    int _578 = 1 + _577;\n    int _582 = _578 + ((_574 >> 1) & 1);\n    if (gl_VertexID >= _565)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _622;\n    for (int i = 0; i < _561; i++)\n    {\n        int param_1 = (_546 + 1) + (i >> 1);\n        vec4 _617 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _622 = _617.xy;\n        }\n        else\n        {\n            _622 = _617.zw;\n        }\n        int _640 = ((int(_622.x) * _565) + gl_VertexID) * _582;\n        int param_2 = _640;\n        int param_3 = _570;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _622.y);\n        if (shading)\n        {\n            if (_577 != 0)\n            {\n                int param_4 = _640 + 1;\n                int param_5 = _570;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _622.y);\n            }\n            if ((_574 & 2) != 0)\n            {\n                int param_6 = _640 + _578;\n                int param_7 = _570;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _622.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _699 = tangent;\n    vec3 _701 = _699.xyz + dt;\n    tangent.x = _701.x;\n    tangent.y = _701.y;\n    tangent.z = _701.z;\n    bool _715;\n    if (shading)\n    {\n        _715 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _715 = shading;\n    }\n    if (_715)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_574 & 2) != 0)\n        {\n            vec4 _731 = tangent;\n            vec4 _733 = tangent;\n            vec4 _738 = tangent;\n            vec3 _740 = _738.xyz * inversesqrt(max(dot(_731.xyz, _733.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _740.x;\n            tangent.y = _740.y;\n            tangent.z = _740.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _169 = cross(model[1].xyz, model[2].xyz);\n    float _174 = (dot(model[0].xyz, _169) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_169 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _174, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _174), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.x += (fa_mesh_vs_params[9].x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _826 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _826;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_12.world_pos, 1.0);\n}\n\n",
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
            "inst_name": "_125",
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
            "inst_name": "_133",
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
            "inst_name": "_311",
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
