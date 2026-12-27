{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "deeac43456ac9813a25e83bad4156030f2536224c398b61dff35f80c798ddae5",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6545[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[71];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D height_height_smp;\nlayout(binding = 7) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _10206;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _10206 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10206 = uv;\n    }\n    return _10206;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1830 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1837;\n    if (!_1830)\n    {\n        _1837 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1837 = _1830;\n    }\n    bool _1845;\n    if (!_1837)\n    {\n        _1845 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1845 = _1837;\n    }\n    bool _1852;\n    if (!_1845)\n    {\n        _1852 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1852 = _1845;\n    }\n    bool _1859;\n    if (!_1852)\n    {\n        _1859 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1859 = _1852;\n    }\n    if (_1859)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1869 = vec4(world_pos, 1.0);\n    float _1875 = dot(fa_mesh_fs_params[16], _1869);\n    if (!(_1875 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1897 = vec2(dot(fa_mesh_fs_params[14], _1869), dot(fa_mesh_fs_params[15], _1869)) / vec2(_1875);\n    int _1901 = int(fa_mesh_fs_params[18].x);\n    int _1905 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1905) + clamp(int(floor(((_1897.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1905 - 1)) * _1901)) + clamp(int(floor(((_1897.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1901 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1981 = fa_cluster_texel(param);\n    return ivec2(int(_1981.x), int(_1981.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _8525 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _8528 = fwidth(_8525);\n    bool _8531 = fa_mesh_fs_params[25].y > 0.5;\n    bool _8538;\n    if (!_8531)\n    {\n        _8538 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _8538 = _8531;\n    }\n    if (_8538)\n    {\n        fa_rt_slope = min(1.5 * _8528, 0.100000001490116119384765625 * _8525);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _8553 = fa_cluster_lookup(param);\n    fa_cl_slot = _8553.x;\n    fa_cl_local = _8553.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _9784;\n    if (info.x < 0.0)\n    {\n        _9784 = (-1.0) - info.x;\n    }\n    else\n    {\n        _9784 = info.x;\n    }\n    int _9795 = int(_9784);\n    int param = _9795 + (level >> 1);\n    vec4 _9802 = fa_vt_texel(param);\n    vec2 _9807;\n    if ((level & 1) == 0)\n    {\n        _9807 = _9802.xy;\n    }\n    else\n    {\n        _9807 = _9802.zw;\n    }\n    vec2 _9825 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _9828 = fract(uv);\n    vec2 _9842 = min(floor((_9828 * _9825) * vec2(0.0078125)), ceil(_9825 * vec2(0.0078125)) - vec2(1.0));\n    int _9858 = (int(_9807.x) + (int(_9842.y) * int(_9807.y))) + int(_9842.x);\n    int param_1 = (_9795 + 8) + (_9858 >> 2);\n    vec4 _9866 = fa_vt_texel(param_1);\n    int _9869 = _9858 & 3;\n    float _9873;\n    if (_9869 == 0)\n    {\n        _9873 = _9866.x;\n    }\n    else\n    {\n        float _9881;\n        if (_9869 == 1)\n        {\n            _9881 = _9866.y;\n        }\n        else\n        {\n            float _9889;\n            if (_9869 == 2)\n            {\n                _9889 = _9866.z;\n            }\n            else\n            {\n                _9889 = _9866.w;\n            }\n            _9881 = _9889;\n        }\n        _9873 = _9881;\n    }\n    float _9903 = max(_9873 - 1.0, 0.0);\n    float _9908 = floor(_9903 * 0.000244140625);\n    float _9913 = _9903 - (_9908 * 4096.0);\n    float _9917 = floor(_9913 * 0.015625);\n    vec2 _9933 = max(floor(info.yz * exp2(-_9908)), vec2(1.0));\n    return vec4((((vec2(_9913 - (_9917 * 64.0), _9917) * 136.0) + vec2(4.0)) + clamp((_9828 * _9933) - (min(floor(_9842 * exp2(float(level) - _9908)), ceil(_9933 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _9933 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _9986 = dx * info.yz;\n    vec2 _9991 = dy * info.yz;\n    float _9995 = dot(_9986, _9986);\n    float _9999 = dot(_9991, _9991);\n    float _10020 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10029 = clamp((0.5 * log2(max(max(min(_9995, _9999), max(_9995, _9999) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _10020);\n    float _10032 = floor(_10029);\n    weight = _10029 - _10032;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_10032);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_10032 + 1.0, _10020));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _10059 = dx * tap.zw;\n    vec2 _10064 = dy * tap.zw;\n    float _10072 = max(length(_10059), length(_10064)) * side;\n    float _10076;\n    if (_10072 > 4.0)\n    {\n        _10076 = 4.0 / _10072;\n    }\n    else\n    {\n        _10076 = 1.0;\n    }\n    return vec4(_10059 * _10076, _10064 * _10076);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _10118 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _10124 = min(_10118, vec2(128.0) - _10118);\n    vec3 _10137 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _10145 = bvec3(min(_10124.x, _10124.y) < 2.0);\n    return vec4(vec3(_10145.x ? vec3(0.0).x : _10137.x, _10145.y ? vec3(0.0).y : _10137.y, _10145.z ? vec3(0.0).z : _10137.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _10190 = fa_linear_to_srgb(param);\n        c = _10190;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _10198 = fa_srgb_to_linear(param_1);\n            c = _10198;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _685;\n    if (i.front_facing)\n    {\n        _685 = i.world_normal;\n    }\n    else\n    {\n        _685 = -i.world_normal;\n    }\n    vec3 _709 = normalize(i.world_tangent.xyz - (_685 * dot(_685, i.world_tangent.xyz)));\n    vec3 _736 = normalize(((_709 * m.x) + ((cross(_685, _709) * i.world_tangent.w) * m.y)) + (_685 * m.z));\n    vec3 _739;\n    if (i.front_facing)\n    {\n        _739 = _736;\n    }\n    else\n    {\n        _739 = -_736;\n    }\n    return _739;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _10335 = dFdx(i.uv);\n    vec2 _10339 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[62].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[62];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _10335;\n        vec2 param_3 = _10339;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _10335;\n        vec2 param_9 = _10339;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[62].w;\n        vec4 _10379 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _10335;\n        vec2 param_13 = _10339;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[62].w;\n        vec4 _10390 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _10379.xy, _10379.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _10390.xy, _10390.zw), vec4(param_7));\n        if (fa_mesh_fs_params[62].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[62];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _10449 = fa_tex_fix(param_21, param_22);\n    vec4 _14355 = base_t;\n    _14355.x = _10449.x;\n    _14355.y = _10449.y;\n    _14355.z = _10449.z;\n    base_t = _14355;\n    vec4 _10463 = (_14355 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _14015 = i.world_normal;\n    vec2 _14038 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _10483 = dFdx(i.uv);\n        vec2 _10487 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[63].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[63];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _10483;\n            vec2 param_26 = _10487;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _10483;\n            vec2 param_32 = _10487;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[63].w;\n            vec4 _10526 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _10483;\n            vec2 param_36 = _10487;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[63].w;\n            vec4 _10537 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _10526.xy, _10526.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _10537.xy, _10537.zw), vec4(param_30));\n            if (fa_mesh_fs_params[63].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[63];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _10596 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_10596 * 2.0) - vec3(1.0);\n        bool _10603 = fa_mesh_fs_params[57].w > 0.5;\n        bool _10610;\n        if (_10603)\n        {\n            _10610 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _10610 = _10603;\n        }\n        if (_10610)\n        {\n            _14038 = m.xy;\n        }\n        else\n        {\n            vec3 _10619 = m;\n            vec2 _10621 = _10619.xy * fa_mesh_fs_params[6].x;\n            vec3 _14364 = _10619;\n            _14364.x = _10621.x;\n            _14364.y = _10621.y;\n            m = _14364;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _14364;\n            _14015 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _10635 = dFdx(i.uv);\n    vec2 _10639 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[64].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[64];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _10635;\n        vec2 param_51 = _10639;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _10635;\n        vec2 param_57 = _10639;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[64].w;\n        vec4 _10678 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _10635;\n        vec2 param_61 = _10639;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[64].w;\n        vec4 _10689 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _10678.xy, _10678.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _10689.xy, _10689.zw), vec4(param_55));\n        if (fa_mesh_fs_params[64].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[64];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _10747 = fa_tex_fix(param_69, param_70);\n    vec4 _14368 = mrt;\n    _14368.x = _10747.x;\n    _14368.y = _10747.y;\n    _14368.z = _10747.z;\n    mrt = _14368;\n    vec2 _10771 = dFdx(i.uv);\n    vec2 _10775 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[65];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _10771;\n        vec2 param_74 = _10775;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _10771;\n        vec2 param_80 = _10775;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[65].w;\n        vec4 _10814 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _10771;\n        vec2 param_84 = _10775;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[65].w;\n        vec4 _10825 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _10814.xy, _10814.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _10825.xy, _10825.zw), vec4(param_78));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[65];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _10884 = fa_tex_fix(param_92, param_93);\n    vec2 _10896 = dFdx(i.uv);\n    vec2 _10900 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[66];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _10896;\n        vec2 param_97 = _10900;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _10896;\n        vec2 param_103 = _10900;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[66].w;\n        vec4 _10939 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _10896;\n        vec2 param_107 = _10900;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[66].w;\n        vec4 _10950 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _10939.xy, _10939.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _10950.xy, _10950.zw), vec4(param_101));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[66];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _11014 = fa_tex_fix(param_115, param_116);\n    float _14020 = fa_mesh_fs_params[20].x;\n    float _14021 = fa_mesh_fs_params[20].y;\n    float _14024 = fa_mesh_fs_params[20].z;\n    float _14023 = fa_mesh_fs_params[21].w;\n    float _14026 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _14020 *= _10884.y;\n            _14021 *= _10884.z;\n            _14023 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _14024 *= mrt.x;\n            _14026 *= mrt.w;\n        }\n    }\n    return Surface(_10463.xyz, _10463.w, _14015, clamp(fa_mesh_fs_params[5].x * _10747.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _10747.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_10884.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _11014), _14020, _14021, fa_mesh_fs_params[21].xyz, _14023, _14024, fa_mesh_fs_params[20].w, _14026, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _14038);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= mix(0.5, 1.0, texture(height_height_smp, i.uv).x);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2061 = rect.zw - rect.xy;\n    vec2 _2065 = _2061 * atlas;\n    vec2 _2069 = ddx * _2065;\n    vec2 _2073 = ddy * _2065;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2061), clamp(0.5 * log2(max(max(dot(_2069, _2069), dot(_2073, _2073)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2106 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2113;\n    if (!_2106)\n    {\n        _2113 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2113 = _2106;\n    }\n    if (_2113)\n    {\n        return;\n    }\n    vec3 _2119 = dFdx(world_pos);\n    vec3 _2122 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2126 = fa_cluster_texel(param);\n    int _2130 = int(_2126.w);\n    if (_2130 < 1)\n    {\n        return;\n    }\n    int _2140 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2140;\n    vec4 _2144 = fa_light_texel(param_1);\n    vec2 _2147 = _2144.yz;\n    int _2151 = int(_2144.w);\n    int param_2 = _2140 + 1;\n    vec4 _2156 = fa_light_texel(param_2);\n    float _2157 = _2156.x;\n    int _2163 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2167 = int(_2126.z);\n    vec3 _2432;\n    for (int k = 0; k < _2130; k++)\n    {\n        int _2180 = _2167 + k;\n        int param_3 = _2151 + (_2180 >> 2);\n        int _2197 = (_2140 + 2) + (int(fa_light_texel(param_3)[_2180 & 3]) * 7);\n        int param_4 = _2197 + 6;\n        vec4 _2202 = fa_light_texel(param_4);\n        if (((int(_2202.w + 0.5) >> _2163) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2197;\n        vec4 _2217 = fa_light_texel(param_5);\n        int param_6 = _2197 + 1;\n        vec4 _2222 = fa_light_texel(param_6);\n        int param_7 = _2197 + 2;\n        vec4 _2227 = fa_light_texel(param_7);\n        vec3 _2230 = _2217.xyz;\n        float _2235 = dot(_2230, world_pos) + _2217.w;\n        vec3 _2237 = _2222.xyz;\n        float _2242 = dot(_2237, world_pos) + _2222.w;\n        vec3 _2244 = _2227.xyz;\n        float _2249 = dot(_2244, world_pos) + _2227.w;\n        bool _2254 = abs(_2235) > 0.5;\n        bool _2262;\n        if (!_2254)\n        {\n            _2262 = abs(_2242) > 0.5;\n        }\n        else\n        {\n            _2262 = _2254;\n        }\n        bool _2270;\n        if (!_2262)\n        {\n            _2270 = abs(_2249) > 0.5;\n        }\n        else\n        {\n            _2270 = _2262;\n        }\n        if (_2270)\n        {\n            continue;\n        }\n        float _2285 = clamp(dot(geo_normal, normalize(_2244)) * _2202.z, 0.0, 1.0);\n        if (_2285 <= 0.0)\n        {\n            continue;\n        }\n        float _2305 = (clamp((0.5 - abs(_2249)) * 10.0, 0.0, 1.0) * _2285) * _2202.x;\n        vec2 _2313 = vec2(_2235 + 0.5, 0.5 - _2242);\n        vec2 _2323 = vec2(dot(_2230, _2119), dot(_2237, _2119));\n        vec2 _2333 = vec2(dot(_2230, _2122), dot(_2237, _2122));\n        int param_8 = _2197 + 5;\n        vec4 _2338 = fa_light_texel(param_8);\n        int param_9 = _2197 + 3;\n        vec4 _2343 = fa_light_texel(param_9);\n        int param_10 = _2197 + 4;\n        vec4 _2348 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2338.xyz;\n        bool _2358 = _2343.z > _2343.x;\n        if (_2358)\n        {\n            vec4 param_11 = _2343;\n            vec2 param_12 = _2313;\n            vec2 param_13 = _2147;\n            vec2 param_14 = _2323;\n            vec2 param_15 = _2333;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2157 > 0.5) && (_2157 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2384 = fa_dc_to_linear(param_16);\n                vec4 _14116 = tx;\n                _14116.x = _2384.x;\n                _14116.y = _2384.y;\n                _14116.z = _2384.z;\n                tx = _14116;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2305 * tex_a) * _2338.w, 0.0, 1.0)));\n        if (_2348.z > _2348.x)\n        {\n            vec4 param_17 = _2348;\n            vec2 param_18 = _2313;\n            vec2 param_19 = _2147;\n            vec2 param_20 = _2323;\n            vec2 param_21 = _2333;\n            vec4 _2428 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2157 > 1.5)\n            {\n                vec3 param_22 = _2428.xyz;\n                vec3 _2438 = fa_dc_to_srgb(param_22);\n                _2432 = _2438;\n            }\n            else\n            {\n                _2432 = _2428.xyz;\n            }\n            vec3 _2447 = (_2432 * 2.0) - vec3(1.0);\n            vec2 _2452 = _2447.xy * _2202.y;\n            vec3 _2474 = (normalize(_2230) * _2452.x) + (normalize(_2237) * _2452.y);\n            vec3 _2477 = normalize(normal);\n            normal = normalize(mix(_2477, normalize((_2477 * max(_2447.z, 0.0500000007450580596923828125)) + (_2474 - (_2477 * dot(_2477, _2474)))), vec3(clamp(_2305 * (_2358 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _11343 = ix < org.x;\n    bool _11352;\n    if (!_11343)\n    {\n        _11352 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11352 = _11343;\n    }\n    bool _11360;\n    if (!_11352)\n    {\n        _11360 = iz < org.y;\n    }\n    else\n    {\n        _11360 = _11352;\n    }\n    bool _11369;\n    if (!_11360)\n    {\n        _11369 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11369 = _11360;\n    }\n    if (_11369)\n    {\n        return 0.0;\n    }\n    int _11379 = ((ix & 31) * 32) + (iz & 31);\n    int _11384 = base + (_11379 >> 2);\n    vec4 _11395 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_11384 & 1023, _11384 >> 10), 0);\n    int _11398 = _11379 & 3;\n    float _11402;\n    if (_11398 == 0)\n    {\n        _11402 = _11395.x;\n    }\n    else\n    {\n        float _11410;\n        if (_11398 == 1)\n        {\n            _11410 = _11395.y;\n        }\n        else\n        {\n            float _11418;\n            if (_11398 == 2)\n            {\n                _11418 = _11395.z;\n            }\n            else\n            {\n                _11418 = _11395.w;\n            }\n            _11410 = _11418;\n        }\n        _11402 = _11410;\n    }\n    return float(y < (_11402 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[67].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _11448 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _11453 = _11448.xz - vec2(0.5);\n    vec2 _11456 = floor(_11453);\n    vec2 _11460 = _11453 - _11456;\n    int _11464 = int(_11456.x);\n    int _11468 = int(_11456.y);\n    int _11472 = int(fa_mesh_fs_params[67].x);\n    ivec2 _11480 = ivec2(int(fa_mesh_fs_params[67].y), int(fa_mesh_fs_params[67].z));\n    int param = _11464;\n    int param_1 = _11468;\n    float _11488 = _11448.y;\n    float param_2 = _11488;\n    int param_3 = _11472;\n    ivec2 param_4 = _11480;\n    int _11496 = _11464 + 1;\n    int param_5 = _11496;\n    int param_6 = _11468;\n    float param_7 = _11488;\n    int param_8 = _11472;\n    ivec2 param_9 = _11480;\n    int _11510 = _11468 + 1;\n    int param_10 = _11464;\n    int param_11 = _11510;\n    float param_12 = _11488;\n    int param_13 = _11472;\n    ivec2 param_14 = _11480;\n    int param_15 = _11496;\n    int param_16 = _11510;\n    float param_17 = _11488;\n    int param_18 = _11472;\n    ivec2 param_19 = _11480;\n    float _11540 = _11460.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _11540), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _11540), _11460.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[68].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _11130 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _11140 = _11130 + vec3(dot(_11130, _11130.yzx + vec3(33.3300018310546875)));\n    return fract((_11140.x + _11140.y) * _11140.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _11154 = floor(p);\n    vec2 _11157 = fract(p);\n    vec2 _11165 = (_11157 * _11157) * (vec2(3.0) - (_11157 * 2.0));\n    vec2 _11170 = mod(_11154, vec2(period));\n    vec2 _11177 = mod(_11154 + vec2(1.0), vec2(period));\n    vec2 param = _11170;\n    vec2 param_1 = vec2(_11177.x, _11170.y);\n    float _11189 = _11165.x;\n    vec2 param_2 = vec2(_11170.x, _11177.y);\n    vec2 param_3 = _11177;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _11189), mix(fa_hash21(param_2), fa_hash21(param_3), _11189), _11165.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _11232 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_11232 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _11240 = xz * 3.0;\n    vec2 _11246 = mod(floor(_11240), vec2(3840.0));\n    vec2 param = _11246 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _11264 = fract(_11240) - vec2(0.5);\n    vec2 param_1 = _11246 + vec2(3.0);\n    vec2 param_2 = _11246 + vec2(29.0);\n    vec2 _11282 = _11264 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _11246 + vec2(17.0);\n    float _11294 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _11297 = length(_11282);\n    float _11302 = _11297 - (_11294 * 0.3499999940395355224609375);\n    return (_11282 / vec2(max(_11297, 9.9999997473787516355514526367188e-05))) * ((sin(_11302 * 70.0) * (((1.0 - _11294) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_11302)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_11264.x), abs(_11264.y))))) * _11232);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _11556 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _11556;\n    float _11560 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _11560;\n    float _11564 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _11564;\n    if (((_11556 <= 0.0) && (_11560 <= 0.0)) && (_11564 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _11582 = 1.0 - fa_shelter(param);\n    float _11584 = wet;\n    float _11585 = _11584 * _11582;\n    wet = _11585;\n    float _11587 = snow;\n    float _11588 = _11587 * _11582;\n    snow = _11588;\n    float _11590 = pud;\n    float _11591 = _11590 * _11582;\n    pud = _11591;\n    if (((_11585 <= 0.0) && (_11588 <= 0.0)) && (_11591 <= 0.0))\n    {\n        return;\n    }\n    vec3 _11606 = s.normal;\n    float _11610 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_11606).y);\n    float _11613 = s.metallic;\n    float _11615 = 1.0 - clamp(_11613, 0.0, 1.0);\n    float _11619 = 1.0 - _11610;\n    float _11620 = wet * _11619;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _11620) * _11615));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _11620);\n    float _11643 = (0.300000011920928955078125 * _11620) * _11615;\n    if (_11643 > s.clearcoat)\n    {\n        s.clearcoat = _11643;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _11656;\n    if (pud > 0.0)\n    {\n        _11656 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _11656 = 0.0;\n    }\n    if (_11656 > 0.0)\n    {\n        vec2 _11674 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _11674 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_11674 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _11707 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _11656) * _11619;\n        if (_11707 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_11707));\n            float _11722 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_11722 > 0.0)\n            {\n                vec2 param_5 = _11674;\n                float param_6 = _11722;\n                float param_7 = fa_footprint;\n                vec2 _11734 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_11734.x, 0.0, _11734.y) * _11707);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _11707));\n            s.metallic *= (1.0 - _11707);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _11707);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _11707);\n            s.clearcoat = max(s.clearcoat, _11707);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_11610 * 0.949999988079071044921875));\n    s.metallic *= _11619;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _11610);\n    s.clearcoat *= _11619;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6470 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6478 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6481 = int(_6470);\n    int _6484 = int(_6478);\n    float _6494 = _6478 - float(_6484);\n    int _6549 = (_6481 * 9) + _6484;\n    int _6569 = ((_6481 + 1) * 9) + _6484;\n    return mix(mix(_6545[_6549], _6545[_6549 + 1], _6494), mix(_6545[_6569], _6545[_6569 + 1], _6494), _6470 - float(_6481));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _13924 = false;\n    float _13925 = 1.0;\n    float _13926 = 1.0;\n    float _13927 = 1.0;\n    float _13928 = 0.0;\n    float _13929 = 0.0;\n    float _13930 = 0.0;\n    float _13931 = 0.0;\n    float _13933 = 1.0;\n    bool _13934 = false;\n    vec3 _13935 = vec3(0.0);\n    float _13936 = 1.0;\n    float _13937 = 1.0;\n    float _13938 = 1.0;\n    float _13939 = 0.0;\n    float _13940 = 0.0;\n    vec3 _13941 = vec3(1.0, 0.0, 0.0);\n    vec3 _13942 = vec3(0.0, 0.0, 1.0);\n    float _13943 = 1.0;\n    float _13944 = 1.0;\n    bool _13945 = false;\n    float _13946 = 0.0;\n    vec3 _13947 = vec3(1.0, 0.0, 0.0);\n    float _13948 = 0.0;\n    float _13949 = 0.0;\n    vec3 _13950 = vec3(1.0);\n    float _13951 = 0.0;\n    float _6628 = clamp(s.specular, 0.0, 1.0);\n    float _6632 = clamp(s.ior, 1.0, 3.0);\n    bool _6637 = (_6628 != 1.0) || (_6632 != 1.5);\n    bool _6645;\n    if (!_6637)\n    {\n        _6645 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6645 = _6637;\n    }\n    if (_6645)\n    {\n        float _6653 = (_6632 - 1.0) / (_6632 + 1.0);\n        f0 = mix(min(vec3(_6653 * _6653) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6628, s.albedo, vec3(metallic));\n        _13925 = mix(_6628, 1.0, metallic);\n        _13924 = true;\n    }\n    float _6680 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6680 > 0.0)\n    {\n        float _6688 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13928 = _6680;\n        _13929 = _6688;\n        float _6695 = _6688 * _6688;\n        _13930 = _6695;\n        _13931 = _6695 * _6695;\n        float _6707 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13933 = _6707;\n        _13926 = 1.0 - (_6680 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6707, 0.0, 1.0), 5.0))));\n        _13924 = true;\n    }\n    vec3 _6726 = max(s.sheen_color, vec3(0.0));\n    float _6735 = max(_6726.x, max(_6726.y, _6726.z));\n    if (_6735 > 0.0)\n    {\n        float _6743 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13934 = true;\n        _13935 = _6726;\n        _13936 = _6743;\n        _13937 = _6743 * _6743;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6743;\n        float _6760 = fa_sheen_albedo(param, param_1);\n        _13939 = _6760;\n        _13938 = 1.0 - min(_6735 * _6760, 1.0);\n        _13924 = true;\n    }\n    _13927 = _13926 * _13938;\n    float _6779 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6779 != 0.0)\n    {\n        vec3 _6794 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6794;\n        if (dot(_6794, _6794) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6806 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6806.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6806.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6806.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6810 = t;\n        vec3 _6811 = normalize(_6810);\n        t = _6811;\n        vec3 _6836 = normalize((_6811 * cos(s.anisotropy_rotation)) + ((cross(n, _6811) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _13941 = _6836;\n        _13942 = cross(n, _6836);\n        float _6846 = roughness * roughness;\n        float _6852 = mix(_6846, 1.0, _6779 * _6779);\n        bool _6854 = _6779 > 0.0;\n        _13943 = _6854 ? _6852 : _6846;\n        _13944 = _6854 ? _6846 : _6852;\n        _13940 = _6779;\n        _13924 = true;\n    }\n    float _6871 = clamp(s.hair, 0.0, 1.0);\n    if (_6871 > 0.0)\n    {\n        vec3 _6886 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6886;\n        if (dot(_6886, _6886) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6897 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6897.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6897.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6897.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6901 = t_1;\n        vec3 _6902 = normalize(_6901);\n        t_1 = _6902;\n        vec3 _6911 = cross(n, _6902) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13947 = normalize((t_1 * s.hair_flow.x) + (_6911 * s.hair_flow.y));\n        }\n        else\n        {\n            _13947 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6911 * sin(s.anisotropy_rotation)));\n        }\n        _13945 = true;\n        _13946 = _6871;\n        _13948 = clamp(s.hair_shift, -1.0, 1.0);\n        _13949 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13950 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _13951 = clamp(s.hair_wrap, 0.0, 1.0) * _6871;\n        _13924 = true;\n    }\n    return FaLayers(_13924, _13925, _13926, _13927, _13928, _13929, _13930, _13931, i.world_normal, _13933, _13934, _13935, _13936, _13937, _13938, _13939, _13940, _13941, _13942, _13943, _13944, _13945, _13946, _13947, _13948, _13949, _13950, _13951);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5630 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5630;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6282 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6287 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6282 > 0.0005000000237487256526947021484375)\n    {\n        if (_6287)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6282;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6282;\n        }\n    }\n    bool _6337 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6337)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6368 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6368)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6287 || _6337) || _6368)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5650 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5653 = _5650.x;\n    float _5655 = _5650.z;\n    vec2 e = vec2(_5653, _5655);\n    if (_5650.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5655)) * ((_5653 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5653)) * ((_5655 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _11822 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _11827 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _11832 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _11837 = fa_light_texel(param_3);\n    bool _11840 = _11837.z < 0.5;\n    bool _11848;\n    if (!_11840)\n    {\n        _11848 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _11848 = _11840;\n    }\n    if (_11848)\n    {\n        return vec3(0.0);\n    }\n    float _11855 = max(_11822.w, 9.9999997473787516355514526367188e-05);\n    vec3 _11858 = _11827.xyz;\n    vec3 _11862 = _11822.xyz;\n    vec3 _11866 = (fa_world_pos - _11862) / vec3(_11855);\n    vec3 _11875 = min(_11866 + vec3(0.5), (_11858 - vec3(0.5)) - _11866);\n    float _11884 = min(_11875.x, min(_11875.y, _11875.z));\n    if (!(_11884 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _11899 = _11858 - vec3(1.0);\n    vec3 _11900 = clamp(_11866, vec3(0.0), _11899);\n    vec3 _11908 = min(floor(_11900), max(_11858 - vec3(2.0), vec3(0.0)));\n    vec3 _11912 = _11900 - _11908;\n    vec3 _11923 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _11855));\n    int _11928 = int(_11832.y + 0.5);\n    float _11933 = 0.3257350027561187744140625 * n.y;\n    float _11937 = 0.3257350027561187744140625 * n.z;\n    float _11941 = 0.3257350027561187744140625 * n.x;\n    float _11948 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11955 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11964 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11971 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11984 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _11991 = 8 + int(_11837.w);\n    float _12018;\n    float _12031;\n    float _12045;\n    for (int k = 0; k < _11991; k++)\n    {\n        float _12004 = float(k & 1);\n        float _12008 = float((k >> 1) & 1);\n        float _12012 = float((k >> 2) & 1);\n        if (_12004 > 0.5)\n        {\n            _12018 = _11912.x;\n        }\n        else\n        {\n            _12018 = 1.0 - _11912.x;\n        }\n        if (_12008 > 0.5)\n        {\n            _12031 = _11912.y;\n        }\n        else\n        {\n            _12031 = 1.0 - _11912.y;\n        }\n        if (_12012 > 0.5)\n        {\n            _12045 = _11912.z;\n        }\n        else\n        {\n            _12045 = 1.0 - _11912.z;\n        }\n        float _12055 = (_12018 * _12031) * _12045;\n        if (!(_12055 > 0.0))\n        {\n            continue;\n        }\n        vec3 _12068 = min(_11908 + vec3(_12004, _12008, _12012), _11899);\n        int _12088 = int(((_11832.x + _12068.x) + (_11827.x * (_12068.y + (_11827.y * _12068.z)))) + 0.5);\n        vec2 _12102 = vec2(float(_12088 % _11928) * 10.0, 1024.0 + (float(_12088 / _11928) * 11.0));\n        vec2 param_4 = _12102 + vec2(9.5, 10.5);\n        vec4 _12110 = fa_gi_fetch(param_4);\n        bool _12113 = _12110.y < 0.5;\n        bool _12122;\n        if (!_12113)\n        {\n            _12122 = _12110.x > _11837.y;\n        }\n        else\n        {\n            _12122 = _12113;\n        }\n        if (_12122)\n        {\n            continue;\n        }\n        vec3 _12134 = _11923 - (_11862 + (_12068 * _11855));\n        float _12137 = length(_12134);\n        vec3 _12143 = _12134 / vec3(max(_12137, 9.9999997473787516355514526367188e-05));\n        float _12153 = max(9.9999997473787516355514526367188e-05, (dot(-_12143, n) + 1.0) * 0.5);\n        float w = _12055 * (_12153 * _12153);\n        vec3 param_5 = _12143;\n        vec2 param_6 = (_12102 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _12172 = fa_gi_fetch(param_6);\n        float _12179 = _12137 / max(_11832.z, 9.9999997473787516355514526367188e-05);\n        float _12182 = _12172.x;\n        if (_12179 > _12182)\n        {\n            float _12195 = max(_12172.y - (_12182 * _12182), 0.0);\n            float _12200 = _12179 - _12182;\n            float _12209 = _12195 / max(_12195 + (_12200 * _12200), 9.9999999600419720025001879548654e-13);\n            w *= ((_12209 * _12209) * _12209);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _12102 + vec2(0.5, 10.5);\n        vec2 param_8 = _12102 + vec2(1.5, 10.5);\n        vec2 param_9 = _12102 + vec2(2.5, 10.5);\n        vec2 param_10 = _12102 + vec2(3.5, 10.5);\n        vec2 param_11 = _12102 + vec2(4.5, 10.5);\n        vec2 param_12 = _12102 + vec2(5.5, 10.5);\n        vec2 param_13 = _12102 + vec2(6.5, 10.5);\n        vec2 param_14 = _12102 + vec2(7.5, 10.5);\n        vec2 param_15 = _12102 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _11933)) + (fa_gi_fetch(param_9).xyz * _11937)) + (fa_gi_fetch(param_10).xyz * _11941)) + (fa_gi_fetch(param_11).xyz * _11948)) + (fa_gi_fetch(param_12).xyz * _11955)) + (fa_gi_fetch(param_13).xyz * _11964)) + (fa_gi_fetch(param_14).xyz * _11971)) + (fa_gi_fetch(param_15).xyz * _11984)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_11884 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _12333;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _12333 = _11837.x;\n    }\n    else\n    {\n        _12333 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_11832.w * _12333);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _12354 = fa_mesh_fs_params[70].x > 0.0;\n    bool _12362;\n    if (_12354)\n    {\n        _12362 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _12362 = _12354;\n    }\n    vec4 _12363;\n    if (_12362)\n    {\n        _12363 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _12363 = fa_mesh_fs_params[0];\n    }\n    vec3 _12375 = normalize(_12363.xyz - fa_world_pos);\n    int _12380 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _12385 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _12385) && (k < 8); k++)\n    {\n        int param = _12380 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _12375;\n        vec3 _12410 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12415 = param_3 * left;\n        acc += (_12410 * _12415);\n        left -= _12415;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _12444 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _12444;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _12485 = vec4(fa_world_pos, 1.0);\n        vec2 _12504 = vec2(dot(fa_mesh_fs_params[26], _12485), dot(fa_mesh_fs_params[27], _12485)) / vec2(max(dot(fa_mesh_fs_params[28], _12485), 9.9999997473787516355514526367188e-05));\n        float _12513;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _12513 = (_12504.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _12513 = 0.5 - (_12504.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_12504.x * 0.5) + 0.5, _12513) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8458;\n    if (fa_lm.z > 0.5)\n    {\n        _8458 = 0.0;\n    }\n    else\n    {\n        _8458 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _8471 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_8458 >= 1.0) && (!_8471))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _8486 = fa_light_texel(param_1);\n    bool _8501;\n    if (_8471)\n    {\n        _8501 = (int(_8486.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _8501 = _8471;\n    }\n    if (_8501)\n    {\n        return 0.0;\n    }\n    bool _8506 = _8458 < 1.0;\n    bool _8512;\n    if (_8506)\n    {\n        _8512 = _8486.w > 0.5;\n    }\n    else\n    {\n        _8512 = _8506;\n    }\n    return _8512 ? _8458 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _8767 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _8773;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _8773 = normalize(_8767);\n    }\n    else\n    {\n        _8773 = normalize(_8767 - world_pos);\n    }\n    vec3 _8788;\n    if (dot(gn, _8773) < 0.0)\n    {\n        _8788 = -gn;\n    }\n    else\n    {\n        _8788 = gn;\n    }\n    return _8788;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1056 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1069 = (c - (ru * hx)) - p;\n        vec3 _1075 = ru * (2.0 * hx);\n        float _1081 = max(dot(_1075, _1075), 9.9999999392252902907785028219223e-09);\n        float _1085 = dot(_1069, _1075);\n        float t = clamp((-_1085) / _1081, 0.0, 1.0);\n        if (_1056)\n        {\n            float _1100 = dot(r, _1075);\n            float _1106 = _1081 - (_1100 * _1100);\n            if (abs(_1106) > (9.9999997473787516355514526367188e-06 * _1081))\n            {\n                t = clamp(((dot(r, _1069) * _1100) - _1085) / _1106, 0.0, 1.0);\n            }\n        }\n        return (p + _1069) + (_1075 * t);\n    }\n    vec3 q = p;\n    float _1138 = dot(r, axis);\n    bool _1146;\n    if (_1056)\n    {\n        _1146 = abs(_1138) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1146 = _1056;\n    }\n    if (_1146)\n    {\n        float _1156 = dot(c - p, axis) / _1138;\n        if (_1156 > 0.0)\n        {\n            q = p + (r * _1156);\n        }\n    }\n    vec3 _1169 = q - c;\n    vec2 xy = vec2(dot(_1169, ru), dot(_1169, uu));\n    if (shape > 0.5)\n    {\n        float _1184 = length(xy);\n        if (_1184 > hx)\n        {\n            xy *= (hx / _1184);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _751 = abs(d);\n    float _753 = _751.x;\n    float _755 = _751.y;\n    bool _756 = _753 >= _755;\n    bool _764;\n    if (_756)\n    {\n        _764 = _753 >= _751.z;\n    }\n    else\n    {\n        _764 = _756;\n    }\n    int _765;\n    if (_764)\n    {\n        _765 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _779;\n        if (_755 >= _751.z)\n        {\n            _779 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _779 = (d.z > 0.0) ? 4 : 5;\n        }\n        _765 = _779;\n    }\n    return _765;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _975 = dot(d, right);\n    float _979 = dot(d, up);\n    float _990;\n    if (((_975 * _975) + (_979 * _979)) > 1.0000000133514319600180897396058e-10)\n    {\n        _990 = atan(_979, _975) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _990 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_990 - floor(_990)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1222 = fa_light_base(param);\n    bool _1226 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1222;\n    vec4 _1230 = fa_light_texel(param_1);\n    int param_2 = _1222 + 1;\n    vec4 _1235 = fa_light_texel(param_2);\n    float _1238 = _1235.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1250 = _1226 && (_1238 > 2.5);\n    fa_light_is_area = _1250;\n    bool _1252 = _1238 < 0.5;\n    vec3 l;\n    if (_1252)\n    {\n        l = normalize(_1230.xyz);\n        if (_1226)\n        {\n            int param_3 = _1222 + 6;\n            vec4 _1266 = fa_light_texel(param_3);\n            if (_1266.z > 0.5)\n            {\n                int param_4 = _1222 + 4;\n                vec4 _1276 = fa_light_texel(param_4);\n                int param_5 = _1222 + 5;\n                vec4 _1281 = fa_light_texel(param_5);\n                vec2 param_6 = _1266.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1276.xyz) * _1276.w, (-dot(world_pos, _1281.xyz)) * _1281.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1311 = _1230.xyz;\n        vec3 _1313 = _1311 - world_pos;\n        vec3 to_light = _1313;\n        float _1316 = length(_1313);\n        float reach = _1316;\n        bool front = true;\n        if (_1250)\n        {\n            int param_8 = _1222 + 7;\n            reach = max(_1316 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1222 + 4;\n            vec4 _1340 = fa_light_texel(param_9);\n            int param_10 = _1222 + 5;\n            vec4 _1345 = fa_light_texel(param_10);\n            int param_11 = _1222 + 6;\n            vec4 _1350 = fa_light_texel(param_11);\n            float _1351 = _1350.w;\n            int param_12 = _1222 + 2;\n            vec3 _1358 = normalize(fa_light_texel(param_12).xyz);\n            bool _1360 = _1351 > 1.5;\n            bool _1368;\n            if (!_1360)\n            {\n                _1368 = dot(_1358, to_light) < 0.0;\n            }\n            else\n            {\n                _1368 = _1360;\n            }\n            front = _1368;\n            vec3 r = vec3(0.0);\n            bool _1375 = fa_mesh_fs_params[70].x > 0.0;\n            bool _1386;\n            if (_1375)\n            {\n                _1386 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n            }\n            else\n            {\n                _1386 = _1375;\n            }\n            vec4 _1387;\n            if (_1386)\n            {\n                _1387 = fa_mesh_fs_params[69];\n            }\n            else\n            {\n                _1387 = fa_mesh_fs_params[0];\n            }\n            vec3 _1400 = _1387.xyz - world_pos;\n            bool _1404 = dot(n, n) > 0.5;\n            bool _1412;\n            if (_1404)\n            {\n                _1412 = dot(_1400, _1400) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1412 = _1404;\n            }\n            if (_1412)\n            {\n                r = reflect(-normalize(_1400), normalize(n));\n            }\n            vec3 param_13 = _1311;\n            vec3 param_14 = _1358;\n            vec3 param_15 = _1340.xyz;\n            vec3 param_16 = _1345.xyz;\n            float param_17 = _1340.w;\n            float param_18 = _1345.w;\n            float param_19 = _1351;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1448 = length(to_light);\n        dist = _1448;\n        l = to_light / vec3(max(_1448, 9.9999997473787516355514526367188e-05));\n        float _1462 = reach / max(_1230.w, 0.001000000047497451305389404296875);\n        float _1468 = clamp(1.0 - (_1462 * _1462), 0.0, 1.0);\n        float _1470;\n        if (front)\n        {\n            _1470 = _1468 * _1468;\n        }\n        else\n        {\n            _1470 = 0.0;\n        }\n        atten = _1470;\n        bool _1481 = _1238 < 2.5;\n        if ((_1238 > 1.5) && _1481)\n        {\n            int param_22 = _1222 + 2;\n            vec4 _1489 = fa_light_texel(param_22);\n            float _1499 = _1489.w;\n            int param_23 = _1222 + 3;\n            vec4 _1504 = fa_light_texel(param_23);\n            float _1505 = _1504.x;\n            float cos_inner = _1505;\n            if (_1505 > 1.5)\n            {\n                cos_inner = mix(_1499, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1499, cos_inner, dot(-l, normalize(_1489.xyz)));\n        }\n        if (_1226 && (_1238 < 1.5))\n        {\n            int param_24 = _1222 + 6;\n            vec4 _1529 = fa_light_texel(param_24);\n            if (_1529.z > 0.5)\n            {\n                vec3 _1537 = -to_light;\n                int param_25 = _1222 + 4;\n                int param_26 = _1222 + 5;\n                vec3 _1551 = fa_light_texel(param_25).xyz;\n                vec3 _1555 = fa_light_texel(param_26).xyz;\n                vec3 _1564 = vec3(dot(_1537, _1551), dot(_1537, _1555), dot(_1537, cross(_1551, _1555)));\n                vec3 param_27 = _1564;\n                int _1568 = fa_cube_face(param_27);\n                int param_28 = _1568;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1595 = vec2(dot(_1564, cross(param_29, param_30)), dot(_1564, param_30)) / vec2(max(dot(_1564, param_29), 9.9999997473787516355514526367188e-05));\n                int _1599 = _1568 / 3;\n                vec2 param_31 = _1529.xy + (vec2(float(_1568 - (_1599 * 3)), float(_1599)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1595.x), 0.5 - (0.5 * _1595.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1222 + 7;\n            vec4 _1629 = fa_light_texel(param_33);\n            if (_1629.z > 0.5)\n            {\n                int param_34 = _1222 + 2;\n                int param_35 = _1222 + 4;\n                int param_36 = _1222 + 5;\n                vec2 param_37 = _1629.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1226 && _1481)\n            {\n                int param_42 = _1222 + 6;\n                vec4 _1676 = fa_light_texel(param_42);\n                int param_43 = _1222 + 7;\n                vec4 _1681 = fa_light_texel(param_43);\n                bool _1684 = _1676.z > 0.5;\n                bool _1691;\n                if (!_1684)\n                {\n                    _1691 = _1681.z > 0.5;\n                }\n                else\n                {\n                    _1691 = _1684;\n                }\n                if (_1691)\n                {\n                    int param_44 = _1222 + 2;\n                    vec4 _1698 = fa_light_texel(param_44);\n                    vec3 _1702 = normalize(_1698.xyz);\n                    int param_45 = _1222 + 4;\n                    vec4 _1707 = fa_light_texel(param_45);\n                    int param_46 = _1222 + 5;\n                    vec4 _1712 = fa_light_texel(param_46);\n                    if (_1684)\n                    {\n                        vec3 _1720 = -to_light;\n                        float _1727 = _1698.w;\n                        float _1743 = 0.5 / max(dot(_1720, _1702) * (sqrt(max(1.0 - (_1727 * _1727), 0.0)) / max(_1727, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1676.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1720, _1707.xyz) * _1743), 0.5 - (dot(_1720, _1712.xyz) * _1743));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1681.z > 0.5)\n                    {\n                        vec2 param_49 = _1681.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1702;\n                        vec3 param_52 = _1707.xyz;\n                        vec3 param_53 = _1712.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _13912 = _1235.xyz * atten;\n    if (_1226)\n    {\n        _13912 *= fa_light_tint;\n    }\n    int _1812;\n    if (_1252)\n    {\n        _1812 = 0;\n    }\n    else\n    {\n        _1812 = ((_1238 > 1.5) && (_1238 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _13912, atten, 1.0, dist, _1812);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2556;\n    if (i == 0)\n    {\n        _2556 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2574;\n        if (i == 1)\n        {\n            _2574 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2582;\n            if (i == 2)\n            {\n                _2582 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2582 = fa_shadows[24].w;\n            }\n            _2574 = _2582;\n        }\n        _2556 = _2574;\n    }\n    return _2556;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3025 = fa_vsm_texel(param);\n    int _3028 = entry & 3;\n    float _3031;\n    if (_3028 == 0)\n    {\n        _3031 = _3025.x;\n    }\n    else\n    {\n        float _3039;\n        if (_3028 == 1)\n        {\n            _3039 = _3025.y;\n        }\n        else\n        {\n            float _3047;\n            if (_3028 == 2)\n            {\n                _3047 = _3025.z;\n            }\n            else\n            {\n                _3047 = _3025.w;\n            }\n            _3039 = _3047;\n        }\n        _3031 = _3039;\n    }\n    return _3031;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3074 = 0.125 * exp2(float(level));\n    float _3080 = exp2(float(got - level));\n    float _3103 = _3074 * _3080;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3074)) + vec2(0.5))) / vec2(_3080)) * _3103), _3103, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3122 = 0.125 * exp2(float(level));\n    vec2 _3131 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3122));\n    float _3133 = _3131.x;\n    bool _3134 = _3133 < 0.0;\n    bool _3141;\n    if (!_3134)\n    {\n        _3141 = _3131.y < 0.0;\n    }\n    else\n    {\n        _3141 = _3134;\n    }\n    bool _3148;\n    if (!_3141)\n    {\n        _3148 = _3133 >= 64.0;\n    }\n    else\n    {\n        _3148 = _3141;\n    }\n    bool _3155;\n    if (!_3148)\n    {\n        _3155 = _3131.y >= 64.0;\n    }\n    else\n    {\n        _3155 = _3148;\n    }\n    if (_3155)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3171 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3131)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3171.y * 64) + _3171.x;\n    float _3183 = fa_vsm_entry(param, param_1);\n    if (_3183 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3195 = (int(_3183 + 0.5) >> 14) & 15;\n    if (_3195 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3195;\n        vec2 param_4 = _3131;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3183);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3131 * _3122), _3122, _3183);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3232 = int(found.w + 0.5);\n    int _3240 = (_3232 & 16383) - 1;\n    int _3246 = int(fa_shadows[44].w + 0.5);\n    float _3250 = found.z * 0.0078125;\n    float _3255;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3255 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3255 = found.z * 0.01171875;\n    }\n    float _3268 = _3255 * b.z;\n    int _3294 = _3240 / _3246;\n    vec2 _3305 = vec2(float(_3240 - (_3294 * _3246)), float(_3294)) * 136.0;\n    uv = ((_3305 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3268)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3305 + vec2(0.5)) / fa_shadows[46].xy, (_3305 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3339 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3344;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3344 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3344 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3268)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3344 * (1.0 + (0.5 * b.w))) / _3339), _3250, _3339, ((_3250 * min(b.w, 3.0)) * 0.5) / _3339);\n    fa_vsm_fresh = float(_3232 >> 18);\n    return (_3232 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2872 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2877 = clamp(dot(n, l), 0.0, 1.0);\n    float _2883 = sqrt(1.0 - (_2877 * _2877));\n    float _2891 = min(_2883 / max(_2877, 0.20000000298023223876953125), 4.0);\n    float _2896;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2896 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2896 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2921 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2896 * _2883)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2921.xy;\n    z = vec4(0.0);\n    float _2929 = _2921.x;\n    bool _2932 = _2929 < rect.x;\n    bool _2941;\n    if (!_2932)\n    {\n        _2941 = _2929 > rect.z;\n    }\n    else\n    {\n        _2941 = _2932;\n    }\n    bool _2950;\n    if (!_2941)\n    {\n        _2950 = _2921.y < rect.y;\n    }\n    else\n    {\n        _2950 = _2941;\n    }\n    bool _2959;\n    if (!_2950)\n    {\n        _2959 = _2921.y > rect.w;\n    }\n    else\n    {\n        _2959 = _2950;\n    }\n    bool _2966;\n    if (!_2959)\n    {\n        _2966 = _2921.z > 1.0;\n    }\n    else\n    {\n        _2966 = _2959;\n    }\n    if (_2966)\n    {\n        return false;\n    }\n    float _2975;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2975 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2975 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2921.z - ((_2975 * (1.0 + (0.5 * _2891))) / _2872), fa_shadows[ci * 1 + 20].x, _2872, ((fa_shadows[ci * 1 + 20].x * min(_2891, 3.0)) * 0.5) / _2872);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2615 = fa_shadow_depth(param, param_1);\n    float _2619;\n    if (conv.x < 0.5)\n    {\n        _2619 = _2615;\n    }\n    else\n    {\n        _2619 = (conv.y * conv.z) / (conv.z - (_2615 * (conv.z - conv.y)));\n    }\n    return _2619;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2517;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[70].x)\n    {\n        _2517 = fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _2517 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2517, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2665 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2671 = vec2(cos(_2665), sin(_2665));\n    vec2 dir = _2671;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2680;\n        if (k < 0.0)\n        {\n            _2680 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2680 = k;\n        }\n        float _2703 = clamp((_2680 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2721 = sqrt((float(i) + 0.5) * 0.0625) * _2703;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2721));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2735 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2735 < (zr - (_2721 * plane)))\n            {\n                sum += _2735;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2763 = sum / cnt;\n        float _2773;\n        if (k < 0.0)\n        {\n            _2773 = (-k) / max(_2763, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2773 = k;\n        }\n        fa_shadow_want = ((max(zr - _2763, 0.0) * unit) * _2773) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2671;\n    }\n    float lit = 0.0;\n    int _2807 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2807; i_1++)\n    {\n        float _2826 = sqrt((float(i_1) + 0.5) / float(_2807)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2826));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2826 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2807);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4328 = int(fa_shadows[25].x + 0.5);\n    if (_4328 < 1)\n    {\n        return 1.0;\n    }\n    bool _4337 = fa_shadows[29].y > 0.5;\n    float _4347 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4350;\n    if (_4337)\n    {\n        _4350 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4328 - 1;\n        _4350 = fa_shadow_split_at(param);\n    }\n    if (_4347 > _4350)\n    {\n        return 1.0;\n    }\n    int _4372 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4337)\n    {\n        int _4389 = int(fa_shadows[45].w + 0.5);\n        float _4404 = log2(max(((fa_shadows[45].x * _4347) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4409 = clamp(int(floor(_4404)), 0, _4389);\n        own = _4409;\n        if (((fa_shadows[25].y > 0.0) && (_4404 > 0.0)) && (_4409 < _4389))\n        {\n            t = clamp((fract(_4404) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4434 = (_4372 == 2) && (own < _4389);\n        wide = _4434;\n        int _4436;\n        if (_4434)\n        {\n            _4436 = min((own + 2), _4389);\n        }\n        else\n        {\n            _4436 = own;\n        }\n        m = _4436;\n        end = _4389 + 1;\n        tries = _4389 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4452 = _4328 > 1;\n        bool _4459;\n        if (_4452)\n        {\n            _4459 = _4347 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4459 = _4452;\n        }\n        if (_4459)\n        {\n            m = 1;\n        }\n        bool _4463 = _4328 > 2;\n        bool _4470;\n        if (_4463)\n        {\n            _4470 = _4347 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4470 = _4463;\n        }\n        if (_4470)\n        {\n            m = 2;\n        }\n        bool _4474 = _4328 > 3;\n        bool _4481;\n        if (_4474)\n        {\n            _4481 = _4347 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4481 = _4474;\n        }\n        if (_4481)\n        {\n            m = 3;\n        }\n        int _4485 = min(_4328, 4);\n        end = _4485;\n        tries = _4485;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4337)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4521 = clamp(dot(n, l), 0.0, 1.0);\n        float _4527 = sqrt(1.0 - (_4521 * _4521));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4527, min(_4527 / max(_4521, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4620;\n    int _4691;\n    float _4719;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4337)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4574 = fa_vsm_page_at(param_1, param_2);\n            float _4576 = _4574.w;\n            bool _4577 = _4576 >= 0.0;\n            has = _4577;\n            none = (_4576 > (-1.5)) && (!_4577);\n            if (_4577)\n            {\n                vec4 param_3 = _4574;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4597 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4597;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4613 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4613;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4620 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4620 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4372;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4620;\n            float _4662 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4662;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4691 = end;\n            }\n            else\n            {\n                _4691 = m + 1;\n            }\n            m = _4691;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4337)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4719 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4719 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4738 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4719, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4347 - (fa_shadow_split_at(param_29) - _4738)) / _4738, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4337)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4337)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4787 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4347 - (fa_shadows[24].x - _4787)) / _4787, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4808;\n        if ((found + 1) < _4328)\n        {\n            _4808 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4808 = 1.0;\n        }\n        s = mix(s, _4808, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4980 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4986;\n    if (_4980)\n    {\n        _4986 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4986 = _4980;\n    }\n    if (_4986)\n    {\n        float _5000 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5008 = vec4(fa_world_pos, 1.0);\n        float _5014 = dot(fa_mesh_fs_params[28], _5008);\n        if (_5014 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5033 = vec2(dot(fa_mesh_fs_params[26], _5008), dot(fa_mesh_fs_params[27], _5008)) / vec2(_5014);\n            float _5038 = (_5033.x * 0.5) + 0.5;\n            float _5042;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5042 = (_5033.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5042 = 0.5 - (_5033.y * 0.5);\n            }\n            bool _5058 = _5038 >= 0.0;\n            bool _5064;\n            if (_5058)\n            {\n                _5064 = _5038 < 1.0;\n            }\n            else\n            {\n                _5064 = _5058;\n            }\n            bool _5070;\n            if (_5064)\n            {\n                _5070 = _5042 >= 0.0;\n            }\n            else\n            {\n                _5070 = _5064;\n            }\n            bool _5076;\n            if (_5070)\n            {\n                _5076 = _5042 < 1.0;\n            }\n            else\n            {\n                _5076 = _5070;\n            }\n            if (_5076)\n            {\n                vec4 _5101 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5038, _5042) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _5104 = _5101.w > 0.5;\n                bool _5120;\n                if (_5104)\n                {\n                    _5120 = abs(_5000 - _5101.x) <= (((0.00200000009499490261077880859375 * _5000) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5120 = _5104;\n                }\n                if (_5120)\n                {\n                    rt_hit = true;\n                    rt_vis = _5101.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5127 = !rt_hit;\n    bool _5134;\n    if (!_5127)\n    {\n        _5134 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5134 = _5127;\n    }\n    if (_5134)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _5143 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5143;\n    }\n    if (rt_hit)\n    {\n        float _5150;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _5150 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5150 = rt_vis;\n        }\n        return _5150;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _5173 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _5176 = _5173.w > 0.5;\n    bool _5186;\n    if (_5176)\n    {\n        _5186 = abs(d - _5173.x) <= tol;\n    }\n    else\n    {\n        _5186 = _5176;\n    }\n    if (_5186)\n    {\n        best = min(best, mod(floor(_5173.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3403 = int(face.y + 0.5);\n    int _3414 = 32 >> _3403;\n    int _3417 = 32 >> ((want < _3403) ? _3403 : want);\n    int n = _3417;\n    vec2 _3429 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3441 = ivec2(clamp(floor(_3429 * float(_3417)), vec2(0.0), vec2(float(_3417 - 1))));\n    ivec2 page = _3441;\n    int _3459 = (((((_3414 * _3414) - (_3417 * _3417)) * 4) / 3) + (_3441.y * _3417)) + _3441.x;\n    int param = int(face.x + 0.5) + (_3459 >> 2);\n    vec4 _3469 = fa_light_texel(param);\n    int _3472 = _3459 & 3;\n    float _3476;\n    if (_3472 == 0)\n    {\n        _3476 = _3469.x;\n    }\n    else\n    {\n        float _3484;\n        if (_3472 == 1)\n        {\n            _3484 = _3469.y;\n        }\n        else\n        {\n            float _3492;\n            if (_3472 == 2)\n            {\n                _3492 = _3469.z;\n            }\n            else\n            {\n                _3492 = _3469.w;\n            }\n            _3484 = _3492;\n        }\n        _3476 = _3484;\n    }\n    if (_3476 < 0.5)\n    {\n        return -1;\n    }\n    int _3511 = int(_3476 + 0.5);\n    int _3515 = (_3511 >> 14) & 15;\n    int _3517 = 32 >> _3515;\n    n = _3517;\n    float _3520 = float(_3517);\n    page = ivec2(clamp(floor(_3429 * _3520), vec2(0.0), vec2(float(_3517 - 1))));\n    int _3532 = (_3511 & 16383) - 1;\n    int _3537 = int(fa_shadows[44].w + 0.5);\n    float _3548 = ((2.0 * face.z) * q.z) / (_3520 * 128.0);\n    float _3553;\n    if (biases.y > 0.0)\n    {\n        _3553 = biases.y;\n    }\n    else\n    {\n        _3553 = 1.5 * _3548;\n    }\n    vec3 _3567 = q + (dq * _3553);\n    float _3575 = _3567.z;\n    int _3595 = _3532 / _3537;\n    vec2 _3605 = vec2(float(_3532 - (_3595 * _3537)), float(_3595)) * 136.0;\n    uv = ((_3605 + vec2(4.0)) + clamp(((((_3567.xy / vec2((2.0 * face.z) * max(_3575, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3605 + vec2(0.5)) / fa_shadows[46].xy, (_3605 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3635;\n    if (biases.x > 0.0)\n    {\n        _3635 = biases.x;\n    }\n    else\n    {\n        _3635 = 1.5 * _3548;\n    }\n    z = vec4(_3575 - (_3635 * (1.0 + (0.5 * biases.z))), _3548, (_3548 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3511 >> 18);\n    return _3515;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3669 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3676;\n    if (!_3669)\n    {\n        _3676 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3676 = _3669;\n    }\n    if (_3676)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3689 = fa_light_texel(param);\n    float _3690 = _3689.x;\n    if (_3690 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3699 = int(_3690 + 0.5);\n    int param_1 = _3699;\n    vec4 _3703 = fa_light_texel(param_1);\n    int param_2 = _3699 + 1;\n    vec4 _3708 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3711 = _3703.y;\n    if (_3711 > 0.0)\n    {\n        float _3728 = 1.0 - smoothstep(0.75 * _3711, _3711, length(world - fa_shadows[27].xyz));\n        fade = _3728;\n        if (_3728 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3736 = _3703.x;\n    bool _3737 = _3736 > 2.5;\n    int face = 0;\n    bool _3741 = _3736 > 3.5;\n    bool _3753;\n    if (!_3741)\n    {\n        bool _3746 = !_3737;\n        bool _3752;\n        if (_3746)\n        {\n            _3752 = _3736 > 1.5;\n        }\n        else\n        {\n            _3752 = _3746;\n        }\n        _3753 = _3752;\n    }\n    else\n    {\n        _3753 = _3741;\n    }\n    if (_3753)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3767 = clamp(dot(n, l), 0.0, 1.0);\n    float _3773 = sqrt(1.0 - (_3767 * _3767));\n    int _3778 = int(_3703.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3737)\n    {\n        int param_4 = _3699 + 2;\n        vec4 _3797 = fa_light_texel(param_4);\n        int param_5 = (_3699 + 3) + face;\n        vec4 _3804 = fa_light_texel(param_5);\n        if (_3804.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3815 = world - lpos;\n        vec3 axis;\n        if (_3741)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3815;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3773;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3699 + 4;\n            vec3 _3845 = fa_light_texel(param_12).xyz;\n            int param_13 = _3699 + 5;\n            vec3 _3851 = fa_light_texel(param_13).xyz;\n            int param_14 = _3699 + 6;\n            vec3 _3857 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3815, _3845), dot(_3815, _3851), dot(_3815, _3857));\n            vec3 _3877 = vec3(dot(n, _3845), dot(n, _3851), dot(n, _3857));\n            axis = _3877;\n            dq = _3877 * _3773;\n        }\n        planes = _3797.xy;\n        bool _3887 = q.z < _3797.x;\n        bool _3896;\n        if (!_3887)\n        {\n            _3896 = q.z > planes.y;\n        }\n        else\n        {\n            _3896 = _3887;\n        }\n        bool _3909;\n        if (!_3896)\n        {\n            _3909 = abs(q.x) > (_3797.w * q.z);\n        }\n        else\n        {\n            _3909 = _3896;\n        }\n        bool _3922;\n        if (!_3909)\n        {\n            _3922 = abs(q.y) > (_3797.w * q.z);\n        }\n        else\n        {\n            _3922 = _3909;\n        }\n        if (_3922)\n        {\n            return 1.0;\n        }\n        float _3929 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3708.xy, min(sqrt(1.0 - (_3929 * _3929)) / max(abs(dot(n, _3815)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3804.xy, _3797.w, 0.0);\n        int _4002 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3797.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3708.z)), int(_3804.z + 0.5), 5);\n        own = _4002;\n        bool _4007 = (_3778 == 2) && (_4002 < 5);\n        wide = _4007;\n        tries = _4007 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4016 = (_3699 + 2) + (face * 6);\n        int param_15 = _4016;\n        int param_16 = _4016 + 1;\n        int param_17 = _4016 + 3;\n        vec4 _4030 = fa_light_texel(param_17);\n        int param_18 = _4016 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4016 + 5;\n        vec4 _4039 = fa_light_texel(param_19);\n        float _4051 = _4039.x * max(dot(_4030, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4068 = clamp(dot(n, _4030.xyz), -1.0, 1.0);\n        float _4087 = min(sqrt(1.0 - (_4068 * _4068)) / max(abs(dot(n, world - lpos)) / max(dot(_4030, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4090 = _3708.y;\n        float _4092;\n        if (_4090 > 0.0)\n        {\n            _4092 = _4090;\n        }\n        else\n        {\n            _4092 = 1.5 * _4051;\n        }\n        vec4 _4112 = vec4(world + (n * (_4092 * _3773)), 1.0);\n        float _4116 = dot(_4030, _4112);\n        if (_4116 < _4039.y)\n        {\n            return 1.0;\n        }\n        vec2 _4133 = vec2(dot(fa_light_texel(param_15), _4112), dot(fa_light_texel(param_16), _4112)) / vec2(_4116);\n        uv = _4133;\n        bool _4138 = _4133.x < rect.x;\n        bool _4147;\n        if (!_4138)\n        {\n            _4147 = uv.x > rect.z;\n        }\n        else\n        {\n            _4147 = _4138;\n        }\n        bool _4156;\n        if (!_4147)\n        {\n            _4156 = uv.y < rect.y;\n        }\n        else\n        {\n            _4156 = _4147;\n        }\n        bool _4165;\n        if (!_4156)\n        {\n            _4165 = uv.y > rect.w;\n        }\n        else\n        {\n            _4165 = _4156;\n        }\n        if (_4165)\n        {\n            return 1.0;\n        }\n        float _4171 = _3708.x;\n        float _4173;\n        if (_4171 > 0.0)\n        {\n            _4173 = _4171;\n        }\n        else\n        {\n            _4173 = 1.5 * _4051;\n        }\n        z = vec4(_4116 - (_4173 * (1.0 + (0.5 * _4087))), _4051, (_4051 * min(_4087, 3.0)) * 0.5, 0.0);\n        planes = _4039.yz;\n    }\n    float s = -1.0;\n    int _4213;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4245;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3737)\n        {\n            if (wide)\n            {\n                _4213 = min((own + 2), 5);\n            }\n            else\n            {\n                _4213 = own;\n            }\n            int param_20 = _4213;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4234 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4234;\n            if (_4234 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4245 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4245 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3778;\n        float param_37 = _3703.w;\n        float param_38 = _4245;\n        float _4288 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4288 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4288;\n        if (_3737)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4308;\n    if (s < 0.0)\n    {\n        _4308 = 1.0;\n    }\n    else\n    {\n        _4308 = mix(1.0, s, fade);\n    }\n    return _4308;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5206 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5212;\n    if (_5206)\n    {\n        _5212 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5212 = _5206;\n    }\n    bool _5218;\n    if (_5212)\n    {\n        _5218 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5218 = _5212;\n    }\n    if (_5218)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5230 = fa_light_texel(param);\n        float _5231 = _5230.z;\n        if (_5231 > 0.5)\n        {\n            traced = true;\n            float _5244 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5250 = ((0.00200000009499490261077880859375 * _5244) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5256 = vec4(world, 1.0);\n            float _5261 = dot(fa_mesh_fs_params[28], _5256);\n            if (_5261 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5278 = vec2(dot(fa_mesh_fs_params[26], _5256), dot(fa_mesh_fs_params[27], _5256)) / vec2(_5261);\n                float _5283 = (_5278.x * 0.5) + 0.5;\n                float _5287;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5287 = (_5278.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5287 = 0.5 - (_5278.y * 0.5);\n                }\n                bool _5303 = _5283 >= 0.0;\n                bool _5309;\n                if (_5303)\n                {\n                    _5309 = _5283 < 1.0;\n                }\n                else\n                {\n                    _5309 = _5303;\n                }\n                bool _5315;\n                if (_5309)\n                {\n                    _5315 = _5287 >= 0.0;\n                }\n                else\n                {\n                    _5315 = _5309;\n                }\n                bool _5321;\n                if (_5315)\n                {\n                    _5321 = _5287 < 1.0;\n                }\n                else\n                {\n                    _5321 = _5315;\n                }\n                if (_5321)\n                {\n                    ivec2 _5328 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5339 = clamp(ivec2(vec2(_5283, _5287) * fa_mesh_fs_params[24].zw), ivec2(0), _5328 - ivec2(1));\n                    float _5343;\n                    if (_5231 < 1.5)\n                    {\n                        _5343 = 1.0;\n                    }\n                    else\n                    {\n                        _5343 = (_5231 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5358 = texelFetch(fa_screen_tex_fa_shadow_smp, _5339, 0);\n                    bool _5361 = _5358.w > 0.5;\n                    bool _5371;\n                    if (_5361)\n                    {\n                        _5371 = abs(_5244 - _5358.x) <= _5250;\n                    }\n                    else\n                    {\n                        _5371 = _5361;\n                    }\n                    if (_5371)\n                    {\n                        best = mod(floor(_5358.z / _5343), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5339 + ivec2(-1);\n                        ivec2 param_2 = _5328;\n                        float param_3 = _5244;\n                        float param_4 = _5250;\n                        float param_5 = _5343;\n                        float param_6 = best;\n                        float _5396 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5396;\n                        ivec2 param_7 = _5339 + ivec2(0, -1);\n                        ivec2 param_8 = _5328;\n                        float param_9 = _5244;\n                        float param_10 = _5250;\n                        float param_11 = _5343;\n                        float param_12 = _5396;\n                        float _5411 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5411;\n                        ivec2 param_13 = _5339 + ivec2(1, -1);\n                        ivec2 param_14 = _5328;\n                        float param_15 = _5244;\n                        float param_16 = _5250;\n                        float param_17 = _5343;\n                        float param_18 = _5411;\n                        float _5426 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5426;\n                        ivec2 param_19 = _5339 + ivec2(-1, 0);\n                        ivec2 param_20 = _5328;\n                        float param_21 = _5244;\n                        float param_22 = _5250;\n                        float param_23 = _5343;\n                        float param_24 = _5426;\n                        float _5441 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5441;\n                        ivec2 param_25 = _5339 + ivec2(1, 0);\n                        ivec2 param_26 = _5328;\n                        float param_27 = _5244;\n                        float param_28 = _5250;\n                        float param_29 = _5343;\n                        float param_30 = _5441;\n                        float _5456 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5456;\n                        ivec2 param_31 = _5339 + ivec2(-1, 1);\n                        ivec2 param_32 = _5328;\n                        float param_33 = _5244;\n                        float param_34 = _5250;\n                        float param_35 = _5343;\n                        float param_36 = _5456;\n                        float _5471 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5471;\n                        ivec2 param_37 = _5339 + ivec2(0, 1);\n                        ivec2 param_38 = _5328;\n                        float param_39 = _5244;\n                        float param_40 = _5250;\n                        float param_41 = _5343;\n                        float param_42 = _5471;\n                        float _5486 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5486;\n                        ivec2 param_43 = _5339 + ivec2(1);\n                        ivec2 param_44 = _5328;\n                        float param_45 = _5244;\n                        float param_46 = _5250;\n                        float param_47 = _5343;\n                        float param_48 = _5486;\n                        float _5501 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5501;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5504 = !traced;\n    bool _5511;\n    if (!_5504)\n    {\n        _5511 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5511 = _5504;\n    }\n    if (_5511)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5524 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5524;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7656 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7663;\n    if (!_7656)\n    {\n        _7663 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7663 = _7656;\n    }\n    if (_7663)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7676 = fa_light_texel(param);\n    float _7677 = _7676.y;\n    float len = _7677;\n    if (_7677 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7687 = fa_mesh_fs_params[70].x > 0.0;\n    bool _7695;\n    if (_7687)\n    {\n        _7695 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _7695 = _7687;\n    }\n    vec4 _7696;\n    if (_7695)\n    {\n        _7696 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _7696 = fa_mesh_fs_params[0];\n    }\n    float _7707 = length(world - _7696.xyz);\n    float _7716 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7707);\n    if (_7716 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7722 = len;\n    float _7725 = min(_7722, 0.89999997615814208984375 * dist);\n    len = _7725;\n    float _7730 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7707);\n    float _7735 = _7730 + (0.5 * _7725);\n    vec3 _7741 = world + (gn * _7730);\n    float _7743 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7804;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7758 = (float(k) + _7743) * 0.083333335816860198974609375;\n        vec3 _7766 = _7741 + (l * (_7758 * len));\n        vec4 _7772 = vec4(_7766, 1.0);\n        float _7777 = dot(fa_mesh_fs_params[28], _7772);\n        if (_7777 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7795 = vec2(dot(fa_mesh_fs_params[26], _7772), dot(fa_mesh_fs_params[27], _7772)) / vec2(_7777);\n        float _7799 = _7795.x * 0.5;\n        float _7800 = _7799 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7804 = (_7795.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7804 = 0.5 - (_7795.y * 0.5);\n        }\n        bool _7820 = _7800 < 0.0;\n        bool _7827;\n        if (!_7820)\n        {\n            _7827 = _7800 >= 1.0;\n        }\n        else\n        {\n            _7827 = _7820;\n        }\n        bool _7834;\n        if (!_7827)\n        {\n            _7834 = _7804 < 0.0;\n        }\n        else\n        {\n            _7834 = _7827;\n        }\n        bool _7841;\n        if (!_7834)\n        {\n            _7841 = _7804 >= 1.0;\n        }\n        else\n        {\n            _7841 = _7834;\n        }\n        if (_7841)\n        {\n            break;\n        }\n        vec4 _7865 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7800, _7804) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7865.w < 0.5)\n        {\n            continue;\n        }\n        float _7883 = (dot(fa_mesh_fs_params[29].xyz, _7766) + fa_mesh_fs_params[29].w) - _7865.x;\n        if ((_7883 > _7730) && (_7883 < _7735))\n        {\n            occ = max(occ, (1.0 - (_7758 * _7758)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7800, 0.5 - _7799), min(_7804, 1.0 - _7804))));\n        }\n    }\n    return 1.0 - (occ * _7716);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8579 = fa_baked_keep(param);\n    if (_8579 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _8605 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _13995 = _8605.color;\n    float _13996 = _8605.attenuation;\n    float _13997 = _8605.shadow;\n    bool _8609 = shadow_always || fa_light_is_area;\n    bool _8616;\n    if (!_8609)\n    {\n        _8616 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _8616 = _8609;\n    }\n    bool _8625;\n    if (!_8616)\n    {\n        _8625 = dot(seen, _8605.direction) > 0.0;\n    }\n    else\n    {\n        _8625 = _8616;\n    }\n    bool _8634;\n    if (!_8625)\n    {\n        _8634 = dot(coat, _8605.direction) > 0.0;\n    }\n    else\n    {\n        _8634 = _8625;\n    }\n    bool _8641;\n    if (_8634)\n    {\n        _8641 = _8605.type == 0;\n    }\n    else\n    {\n        _8641 = _8634;\n    }\n    if (_8641 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _8605.direction;\n        float _8652 = fa_shadow_factor(param_5, param_6);\n        _13997 = _8652;\n        _13995 *= _8652;\n    }\n    else\n    {\n        bool _8667;\n        if (_8634)\n        {\n            _8667 = _8605.type != 0;\n        }\n        else\n        {\n            _8667 = _8634;\n        }\n        bool _8673;\n        if (_8667)\n        {\n            _8673 = _13996 > 0.0;\n        }\n        else\n        {\n            _8673 = _8667;\n        }\n        if (_8673)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _8605.direction;\n            float _8692 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _13997 = _8692;\n            _13995 *= _8692;\n        }\n    }\n    bool _8706;\n    if (_8634)\n    {\n        _8706 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _8706 = _8634;\n    }\n    bool _8712;\n    if (_8706)\n    {\n        _8712 = _13996 > 0.0;\n    }\n    else\n    {\n        _8712 = _8706;\n    }\n    if (_8712)\n    {\n        float _8719;\n        if (_8605.type == 0)\n        {\n            _8719 = 1000000000.0;\n        }\n        else\n        {\n            _8719 = _8605._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _8605.direction;\n        float param_18 = _8719;\n        float _8737 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _13997 *= _8737;\n        _13995 *= _8737;\n    }\n    float _8750 = _13996;\n    float _8751 = _8750 * _8579;\n    _13996 = _8751;\n    vec3 _8755 = _13995;\n    vec3 _8756 = _8755 * _8579;\n    _13995 = _8756;\n    return LightSample(_8605.direction, _8756, _8751, _13997, _8605._distance, _8605.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _8827 = v - (n * dot(v, n));\n    vec3 t = _8827;\n    float _8831 = dot(_8827, _8827);\n    float l2 = _8831;\n    if (_8831 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _8841;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8841 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8841 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _8841;\n        l2 = dot(_8841, _8841);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9228;\n    if ((j == 0) || (j == 7))\n    {\n        _9228 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9238;\n        if ((j == 3) || (j == 4))\n        {\n            _9238 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9238 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9228 = _9238;\n    }\n    float _9259;\n    if ((j == 1) || (j == 2))\n    {\n        _9259 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9268;\n        if ((j == 5) || (j == 6))\n        {\n            _9268 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9268 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9259 = _9268;\n    }\n    return (pc + (ex * _9228)) + (ey * _9259);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _8876 = dot(a, a);\n    float _8880 = dot(b, b);\n    if ((_8876 < 1.0000000195414813782625560981111e-24) || (_8880 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8894 = a * inversesqrt(_8876);\n    vec3 _8899 = b * inversesqrt(_8880);\n    float _8903 = dot(_8894, _8899);\n    float _8906 = abs(_8903);\n    float g = (((((((((((0.0416471660137176513671875 * _8906) - 0.1924748718738555908203125) * _8906) + 0.4179156124591827392578125) * _8906) - 0.616057217121124267578125) * _8906) + 0.777722418308258056640625) * _8906) - 0.999542415142059326171875) * _8906) + 1.570791721343994140625;\n    if (_8903 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_8903 * _8903), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8894, _8899) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _8963 = a.z > 0.0;\n    bool _8967 = b.z > 0.0;\n    if (_8963 && _8967)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8963 != _8967)\n        {\n            vec3 _9002 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9002.z = 0.0;\n            if (_8963)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _9002;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9002;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _9002;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9002;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9051 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9077 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9103 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9129 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9051;\n    vec3 param_1 = _9077;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9077;\n    vec3 param_7 = _9103;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9103;\n    vec3 param_13 = _9129;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9129;\n    vec3 param_19 = _9051;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9297 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9315;\n    for (int k = 0; k < (2 * _9297); k++)\n    {\n        bool _9312 = k >= _9297;\n        if (_9312)\n        {\n            _9315 = k - _9297;\n        }\n        else\n        {\n            _9315 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9297 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9361 = 2 * _9315;\n            int param_4 = _9361 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9361 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9361 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9398 = bvec4(_9312);\n        vec4 param_16 = vec4(_9398.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9398.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9398.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9398.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9409 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9312)\n        {\n            vec2 _14321 = sum;\n            _14321.y = _14321.y + _9409;\n            sum = _14321;\n        }\n        else\n        {\n            vec2 _14324 = sum;\n            _14324.x = _14324.x + _9409;\n            sum = _14324;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9433 = fa_light_base(param);\n    int param_1 = _9433;\n    int param_2 = _9433 + 1;\n    int param_3 = _9433 + 2;\n    int param_4 = _9433 + 4;\n    vec4 _9455 = fa_light_texel(param_4);\n    int param_5 = _9433 + 5;\n    vec4 _9460 = fa_light_texel(param_5);\n    int param_6 = _9433 + 6;\n    vec4 _9465 = fa_light_texel(param_6);\n    float _9466 = _9465.w;\n    vec3 _9471 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9473 = _9466 < 1.5;\n    bool _9480;\n    if (_9473)\n    {\n        _9480 = dot(normalize(fa_light_texel(param_3).xyz), _9471) >= 0.0;\n    }\n    else\n    {\n        _9480 = _9473;\n    }\n    if (_9480)\n    {\n        return vec3(0.0);\n    }\n    bool _9489 = (_9466 > 0.5) && _9473;\n    float _9493 = _9489 ? 1.0539000034332275390625 : 1.0;\n    vec3 _9496 = _9455.xyz;\n    float _9498 = _9455.w;\n    vec3 _9504 = _9460.xyz;\n    float _9506 = _9460.w;\n    vec3 up = _9504 * (_9506 * _9493);\n    float _9512;\n    if (_9489)\n    {\n        _9512 = (3.1415927410125732421875 * _9498) * _9498;\n    }\n    else\n    {\n        _9512 = (4.0 * _9498) * _9506;\n    }\n    if (_9466 > 1.5)\n    {\n        vec3 _9538 = cross(_9496, -_9471);\n        vec3 perp = _9538;\n        float _9542 = dot(_9538, _9538);\n        vec3 _9545;\n        if (_9542 > 1.0000000133514319600180897396058e-10)\n        {\n            _9545 = perp * inversesqrt(_9542);\n        }\n        else\n        {\n            _9545 = _9504;\n        }\n        perp = _9545;\n        up = _9545 * _9506;\n    }\n    float _9566 = max(_9512, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _9576 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _9576;\n    vec3 param_10 = n;\n    vec3 param_11 = _9471;\n    vec3 param_12 = _9576;\n    vec3 param_13 = n;\n    vec3 param_14 = _9496 * (_9498 * _9493);\n    vec3 param_15 = _9576;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _9607 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _9607;\n    vec2 param_21 = _9607 + vec2(64.0, 0.0);\n    vec4 _9617 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9466;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _9629 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9629.x) + (((f0 * _9617.x) + ((vec3(f90) - f0) * _9617.y)) * _9629.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9471, _9471)) + _9566) / _9566) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7267 = 1.0 / alpha;\n    return ((2.0 + _7267) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7267)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7302 = max(dot(L.nc, l), 0.0);\n    float _7308 = max(dot(L.nc, h), 0.0);\n    float _7317 = ((_7308 * _7308) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7317) * _7317)) * (0.5 / max(mix((2.0 * _7302) * L.coat_ndv, _7302 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7302)) * _7302;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _9666;\n    if (L.sheen_on)\n    {\n        _9666 = L.sheen_scale;\n    }\n    else\n    {\n        _9666 = 1.0;\n    }\n    vec3 result = base * (L.keep * _9666);\n    vec3 _9679 = normalize(l + v);\n    int param = li;\n    vec3 _9690 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9699 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9679), 0.0);\n        float param_3 = _9699;\n        float param_4 = ndv;\n        result += ((L.sheen * _9690) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9699)) * _9699) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _9679;\n        float param_8 = max(dot(v, _9679), 0.0);\n        result += (_9690 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7170 = tdh / at;\n    float _7174 = bdh / ab;\n    float _7186 = ((_7170 * _7170) + (_7174 * _7174)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7186) * _7186);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7370 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7374 = max(_7370 * 0.25, 1.0);\n    float _7396 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7400 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7396) * pow(sqrt(max(1.0 - (_7396 * _7396), 0.0)), _7370)) * (_7370 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7400) * pow(sqrt(max(1.0 - (_7400 * _7400), 0.0)), _7374)) * (_7374 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7447 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7460 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7526 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7526) * _7526);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7460 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7447);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7460;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7460 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7447, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7447));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6434 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6437 = _6434.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6437 * _6437, exp2((-9.27999973297119140625) * ndv)) * _6437) + _6434.y)) + _6434.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5869 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5876 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5883 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5889 = dot(bx.xyz, d);\n    float _5893 = dot(by.xyz, d);\n    float _5897 = dot(bz.xyz, d);\n    float _5903;\n    if (_5889 > 9.9999999747524270787835121154785e-07)\n    {\n        _5903 = (1.0 - _5869) / _5889;\n    }\n    else\n    {\n        float _5917;\n        if (_5889 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5917 = ((-1.0) - _5869) / _5889;\n        }\n        else\n        {\n            _5917 = 1000000015047466219876688855040.0;\n        }\n        _5903 = _5917;\n    }\n    float tx = _5903;\n    float _5934;\n    if (_5893 > 9.9999999747524270787835121154785e-07)\n    {\n        _5934 = (1.0 - _5876) / _5893;\n    }\n    else\n    {\n        float _5947;\n        if (_5893 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5947 = ((-1.0) - _5876) / _5893;\n        }\n        else\n        {\n            _5947 = 1000000015047466219876688855040.0;\n        }\n        _5934 = _5947;\n    }\n    float ty = _5934;\n    float _5963;\n    if (_5897 > 9.9999999747524270787835121154785e-07)\n    {\n        _5963 = (1.0 - _5883) / _5897;\n    }\n    else\n    {\n        float _5976;\n        if (_5897 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5976 = ((-1.0) - _5883) / _5897;\n        }\n        else\n        {\n            _5976 = 1000000015047466219876688855040.0;\n        }\n        _5963 = _5976;\n    }\n    float _5988 = tx;\n    float _5991 = (_5988 > 0.0) ? _5988 : 1000000015047466219876688855040.0;\n    tx = _5991;\n    float _5992 = ty;\n    float _5995 = (_5992 > 0.0) ? _5992 : 1000000015047466219876688855040.0;\n    ty = _5995;\n    float _6005 = min(_5991, min(_5995, (_5963 > 0.0) ? _5963 : 1000000015047466219876688855040.0));\n    if (_6005 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6021 = (fa_world_pos + (d * _6005)) - posw.xyz;\n    vec3 _6026;\n    if (dot(_6021, _6021) > 1.0000000133514319600180897396058e-10)\n    {\n        _6026 = normalize(_6021);\n    }\n    else\n    {\n        _6026 = d;\n    }\n    return _6026;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5702;\n    if (lv == 0)\n    {\n        _5702 = 0.0;\n    }\n    else\n    {\n        _5702 = res + 2.0;\n    }\n    float _5712;\n    if (lv == 0)\n    {\n        _5712 = 0.0;\n    }\n    else\n    {\n        _5712 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5702, _5712)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5758;\n    if (res > 64.5)\n    {\n        _5758 = 5.0;\n    }\n    else\n    {\n        _5758 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5773 = clamp(rough, 0.0, 1.0) * (_5758 - 1.0);\n    int _5780 = int(min(floor(_5773), _5758 - 2.0));\n    float _5785 = _5773 - float(_5780);\n    vec3 param = d;\n    vec2 _5789 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5780;\n    vec2 param_4 = _5789;\n    vec3 _5799 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5785 < 0.00200000009499490261077880859375)\n    {\n        return _5799;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5780 + 1;\n    vec2 param_8 = _5789;\n    return mix(_5799, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5785));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6052 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6056 = _6052 > 0.0005000000237487256526947021484375;\n    bool _6062;\n    if (_6056)\n    {\n        _6062 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6062 = _6056;\n    }\n    if (_6062)\n    {\n        float _6068 = rough * rough;\n        float _6097 = 0.60000002384185791015625 * _6068;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6068)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6097, 0.0500000007450580596923828125 + _6097, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6068 * 0.60000002384185791015625)) * _6052;\n    }\n    vec4 _6161;\n    vec4 _6182;\n    vec4 _6196;\n    vec4 _6210;\n    vec4 _6224;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6052;\n        bool _6151;\n        if (_6056)\n        {\n            _6151 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6151 = _6056;\n        }\n        bool run = _6151;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6161 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6161 = fa_mesh_fs_params[47];\n            }\n            origin = _6161.xy;\n            res = _6161.z;\n            wgt = _6161.w;\n            run = _6161.w > 0.0;\n            if (t == 1)\n            {\n                _6182 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6182 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6196 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6196 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6210 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6210 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6224 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6224 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6182;\n                vec4 param_2 = _6196;\n                vec4 param_3 = _6210;\n                vec4 param_4 = _6224;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6990 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6990, _6990) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6990), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7018;\n            if (L.aniso >= 0.0)\n            {\n                _7018 = L.b;\n            }\n            else\n            {\n                _7018 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7018, v), _7018), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7049 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7049.x) + (vec3(L.f90) * _7049.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7119 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7119.x) + _7119.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _7986 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _7990 = fa_xm_origin(param_1);\n    vec2 _7996 = (uv * _7986) - vec2(0.5);\n    vec2 _7999 = fract(_7996);\n    vec2 _8002 = floor(_7996);\n    vec2 param_2 = _7986;\n    vec2 param_3 = _7990;\n    vec2 param_4 = _8002;\n    vec2 param_5 = _7986;\n    vec2 param_6 = _7990;\n    vec2 param_7 = _8002 + vec2(1.0, 0.0);\n    vec2 param_8 = _7986;\n    vec2 param_9 = _7990;\n    vec2 param_10 = _8002 + vec2(0.0, 1.0);\n    vec2 param_11 = _7986;\n    vec2 param_12 = _7990;\n    vec2 param_13 = _8002 + vec2(1.0);\n    vec3 _8044 = vec3(_7999.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8044), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8044), vec3(_7999.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8063 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8067 = clamp(lod, 0.0, _8063);\n    int _8071 = int(floor(_8067));\n    int param = _8071;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8081 = float(_8071);\n    float _8082 = _8067 - _8081;\n    bool _8084 = _8082 > 0.001000000047497451305389404296875;\n    bool _8091;\n    if (_8084)\n    {\n        _8091 = _8081 < _8063;\n    }\n    else\n    {\n        _8091 = _8084;\n    }\n    if (_8091)\n    {\n        int param_2 = _8071 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8082));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8117 = fa_env_brdf(param, param_1);\n    vec3 _8141 = ((vec3(1.0) - clamp((f0 * _8117.x) + (vec3(f90) * _8117.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8141;\n    float _8147 = max(s.thickness, 0.0);\n    bool _8152 = _8147 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8152)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8147);\n    }\n    bool _8177 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8183;\n    if (_8177)\n    {\n        _8183 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8183 = _8177;\n    }\n    bool _8190;\n    if (!_8183)\n    {\n        _8190 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8190 = _8183;\n    }\n    if (_8190)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8205 = vec4(fa_world_pos, 1.0);\n    float _8210 = dot(fa_mesh_fs_params[28], _8205);\n    vec2 uv0 = vec2(0.5);\n    if (_8210 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8228 = vec2(dot(fa_mesh_fs_params[26], _8205), dot(fa_mesh_fs_params[27], _8205)) / vec2(_8210);\n        float _8236;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8236 = (_8228.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8236 = 0.5 - (_8228.y * 0.5);\n        }\n        uv0 = vec2((_8228.x * 0.5) + 0.5, _8236);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8257 = fa_xm_size(param_2);\n        vec2 _8265 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8257);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8265), 0).w > 0.5)\n        {\n            int _8285 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8308 = abs(dx) > _8285;\n                    bool _8316;\n                    if (!_8308)\n                    {\n                        _8316 = abs(dy) > _8285;\n                    }\n                    else\n                    {\n                        _8316 = _8308;\n                    }\n                    if (_8316)\n                    {\n                        continue;\n                    }\n                    vec4 _8337 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8265 + vec2(float(dx), float(dy)), vec2(0.0), _8257 - vec2(1.0))), 0);\n                    if (_8337.w > 0.5)\n                    {\n                        acc += _8337.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8141 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8152)\n    {\n        vec4 _8385 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8147), 1.0);\n        float _8390 = dot(fa_mesh_fs_params[28], _8385);\n        uv = vec2(0.5);\n        if (_8390 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8407 = vec2(dot(fa_mesh_fs_params[26], _8385), dot(fa_mesh_fs_params[27], _8385)) / vec2(_8390);\n            float _8415;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8415 = (_8407.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8415 = 0.5 - (_8407.y * 0.5);\n            }\n            uv = vec2((_8407.x * 0.5) + 0.5, _8415);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4852 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4855;\n            if (_4852 == 0)\n            {\n                _4855 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4863;\n                if (_4852 == 1)\n                {\n                    _4863 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4871;\n                    if (_4852 == 2)\n                    {\n                        _4871 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4879;\n                        if (_4852 == 3)\n                        {\n                            _4879 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4889 = bvec3(_4852 == 4);\n                            _4879 = vec3(_4889.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4889.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4889.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4871 = _4879;\n                    }\n                    _4863 = _4871;\n                }\n                _4855 = _4863;\n            }\n            paint = mix(_4855, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4911 = int(fa_shadows[25].x + 0.5);\n    float _4921 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4924 = _4911 > 0;\n    bool _4933;\n    if (_4924)\n    {\n        int param = _4911 - 1;\n        _4933 = _4921 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4933 = _4924;\n    }\n    if (_4933)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4937 = _4911 > 1;\n        bool _4944;\n        if (_4937)\n        {\n            _4944 = _4921 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4944 = _4937;\n        }\n        if (_4944)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4948 = _4911 > 2;\n        bool _4955;\n        if (_4948)\n        {\n            _4955 = _4921 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4955 = _4948;\n        }\n        if (_4955)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4959 = _4911 > 3;\n        bool _4966;\n        if (_4959)\n        {\n            _4966 = _4921 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4966 = _4959;\n        }\n        if (_4966)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _10222 = ivec2(frag) & ivec2(3);\n    int _10225 = _10222.x;\n    int _10228 = _10222.y;\n    int _10229 = _10228 & 1;\n    int _10242 = _10228 >> 1;\n    return (float((4 * ((2 * ((_10225 & 1) ^ _10229)) + _10229)) + ((2 * ((_10225 >> 1) ^ _10242)) + _10242)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _10265 = fa_mesh_fs_params[54].z > 0.5;\n    if (_10265)\n    {\n        vec3 param = c;\n        vec3 _10270 = fa_linear_to_srgb(param);\n        c = _10270;\n    }\n    float _10275 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _10280;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _10290;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[70].x)\n        {\n            _10290 = fa_mesh_fs_params[70].x;\n        }\n        else\n        {\n            _10290 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_10290, 0.0);\n        _10280 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10280 = 0.5;\n    }\n    c = floor((c * _10275) + vec3(_10280)) / vec3(_10275);\n    if (_10265)\n    {\n        vec3 param_2 = c;\n        vec3 _10320 = fa_srgb_to_linear(param_2);\n        c = _10320;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _13516 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13516 = -_13516;\n    }\n    vec2 param = fa_uv;\n    vec2 _12619 = fa_retro_uv(param);\n    bool _12626 = fa_mesh_fs_params[70].x > 0.0;\n    bool _12634;\n    if (_12626)\n    {\n        _12634 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _12634 = _12626;\n    }\n    vec4 _12635;\n    if (_12634)\n    {\n        _12635 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _12635 = fa_mesh_fs_params[0];\n    }\n    vec3 _12647 = normalize(_12635.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _13516, fa_world_tangent, _12619, fa_vertex_color, _12647, gl_FrontFacing);\n    Surface _12655 = fa_standard_surface(param_2);\n    vec3 _13547 = _12655.albedo;\n    float _13548 = _12655.alpha;\n    vec3 _13549 = _12655.normal;\n    float _13550 = _12655.metallic;\n    float _13551 = _12655.roughness;\n    float _13552 = _12655.occlusion;\n    vec3 _13553 = _12655.emission;\n    float _13554 = _12655.clearcoat;\n    float _13555 = _12655.clearcoat_roughness;\n    vec3 _13556 = _12655.sheen_color;\n    float _13557 = _12655.sheen_roughness;\n    float _13558 = _12655.anisotropy;\n    float _13559 = _12655.anisotropy_rotation;\n    float _13560 = _12655.specular;\n    float _13561 = _12655.ior;\n    vec3 _13562 = _12655.specular_color;\n    float _13563 = _12655.transmission;\n    float _13564 = _12655.thickness;\n    vec3 _13565 = _12655.attenuation_color;\n    float _13566 = _12655.attenuation_distance;\n    float _13567 = _12655.hair;\n    float _13568 = _12655.hair_shift;\n    float _13569 = _12655.hair_secondary_shift;\n    vec3 _13570 = _12655.hair_secondary_color;\n    float _13571 = _12655.hair_wrap;\n    vec2 _13572 = _12655.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _13516, fa_world_tangent, _12619, fa_vertex_color, _12647, gl_FrontFacing);\n    Surface param_4 = _12655;\n    surface(param_3, param_4);\n    _13547 = param_4.albedo;\n    _13548 = param_4.alpha;\n    _13549 = param_4.normal;\n    _13550 = param_4.metallic;\n    _13551 = param_4.roughness;\n    _13552 = param_4.occlusion;\n    _13553 = param_4.emission;\n    _13554 = param_4.clearcoat;\n    _13555 = param_4.clearcoat_roughness;\n    _13556 = param_4.sheen_color;\n    _13557 = param_4.sheen_roughness;\n    _13558 = param_4.anisotropy;\n    _13559 = param_4.anisotropy_rotation;\n    _13560 = param_4.specular;\n    _13561 = param_4.ior;\n    _13562 = param_4.specular_color;\n    _13563 = param_4.transmission;\n    _13564 = param_4.thickness;\n    _13565 = param_4.attenuation_color;\n    _13566 = param_4.attenuation_distance;\n    _13567 = param_4.hair;\n    _13568 = param_4.hair_shift;\n    _13569 = param_4.hair_secondary_shift;\n    _13570 = param_4.hair_secondary_color;\n    _13571 = param_4.hair_wrap;\n    _13572 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _13516;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _13547 = param_7;\n    _13549 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_13547, _13548, _13549, _13550, _13551, _13552, _13553, _13554, _13555, _13556, _13557, _13558, _13559, _13560, _13561, _13562, _13563, _13564, _13565, _13566, _13567, _13568, _13569, _13570, _13571, _13572);\n        vec3 param_10 = _13516;\n        fa_apply_weather(param_9, param_10);\n        _13547 = param_9.albedo;\n        _13548 = param_9.alpha;\n        _13549 = param_9.normal;\n        _13550 = param_9.metallic;\n        _13551 = param_9.roughness;\n        _13552 = param_9.occlusion;\n        _13553 = param_9.emission;\n        _13554 = param_9.clearcoat;\n        _13555 = param_9.clearcoat_roughness;\n        _13556 = param_9.sheen_color;\n        _13557 = param_9.sheen_roughness;\n        _13558 = param_9.anisotropy;\n        _13559 = param_9.anisotropy_rotation;\n        _13560 = param_9.specular;\n        _13561 = param_9.ior;\n        _13562 = param_9.specular_color;\n        _13563 = param_9.transmission;\n        _13564 = param_9.thickness;\n        _13565 = param_9.attenuation_color;\n        _13566 = param_9.attenuation_distance;\n        _13567 = param_9.hair;\n        _13568 = param_9.hair_shift;\n        _13569 = param_9.hair_secondary_shift;\n        _13570 = param_9.hair_secondary_color;\n        _13571 = param_9.hair_wrap;\n        _13572 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _13547;\n    }\n    else\n    {\n        vec3 _12707 = normalize(_13549);\n        float _12714 = clamp(_13550, 0.0, 1.0);\n        float _12718 = clamp(_13551, 0.0500000007450580596923828125, 1.0);\n        float _12722 = _12718 * _12718;\n        float _12726 = _12722 * _12722;\n        float _12731 = max(dot(_12707, _12647), 9.9999997473787516355514526367188e-05);\n        float _12737 = 1.0 - _12714;\n        float _12738 = clamp(_13563, 0.0, 1.0) * _12737;\n        vec3 _12747 = (_13547 * _12737) * (1.0 - _12738);\n        vec3 _12754 = mix(vec3(0.039999999105930328369140625), _13547, vec3(_12714));\n        vec3 f0 = _12754;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _13516, fa_world_tangent, _12619, fa_vertex_color, _12647, gl_FrontFacing);\n        Surface param_12 = Surface(_13547, _13548, _13549, _13550, _13551, _13552, _13553, _13554, _13555, _13556, _13557, _13558, _13559, _13560, _13561, _13562, _13563, _13564, _13565, _13566, _13567, _13568, _13569, _13570, _13571, _13572);\n        vec3 param_13 = _12707;\n        vec3 param_14 = _12647;\n        float param_15 = _12714;\n        float param_16 = _12718;\n        vec3 param_17 = _12754;\n        FaLayers _12770 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _12707;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _12747) * _13552;\n        if (_12770.on)\n        {\n            lit *= _12770.base_scale;\n        }\n        int _12792 = fa_cl_ndir + fa_cl_local;\n        vec3 _12845;\n        float _12916;\n        for (int ln = 0; ln < _12792; ln++)\n        {\n            int param_19 = ln;\n            int _12805 = fa_cl_light(param_19);\n            int param_20 = _12805;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _13516;\n            bool _12818 = fa_mesh_fs_params[58].x > 0.0;\n            bool _12825;\n            if (_12818)\n            {\n                int param_21 = _12805;\n                _12825 = fa_light_type(param_21) < 2.5;\n            }\n            else\n            {\n                _12825 = _12818;\n            }\n            if (_12825)\n            {\n                int param_22 = _12805;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _13516;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            bool _12844;\n            if (_12770.on)\n            {\n                _12844 = _12770.coat > 0.0;\n            }\n            else\n            {\n                _12844 = _12770.on;\n            }\n            if (_12844)\n            {\n                _12845 = _12770.nc;\n            }\n            else\n            {\n                _12845 = _12707;\n            }\n            bool _12865;\n            if (!_12818)\n            {\n                _12865 = _12770.on && _12770.hair_on;\n            }\n            else\n            {\n                _12865 = _12818;\n            }\n            int param_25 = _12805;\n            vec3 param_26 = fa_world_pos;\n            vec3 param_27 = sgn;\n            vec3 param_28 = _12707;\n            vec3 param_29 = _12845;\n            bool param_30 = _12865;\n            LightSample _12880 = fa_light_shadowed(param_25, param_26, param_27, param_28, param_29, param_30);\n            float _12887 = dot(_12707, _12880.direction);\n            float _12888 = max(_12887, 0.0);\n            float _12894 = _12880.attenuation * _12880.shadow;\n            vec3 _12899 = normalize(_12880.direction + _12647);\n            float _12904 = max(dot(_12707, _12899), 0.0);\n            float _12909 = max(dot(_12647, _12899), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_12770.on)\n                {\n                    _12916 = _12770.f90;\n                }\n                else\n                {\n                    _12916 = 1.0;\n                }\n                int param_31 = _12805;\n                vec3 param_32 = fa_world_pos;\n                vec3 param_33 = _12707;\n                vec3 param_34 = _12647;\n                vec3 param_35 = _12747;\n                vec3 param_36 = f0;\n                float param_37 = _12916;\n                float param_38 = _12718;\n                float param_39 = _12731;\n                float param_40 = _12894;\n                vec3 area = fa_area_shade(param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40);\n                if (_12770.on)\n                {\n                    FaLayers param_41 = _12770;\n                    vec3 param_42 = area;\n                    int param_43 = _12805;\n                    vec3 param_44 = _12707;\n                    vec3 param_45 = _12647;\n                    vec3 param_46 = _12880.direction;\n                    float param_47 = _12731;\n                    float param_48 = _12894;\n                    area = fa_area_layers(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_12770.on)\n                {\n                    FaLayers param_49 = _12770;\n                    vec3 param_50 = _12747;\n                    vec3 param_51 = f0;\n                    vec3 param_52 = _12707;\n                    vec3 param_53 = _12647;\n                    vec3 param_54 = _12880.direction;\n                    vec3 param_55 = _12899;\n                    float param_56 = _12888;\n                    float param_57 = _12731;\n                    float param_58 = _12904;\n                    float param_59 = _12909;\n                    float param_60 = _12722;\n                    float param_61 = _12726;\n                    int param_62 = _12805;\n                    lit += (fa_layers_light(param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61) * ((fa_light_rgb(param_62) * fa_light_tint) * _12894));\n                }\n                else\n                {\n                    float _13018 = ((_12904 * _12904) * (_12726 - 1.0)) + 1.0;\n                    int param_63 = _12805;\n                    lit += (((_12747 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _12909, 5.0))) * (((_12726 / ((3.1415927410125732421875 * _13018) * _13018)) * (0.5 / max(mix((2.0 * _12888) * _12731, _12888 + _12731, _12722), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _12888))) * (fa_light_rgb(param_63) * fa_light_tint)) * (_12888 * _12894));\n                }\n            }\n            if (_12818 && (!fa_light_is_area))\n            {\n                float _13086 = clamp(-_12887, 0.0, 1.0);\n                if (_13086 > 0.0)\n                {\n                    int param_64 = _12805;\n                    lit += (((_12747 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_64) * fa_light_tint)) * (((_12894 * _13086) * pow(clamp(dot(_12647, -_12880.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_65 = _12770;\n        vec3 param_66 = _12707;\n        vec3 param_67 = _12647;\n        vec3 param_68 = f0;\n        float param_69 = _12718;\n        float param_70 = _13552;\n        lit += fa_layers_ibl(param_65, param_66, param_67, param_68, param_69, param_70);\n        if (_12738 > 0.0)\n        {\n            float _13147;\n            if (_12770.on)\n            {\n                _13147 = _12770.f90;\n            }\n            else\n            {\n                _13147 = 1.0;\n            }\n            float _13155;\n            if (_12770.on)\n            {\n                _13155 = _12770.base_scale;\n            }\n            else\n            {\n                _13155 = 1.0;\n            }\n            Surface param_71 = Surface(_13547, _13548, _13549, _13550, _13551, _13552, _13553, _13554, _13555, _13556, _13557, _13558, _13559, _13560, _13561, _13562, _13563, _13564, _13565, _13566, _13567, _13568, _13569, _13570, _13571, _13572);\n            vec3 param_72 = _12707;\n            vec3 param_73 = _12647;\n            float param_74 = _12718;\n            vec3 param_75 = f0;\n            float param_76 = _13147;\n            float param_77 = _13155;\n            float param_78 = _12738;\n            float param_79 = fa_tr_blend;\n            vec3 _13179 = fa_transmitted(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79);\n            fa_tr_blend = param_79;\n            lit += _13179;\n        }\n        result = lit;\n    }\n    vec3 _13186 = result;\n    vec3 _13187 = _13186 + _13553;\n    result = _13187;\n    vec3 param_80 = _13187;\n    vec3 param_81 = fa_world_pos;\n    result = fa_shadow_debug(param_80, param_81);\n    bool _13196 = fa_mesh_fs_params[7].w > 0.0;\n    bool _13203;\n    if (!_13196)\n    {\n        _13203 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _13203 = _13196;\n    }\n    if (_13203)\n    {\n        bool _13219;\n        if (_12626)\n        {\n            _13219 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n        }\n        else\n        {\n            _13219 = _12626;\n        }\n        vec4 _13220;\n        if (_13219)\n        {\n            _13220 = fa_mesh_fs_params[69];\n        }\n        else\n        {\n            _13220 = fa_mesh_fs_params[0];\n        }\n        vec3 _13230 = fa_world_pos - _13220.xyz;\n        float _13236 = dot(_13230, fa_mesh_fs_params[9].xyz);\n        bool _13240 = fa_mesh_fs_params[9].w > 0.5;\n        float _13241;\n        if (_13240)\n        {\n            _13241 = _13236;\n        }\n        else\n        {\n            _13241 = length(_13230);\n        }\n        float _13253 = _13241 - fa_mesh_fs_params[8].x;\n        if (_13253 > 0.0)\n        {\n            float _13262 = fa_mesh_fs_params[7].w * _13253;\n            float tau = _13262 * _13262;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _13278;\n                if (_13240)\n                {\n                    _13278 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _13236);\n                }\n                else\n                {\n                    bool _13298;\n                    if (_12626)\n                    {\n                        _13298 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n                    }\n                    else\n                    {\n                        _13298 = _12626;\n                    }\n                    vec4 _13299;\n                    if (_13298)\n                    {\n                        _13299 = fa_mesh_fs_params[69];\n                    }\n                    else\n                    {\n                        _13299 = fa_mesh_fs_params[0];\n                    }\n                    _13278 = _13299.y;\n                }\n                float _13318 = mix(_13278, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _13241, 0.0, 1.0));\n                float _13322 = fa_world_pos.y - _13318;\n                float _13327 = _13318 - fa_mesh_fs_params[8].z;\n                float _13332 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _13335 = _13327 <= 0.0;\n                bool _13336 = !_13335;\n                bool _13342;\n                if (_13336)\n                {\n                    _13342 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13342 = _13335;\n                }\n                float _13343;\n                if (_13342)\n                {\n                    _13343 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _13343 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _13327, 80.0));\n                }\n                bool _13370;\n                if (_13336)\n                {\n                    _13370 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13370 = _13335;\n                }\n                float _13371;\n                if (_13370)\n                {\n                    _13371 = fa_mesh_fs_params[8].y * _13327;\n                }\n                else\n                {\n                    _13371 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _13327, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _13396 = _13332 <= 0.0;\n                bool _13403;\n                if (!_13396)\n                {\n                    _13403 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13403 = _13396;\n                }\n                float _13404;\n                if (_13403)\n                {\n                    _13404 = fa_mesh_fs_params[8].y * _13332;\n                }\n                else\n                {\n                    _13404 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _13332, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _13431;\n                if (abs(_13322) < 0.001000000047497451305389404296875)\n                {\n                    _13431 = _13343;\n                }\n                else\n                {\n                    _13431 = (_13404 - _13371) / _13322;\n                }\n                tau += (_13253 * max(_13431, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_13241 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _13484 = 1.0 - fa_tr_blend;\n        result /= vec3(_13484);\n        _13548 *= _13484;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_82 = result;\n        vec3 _13501 = fa_retro_depth(param_82);\n        result = _13501;\n    }\n    fa_frag_color = vec4(result, _13548);\n}\n\n",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[71];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D height_height_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _669;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _669 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _669 = uv;\n    }\n    return _669;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _212;\n    if (info.x < 0.0)\n    {\n        _212 = (-1.0) - info.x;\n    }\n    else\n    {\n        _212 = info.x;\n    }\n    int _223 = int(_212);\n    int param = _223 + (level >> 1);\n    vec4 _230 = fa_vt_texel(param);\n    vec2 _235;\n    if ((level & 1) == 0)\n    {\n        _235 = _230.xy;\n    }\n    else\n    {\n        _235 = _230.zw;\n    }\n    vec2 _254 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _257 = fract(uv);\n    vec2 _272 = min(floor((_257 * _254) * vec2(0.0078125)), ceil(_254 * vec2(0.0078125)) - vec2(1.0));\n    int _288 = (int(_235.x) + (int(_272.y) * int(_235.y))) + int(_272.x);\n    int param_1 = (_223 + 8) + (_288 >> 2);\n    vec4 _297 = fa_vt_texel(param_1);\n    int _300 = _288 & 3;\n    float _304;\n    if (_300 == 0)\n    {\n        _304 = _297.x;\n    }\n    else\n    {\n        float _312;\n        if (_300 == 1)\n        {\n            _312 = _297.y;\n        }\n        else\n        {\n            float _320;\n            if (_300 == 2)\n            {\n                _320 = _297.z;\n            }\n            else\n            {\n                _320 = _297.w;\n            }\n            _312 = _320;\n        }\n        _304 = _312;\n    }\n    float _334 = max(_304 - 1.0, 0.0);\n    float _339 = floor(_334 * 0.000244140625);\n    float _344 = _334 - (_339 * 4096.0);\n    float _349 = floor(_344 * 0.015625);\n    vec2 _365 = max(floor(info.yz * exp2(-_339)), vec2(1.0));\n    return vec4((((vec2(_344 - (_349 * 64.0), _349) * 136.0) + vec2(4.0)) + clamp((_257 * _365) - (min(floor(_272 * exp2(float(level) - _339)), ceil(_365 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _365 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _422 = dx * info.yz;\n    vec2 _427 = dy * info.yz;\n    float _431 = dot(_422, _422);\n    float _435 = dot(_427, _427);\n    float _457 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _467 = clamp((0.5 * log2(max(max(min(_431, _435), max(_431, _435) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _457);\n    float _470 = floor(_467);\n    weight = _467 - _470;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_470);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_470 + 1.0, _457));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _497 = dx * tap.zw;\n    vec2 _502 = dy * tap.zw;\n    float _510 = max(length(_497), length(_502)) * side;\n    float _514;\n    if (_510 > 4.0)\n    {\n        _514 = 4.0 / _510;\n    }\n    else\n    {\n        _514 = 1.0;\n    }\n    return vec4(_497 * _514, _502 * _514);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _556 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _562 = min(_556, vec2(128.0) - _556);\n    vec3 _577 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _588 = bvec3(min(_562.x, _562.y) < 2.0);\n    return vec4(vec3(_588.x ? vec3(0.0).x : _577.x, _588.y ? vec3(0.0).y : _577.y, _588.z ? vec3(0.0).z : _577.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _645 = fa_linear_to_srgb(param);\n        c = _645;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _653 = fa_srgb_to_linear(param_1);\n            c = _653;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _103;\n    if (i.front_facing)\n    {\n        _103 = i.world_normal;\n    }\n    else\n    {\n        _103 = -i.world_normal;\n    }\n    vec3 _127 = normalize(i.world_tangent.xyz - (_103 * dot(_103, i.world_tangent.xyz)));\n    vec3 _155 = normalize(((_127 * m.x) + ((cross(_103, _127) * i.world_tangent.w) * m.y)) + (_103 * m.z));\n    vec3 _158;\n    if (i.front_facing)\n    {\n        _158 = _155;\n    }\n    else\n    {\n        _158 = -_155;\n    }\n    return _158;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _696 = dFdx(i.uv);\n    vec2 _700 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[62].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[62];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _696;\n        vec2 param_3 = _700;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _696;\n        vec2 param_9 = _700;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[62].w;\n        vec4 _742 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _696;\n        vec2 param_13 = _700;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[62].w;\n        vec4 _753 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _742.xy, _742.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _753.xy, _753.zw), vec4(param_7));\n        if (fa_mesh_fs_params[62].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[62];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _812 = fa_tex_fix(param_21, param_22);\n    vec4 _1917 = base_t;\n    _1917.x = _812.x;\n    _1917.y = _812.y;\n    _1917.z = _812.z;\n    base_t = _1917;\n    vec4 _827 = (_1917 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1849 = i.world_normal;\n    vec2 _1872 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _849 = dFdx(i.uv);\n        vec2 _853 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[63].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[63];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _849;\n            vec2 param_26 = _853;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _849;\n            vec2 param_32 = _853;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[63].w;\n            vec4 _892 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _849;\n            vec2 param_36 = _853;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[63].w;\n            vec4 _903 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _892.xy, _892.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _903.xy, _903.zw), vec4(param_30));\n            if (fa_mesh_fs_params[63].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[63];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _962 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_962 * 2.0) - vec3(1.0);\n        bool _969 = fa_mesh_fs_params[57].w > 0.5;\n        bool _976;\n        if (_969)\n        {\n            _976 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _976 = _969;\n        }\n        if (_976)\n        {\n            _1872 = m.xy;\n        }\n        else\n        {\n            vec3 _985 = m;\n            vec2 _987 = _985.xy * fa_mesh_fs_params[6].x;\n            vec3 _1926 = _985;\n            _1926.x = _987.x;\n            _1926.y = _987.y;\n            m = _1926;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1926;\n            _1849 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _1001 = dFdx(i.uv);\n    vec2 _1005 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[64].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[64];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _1001;\n        vec2 param_51 = _1005;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _1001;\n        vec2 param_57 = _1005;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[64].w;\n        vec4 _1044 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _1001;\n        vec2 param_61 = _1005;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[64].w;\n        vec4 _1055 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1044.xy, _1044.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1055.xy, _1055.zw), vec4(param_55));\n        if (fa_mesh_fs_params[64].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[64];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1113 = fa_tex_fix(param_69, param_70);\n    vec4 _1930 = mrt;\n    _1930.x = _1113.x;\n    _1930.y = _1113.y;\n    _1930.z = _1113.z;\n    mrt = _1930;\n    vec2 _1139 = dFdx(i.uv);\n    vec2 _1143 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[65];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1139;\n        vec2 param_74 = _1143;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1139;\n        vec2 param_80 = _1143;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[65].w;\n        vec4 _1182 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1139;\n        vec2 param_84 = _1143;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[65].w;\n        vec4 _1193 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1182.xy, _1182.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1193.xy, _1193.zw), vec4(param_78));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[65];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1253 = fa_tex_fix(param_92, param_93);\n    vec2 _1265 = dFdx(i.uv);\n    vec2 _1269 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[66];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1265;\n        vec2 param_97 = _1269;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1265;\n        vec2 param_103 = _1269;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[66].w;\n        vec4 _1308 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1265;\n        vec2 param_107 = _1269;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[66].w;\n        vec4 _1319 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1308.xy, _1308.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1319.xy, _1319.zw), vec4(param_101));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[66];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1383 = fa_tex_fix(param_115, param_116);\n    float _1854 = fa_mesh_fs_params[20].x;\n    float _1855 = fa_mesh_fs_params[20].y;\n    float _1858 = fa_mesh_fs_params[20].z;\n    float _1857 = fa_mesh_fs_params[21].w;\n    float _1860 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1854 *= _1253.y;\n            _1855 *= _1253.z;\n            _1857 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1858 *= mrt.x;\n            _1860 *= mrt.w;\n        }\n    }\n    return Surface(_827.xyz, _827.w, _1849, clamp(fa_mesh_fs_params[5].x * _1113.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1113.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1253.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1383), _1854, _1855, fa_mesh_fs_params[21].xyz, _1857, _1858, fa_mesh_fs_params[20].w, _1860, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _1872);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= mix(0.5, 1.0, texture(height_height_smp, i.uv).x);\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1720 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1720 = -_1720;\n    }\n    vec2 param = fa_uv;\n    vec2 _1551 = fa_retro_uv(param);\n    bool _1559 = fa_mesh_fs_params[70].x > 0.0;\n    bool _1567;\n    if (_1559)\n    {\n        _1567 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _1567 = _1559;\n    }\n    vec4 _1568;\n    if (_1567)\n    {\n        _1568 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _1568 = fa_mesh_fs_params[0];\n    }\n    vec3 _1581 = normalize(_1568.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1720, fa_world_tangent, _1551, fa_vertex_color, _1581, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1720, fa_world_tangent, _1551, fa_vertex_color, _1581, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1596 = normalize(param_3.normal);\n    vec3 _1611 = normalize(vec3(dot(fa_pre_r0, _1596), dot(fa_pre_r1, _1596), dot(fa_pre_r2, _1596)));\n    float _1623 = _1611.z;\n    vec2 e = _1611.xy / vec2((abs(_1611.x) + abs(_1611.y)) + abs(_1623));\n    if (_1623 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1666 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1673;\n    if (_1666)\n    {\n        _1673 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1673 = _1666;\n    }\n    if (_1673)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_663",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_663",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_663",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_663",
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
