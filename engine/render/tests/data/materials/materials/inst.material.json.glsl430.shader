{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "deeac43456ac9813a25e83bad4156030f2536224c398b61dff35f80c798ddae5",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6551[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[71];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 7) in vec3 fa_lm;\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _10227;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _10227 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10227 = uv;\n    }\n    return _10227;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1836 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1843;\n    if (!_1836)\n    {\n        _1843 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1843 = _1836;\n    }\n    bool _1851;\n    if (!_1843)\n    {\n        _1851 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1851 = _1843;\n    }\n    bool _1858;\n    if (!_1851)\n    {\n        _1858 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1858 = _1851;\n    }\n    bool _1865;\n    if (!_1858)\n    {\n        _1865 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1865 = _1858;\n    }\n    if (_1865)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1875 = vec4(world_pos, 1.0);\n    float _1881 = dot(fa_mesh_fs_params[16], _1875);\n    if (!(_1881 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1903 = vec2(dot(fa_mesh_fs_params[14], _1875), dot(fa_mesh_fs_params[15], _1875)) / vec2(_1881);\n    int _1907 = int(fa_mesh_fs_params[18].x);\n    int _1911 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1911) + clamp(int(floor(((_1903.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1911 - 1)) * _1907)) + clamp(int(floor(((_1903.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1907 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1987 = fa_cluster_texel(param);\n    return ivec2(int(_1987.x), int(_1987.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _8531 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _8534 = fwidth(_8531);\n    bool _8537 = fa_mesh_fs_params[25].y > 0.5;\n    bool _8544;\n    if (!_8537)\n    {\n        _8544 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _8544 = _8537;\n    }\n    if (_8544)\n    {\n        fa_rt_slope = min(1.5 * _8534, 0.100000001490116119384765625 * _8531);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _8559 = fa_cluster_lookup(param);\n    fa_cl_slot = _8559.x;\n    fa_cl_local = _8559.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _9797;\n    if (info.x < 0.0)\n    {\n        _9797 = (-1.0) - info.x;\n    }\n    else\n    {\n        _9797 = info.x;\n    }\n    int _9808 = int(_9797);\n    int param = _9808 + (level >> 1);\n    vec4 _9815 = fa_vt_texel(param);\n    vec2 _9820;\n    if ((level & 1) == 0)\n    {\n        _9820 = _9815.xy;\n    }\n    else\n    {\n        _9820 = _9815.zw;\n    }\n    vec2 _9838 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _9841 = fract(uv);\n    vec2 _9855 = min(floor((_9841 * _9838) * vec2(0.0078125)), ceil(_9838 * vec2(0.0078125)) - vec2(1.0));\n    int _9871 = (int(_9820.x) + (int(_9855.y) * int(_9820.y))) + int(_9855.x);\n    int param_1 = (_9808 + 8) + (_9871 >> 2);\n    vec4 _9879 = fa_vt_texel(param_1);\n    int _9882 = _9871 & 3;\n    float _9886;\n    if (_9882 == 0)\n    {\n        _9886 = _9879.x;\n    }\n    else\n    {\n        float _9894;\n        if (_9882 == 1)\n        {\n            _9894 = _9879.y;\n        }\n        else\n        {\n            float _9902;\n            if (_9882 == 2)\n            {\n                _9902 = _9879.z;\n            }\n            else\n            {\n                _9902 = _9879.w;\n            }\n            _9894 = _9902;\n        }\n        _9886 = _9894;\n    }\n    float _9916 = max(_9886 - 1.0, 0.0);\n    float _9921 = floor(_9916 * 0.000244140625);\n    float _9926 = _9916 - (_9921 * 4096.0);\n    float _9930 = floor(_9926 * 0.015625);\n    vec2 _9946 = max(floor(info.yz * exp2(-_9921)), vec2(1.0));\n    return vec4((((vec2(_9926 - (_9930 * 64.0), _9930) * 136.0) + vec2(4.0)) + clamp((_9841 * _9946) - (min(floor(_9855 * exp2(float(level) - _9921)), ceil(_9946 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _9946 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _9999 = dx * info.yz;\n    vec2 _10004 = dy * info.yz;\n    float _10008 = dot(_9999, _9999);\n    float _10012 = dot(_10004, _10004);\n    float _10033 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10042 = clamp((0.5 * log2(max(max(min(_10008, _10012), max(_10008, _10012) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _10033);\n    float _10045 = floor(_10042);\n    weight = _10042 - _10045;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_10045);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_10045 + 1.0, _10033));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _10072 = dx * tap.zw;\n    vec2 _10077 = dy * tap.zw;\n    float _10085 = max(length(_10072), length(_10077)) * side;\n    float _10089;\n    if (_10085 > 4.0)\n    {\n        _10089 = 4.0 / _10085;\n    }\n    else\n    {\n        _10089 = 1.0;\n    }\n    return vec4(_10072 * _10089, _10077 * _10089);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _10131 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _10137 = min(_10131, vec2(128.0) - _10131);\n    vec3 _10150 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _10158 = bvec3(min(_10137.x, _10137.y) < 2.0);\n    return vec4(vec3(_10158.x ? vec3(0.0).x : _10150.x, _10158.y ? vec3(0.0).y : _10150.y, _10158.z ? vec3(0.0).z : _10150.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _10211 = fa_linear_to_srgb(param);\n        c = _10211;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _10219 = fa_srgb_to_linear(param_1);\n            c = _10219;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _691;\n    if (i.front_facing)\n    {\n        _691 = i.world_normal;\n    }\n    else\n    {\n        _691 = -i.world_normal;\n    }\n    vec3 _715 = normalize(i.world_tangent.xyz - (_691 * dot(_691, i.world_tangent.xyz)));\n    vec3 _742 = normalize(((_715 * m.x) + ((cross(_691, _715) * i.world_tangent.w) * m.y)) + (_691 * m.z));\n    vec3 _745;\n    if (i.front_facing)\n    {\n        _745 = _742;\n    }\n    else\n    {\n        _745 = -_742;\n    }\n    return _745;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _10356 = dFdx(i.uv);\n    vec2 _10360 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[62].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[62];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _10356;\n        vec2 param_3 = _10360;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _10356;\n        vec2 param_9 = _10360;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[62].w;\n        vec4 _10400 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _10356;\n        vec2 param_13 = _10360;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[62].w;\n        vec4 _10411 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _10400.xy, _10400.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _10411.xy, _10411.zw), vec4(param_7));\n        if (fa_mesh_fs_params[62].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[62];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _10470 = fa_tex_fix(param_21, param_22);\n    vec4 _14373 = base_t;\n    _14373.x = _10470.x;\n    _14373.y = _10470.y;\n    _14373.z = _10470.z;\n    base_t = _14373;\n    vec4 _10484 = (_14373 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _14033 = i.world_normal;\n    vec2 _14056 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _10504 = dFdx(i.uv);\n        vec2 _10508 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[63].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[63];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _10504;\n            vec2 param_26 = _10508;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _10504;\n            vec2 param_32 = _10508;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[63].w;\n            vec4 _10547 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _10504;\n            vec2 param_36 = _10508;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[63].w;\n            vec4 _10558 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _10547.xy, _10547.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _10558.xy, _10558.zw), vec4(param_30));\n            if (fa_mesh_fs_params[63].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[63];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _10617 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_10617 * 2.0) - vec3(1.0);\n        bool _10624 = fa_mesh_fs_params[57].w > 0.5;\n        bool _10631;\n        if (_10624)\n        {\n            _10631 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _10631 = _10624;\n        }\n        if (_10631)\n        {\n            _14056 = m.xy;\n        }\n        else\n        {\n            vec3 _10640 = m;\n            vec2 _10642 = _10640.xy * fa_mesh_fs_params[6].x;\n            vec3 _14382 = _10640;\n            _14382.x = _10642.x;\n            _14382.y = _10642.y;\n            m = _14382;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _14382;\n            _14033 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _10656 = dFdx(i.uv);\n    vec2 _10660 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[64].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[64];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _10656;\n        vec2 param_51 = _10660;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _10656;\n        vec2 param_57 = _10660;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[64].w;\n        vec4 _10699 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _10656;\n        vec2 param_61 = _10660;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[64].w;\n        vec4 _10710 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _10699.xy, _10699.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _10710.xy, _10710.zw), vec4(param_55));\n        if (fa_mesh_fs_params[64].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[64];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _10768 = fa_tex_fix(param_69, param_70);\n    vec4 _14386 = mrt;\n    _14386.x = _10768.x;\n    _14386.y = _10768.y;\n    _14386.z = _10768.z;\n    mrt = _14386;\n    vec2 _10792 = dFdx(i.uv);\n    vec2 _10796 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[65];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _10792;\n        vec2 param_74 = _10796;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _10792;\n        vec2 param_80 = _10796;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[65].w;\n        vec4 _10835 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _10792;\n        vec2 param_84 = _10796;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[65].w;\n        vec4 _10846 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _10835.xy, _10835.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _10846.xy, _10846.zw), vec4(param_78));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[65];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _10905 = fa_tex_fix(param_92, param_93);\n    vec2 _10917 = dFdx(i.uv);\n    vec2 _10921 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[66];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _10917;\n        vec2 param_97 = _10921;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _10917;\n        vec2 param_103 = _10921;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[66].w;\n        vec4 _10960 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _10917;\n        vec2 param_107 = _10921;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[66].w;\n        vec4 _10971 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _10960.xy, _10960.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _10971.xy, _10971.zw), vec4(param_101));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[66];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _11035 = fa_tex_fix(param_115, param_116);\n    float _14038 = fa_mesh_fs_params[20].x;\n    float _14039 = fa_mesh_fs_params[20].y;\n    float _14042 = fa_mesh_fs_params[20].z;\n    float _14041 = fa_mesh_fs_params[21].w;\n    float _14044 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _14038 *= _10905.y;\n            _14039 *= _10905.z;\n            _14041 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _14042 *= mrt.x;\n            _14044 *= mrt.w;\n        }\n    }\n    return Surface(_10484.xyz, _10484.w, _14033, clamp(fa_mesh_fs_params[5].x * _10768.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _10768.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_10905.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _11035), _14038, _14039, fa_mesh_fs_params[21].xyz, _14041, _14042, fa_mesh_fs_params[20].w, _14044, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _14056);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2067 = rect.zw - rect.xy;\n    vec2 _2071 = _2067 * atlas;\n    vec2 _2075 = ddx * _2071;\n    vec2 _2079 = ddy * _2071;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2067), clamp(0.5 * log2(max(max(dot(_2075, _2075), dot(_2079, _2079)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2112 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2119;\n    if (!_2112)\n    {\n        _2119 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2119 = _2112;\n    }\n    if (_2119)\n    {\n        return;\n    }\n    vec3 _2125 = dFdx(world_pos);\n    vec3 _2128 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2132 = fa_cluster_texel(param);\n    int _2136 = int(_2132.w);\n    if (_2136 < 1)\n    {\n        return;\n    }\n    int _2146 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2146;\n    vec4 _2150 = fa_light_texel(param_1);\n    vec2 _2153 = _2150.yz;\n    int _2157 = int(_2150.w);\n    int param_2 = _2146 + 1;\n    vec4 _2162 = fa_light_texel(param_2);\n    float _2163 = _2162.x;\n    int _2169 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2173 = int(_2132.z);\n    vec3 _2438;\n    for (int k = 0; k < _2136; k++)\n    {\n        int _2186 = _2173 + k;\n        int param_3 = _2157 + (_2186 >> 2);\n        int _2203 = (_2146 + 2) + (int(fa_light_texel(param_3)[_2186 & 3]) * 7);\n        int param_4 = _2203 + 6;\n        vec4 _2208 = fa_light_texel(param_4);\n        if (((int(_2208.w + 0.5) >> _2169) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2203;\n        vec4 _2223 = fa_light_texel(param_5);\n        int param_6 = _2203 + 1;\n        vec4 _2228 = fa_light_texel(param_6);\n        int param_7 = _2203 + 2;\n        vec4 _2233 = fa_light_texel(param_7);\n        vec3 _2236 = _2223.xyz;\n        float _2241 = dot(_2236, world_pos) + _2223.w;\n        vec3 _2243 = _2228.xyz;\n        float _2248 = dot(_2243, world_pos) + _2228.w;\n        vec3 _2250 = _2233.xyz;\n        float _2255 = dot(_2250, world_pos) + _2233.w;\n        bool _2260 = abs(_2241) > 0.5;\n        bool _2268;\n        if (!_2260)\n        {\n            _2268 = abs(_2248) > 0.5;\n        }\n        else\n        {\n            _2268 = _2260;\n        }\n        bool _2276;\n        if (!_2268)\n        {\n            _2276 = abs(_2255) > 0.5;\n        }\n        else\n        {\n            _2276 = _2268;\n        }\n        if (_2276)\n        {\n            continue;\n        }\n        float _2291 = clamp(dot(geo_normal, normalize(_2250)) * _2208.z, 0.0, 1.0);\n        if (_2291 <= 0.0)\n        {\n            continue;\n        }\n        float _2311 = (clamp((0.5 - abs(_2255)) * 10.0, 0.0, 1.0) * _2291) * _2208.x;\n        vec2 _2319 = vec2(_2241 + 0.5, 0.5 - _2248);\n        vec2 _2329 = vec2(dot(_2236, _2125), dot(_2243, _2125));\n        vec2 _2339 = vec2(dot(_2236, _2128), dot(_2243, _2128));\n        int param_8 = _2203 + 5;\n        vec4 _2344 = fa_light_texel(param_8);\n        int param_9 = _2203 + 3;\n        vec4 _2349 = fa_light_texel(param_9);\n        int param_10 = _2203 + 4;\n        vec4 _2354 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2344.xyz;\n        bool _2364 = _2349.z > _2349.x;\n        if (_2364)\n        {\n            vec4 param_11 = _2349;\n            vec2 param_12 = _2319;\n            vec2 param_13 = _2153;\n            vec2 param_14 = _2329;\n            vec2 param_15 = _2339;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2163 > 0.5) && (_2163 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2390 = fa_dc_to_linear(param_16);\n                vec4 _14134 = tx;\n                _14134.x = _2390.x;\n                _14134.y = _2390.y;\n                _14134.z = _2390.z;\n                tx = _14134;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2311 * tex_a) * _2344.w, 0.0, 1.0)));\n        if (_2354.z > _2354.x)\n        {\n            vec4 param_17 = _2354;\n            vec2 param_18 = _2319;\n            vec2 param_19 = _2153;\n            vec2 param_20 = _2329;\n            vec2 param_21 = _2339;\n            vec4 _2434 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2163 > 1.5)\n            {\n                vec3 param_22 = _2434.xyz;\n                vec3 _2444 = fa_dc_to_srgb(param_22);\n                _2438 = _2444;\n            }\n            else\n            {\n                _2438 = _2434.xyz;\n            }\n            vec3 _2453 = (_2438 * 2.0) - vec3(1.0);\n            vec2 _2458 = _2453.xy * _2208.y;\n            vec3 _2480 = (normalize(_2236) * _2458.x) + (normalize(_2243) * _2458.y);\n            vec3 _2483 = normalize(normal);\n            normal = normalize(mix(_2483, normalize((_2483 * max(_2453.z, 0.0500000007450580596923828125)) + (_2480 - (_2483 * dot(_2483, _2480)))), vec3(clamp(_2311 * (_2364 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _11364 = ix < org.x;\n    bool _11373;\n    if (!_11364)\n    {\n        _11373 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11373 = _11364;\n    }\n    bool _11381;\n    if (!_11373)\n    {\n        _11381 = iz < org.y;\n    }\n    else\n    {\n        _11381 = _11373;\n    }\n    bool _11390;\n    if (!_11381)\n    {\n        _11390 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11390 = _11381;\n    }\n    if (_11390)\n    {\n        return 0.0;\n    }\n    int _11400 = ((ix & 31) * 32) + (iz & 31);\n    int _11405 = base + (_11400 >> 2);\n    vec4 _11416 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_11405 & 1023, _11405 >> 10), 0);\n    int _11419 = _11400 & 3;\n    float _11423;\n    if (_11419 == 0)\n    {\n        _11423 = _11416.x;\n    }\n    else\n    {\n        float _11431;\n        if (_11419 == 1)\n        {\n            _11431 = _11416.y;\n        }\n        else\n        {\n            float _11439;\n            if (_11419 == 2)\n            {\n                _11439 = _11416.z;\n            }\n            else\n            {\n                _11439 = _11416.w;\n            }\n            _11431 = _11439;\n        }\n        _11423 = _11431;\n    }\n    return float(y < (_11423 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[67].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _11469 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _11474 = _11469.xz - vec2(0.5);\n    vec2 _11477 = floor(_11474);\n    vec2 _11481 = _11474 - _11477;\n    int _11485 = int(_11477.x);\n    int _11489 = int(_11477.y);\n    int _11493 = int(fa_mesh_fs_params[67].x);\n    ivec2 _11501 = ivec2(int(fa_mesh_fs_params[67].y), int(fa_mesh_fs_params[67].z));\n    int param = _11485;\n    int param_1 = _11489;\n    float _11509 = _11469.y;\n    float param_2 = _11509;\n    int param_3 = _11493;\n    ivec2 param_4 = _11501;\n    int _11517 = _11485 + 1;\n    int param_5 = _11517;\n    int param_6 = _11489;\n    float param_7 = _11509;\n    int param_8 = _11493;\n    ivec2 param_9 = _11501;\n    int _11531 = _11489 + 1;\n    int param_10 = _11485;\n    int param_11 = _11531;\n    float param_12 = _11509;\n    int param_13 = _11493;\n    ivec2 param_14 = _11501;\n    int param_15 = _11517;\n    int param_16 = _11531;\n    float param_17 = _11509;\n    int param_18 = _11493;\n    ivec2 param_19 = _11501;\n    float _11561 = _11481.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _11561), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _11561), _11481.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[68].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _11151 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _11161 = _11151 + vec3(dot(_11151, _11151.yzx + vec3(33.3300018310546875)));\n    return fract((_11161.x + _11161.y) * _11161.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _11175 = floor(p);\n    vec2 _11178 = fract(p);\n    vec2 _11186 = (_11178 * _11178) * (vec2(3.0) - (_11178 * 2.0));\n    vec2 _11191 = mod(_11175, vec2(period));\n    vec2 _11198 = mod(_11175 + vec2(1.0), vec2(period));\n    vec2 param = _11191;\n    vec2 param_1 = vec2(_11198.x, _11191.y);\n    float _11210 = _11186.x;\n    vec2 param_2 = vec2(_11191.x, _11198.y);\n    vec2 param_3 = _11198;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _11210), mix(fa_hash21(param_2), fa_hash21(param_3), _11210), _11186.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _11253 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_11253 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _11261 = xz * 3.0;\n    vec2 _11267 = mod(floor(_11261), vec2(3840.0));\n    vec2 param = _11267 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _11285 = fract(_11261) - vec2(0.5);\n    vec2 param_1 = _11267 + vec2(3.0);\n    vec2 param_2 = _11267 + vec2(29.0);\n    vec2 _11303 = _11285 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _11267 + vec2(17.0);\n    float _11315 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _11318 = length(_11303);\n    float _11323 = _11318 - (_11315 * 0.3499999940395355224609375);\n    return (_11303 / vec2(max(_11318, 9.9999997473787516355514526367188e-05))) * ((sin(_11323 * 70.0) * (((1.0 - _11315) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_11323)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_11285.x), abs(_11285.y))))) * _11253);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _11577 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _11577;\n    float _11581 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _11581;\n    float _11585 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _11585;\n    if (((_11577 <= 0.0) && (_11581 <= 0.0)) && (_11585 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _11603 = 1.0 - fa_shelter(param);\n    float _11605 = wet;\n    float _11606 = _11605 * _11603;\n    wet = _11606;\n    float _11608 = snow;\n    float _11609 = _11608 * _11603;\n    snow = _11609;\n    float _11611 = pud;\n    float _11612 = _11611 * _11603;\n    pud = _11612;\n    if (((_11606 <= 0.0) && (_11609 <= 0.0)) && (_11612 <= 0.0))\n    {\n        return;\n    }\n    vec3 _11627 = s.normal;\n    float _11631 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_11627).y);\n    float _11634 = s.metallic;\n    float _11636 = 1.0 - clamp(_11634, 0.0, 1.0);\n    float _11640 = 1.0 - _11631;\n    float _11641 = wet * _11640;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _11641) * _11636));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _11641);\n    float _11664 = (0.300000011920928955078125 * _11641) * _11636;\n    if (_11664 > s.clearcoat)\n    {\n        s.clearcoat = _11664;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _11677;\n    if (pud > 0.0)\n    {\n        _11677 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _11677 = 0.0;\n    }\n    if (_11677 > 0.0)\n    {\n        vec2 _11695 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _11695 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_11695 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _11728 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _11677) * _11640;\n        if (_11728 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_11728));\n            float _11743 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_11743 > 0.0)\n            {\n                vec2 param_5 = _11695;\n                float param_6 = _11743;\n                float param_7 = fa_footprint;\n                vec2 _11755 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_11755.x, 0.0, _11755.y) * _11728);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _11728));\n            s.metallic *= (1.0 - _11728);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _11728);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _11728);\n            s.clearcoat = max(s.clearcoat, _11728);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_11631 * 0.949999988079071044921875));\n    s.metallic *= _11640;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _11631);\n    s.clearcoat *= _11640;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6476 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6484 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6487 = int(_6476);\n    int _6490 = int(_6484);\n    float _6500 = _6484 - float(_6490);\n    int _6555 = (_6487 * 9) + _6490;\n    int _6575 = ((_6487 + 1) * 9) + _6490;\n    return mix(mix(_6551[_6555], _6551[_6555 + 1], _6500), mix(_6551[_6575], _6551[_6575 + 1], _6500), _6476 - float(_6487));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _13942 = false;\n    float _13943 = 1.0;\n    float _13944 = 1.0;\n    float _13945 = 1.0;\n    float _13946 = 0.0;\n    float _13947 = 0.0;\n    float _13948 = 0.0;\n    float _13949 = 0.0;\n    float _13951 = 1.0;\n    bool _13952 = false;\n    vec3 _13953 = vec3(0.0);\n    float _13954 = 1.0;\n    float _13955 = 1.0;\n    float _13956 = 1.0;\n    float _13957 = 0.0;\n    float _13958 = 0.0;\n    vec3 _13959 = vec3(1.0, 0.0, 0.0);\n    vec3 _13960 = vec3(0.0, 0.0, 1.0);\n    float _13961 = 1.0;\n    float _13962 = 1.0;\n    bool _13963 = false;\n    float _13964 = 0.0;\n    vec3 _13965 = vec3(1.0, 0.0, 0.0);\n    float _13966 = 0.0;\n    float _13967 = 0.0;\n    vec3 _13968 = vec3(1.0);\n    float _13969 = 0.0;\n    float _6634 = clamp(s.specular, 0.0, 1.0);\n    float _6638 = clamp(s.ior, 1.0, 3.0);\n    bool _6643 = (_6634 != 1.0) || (_6638 != 1.5);\n    bool _6651;\n    if (!_6643)\n    {\n        _6651 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6651 = _6643;\n    }\n    if (_6651)\n    {\n        float _6659 = (_6638 - 1.0) / (_6638 + 1.0);\n        f0 = mix(min(vec3(_6659 * _6659) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6634, s.albedo, vec3(metallic));\n        _13943 = mix(_6634, 1.0, metallic);\n        _13942 = true;\n    }\n    float _6686 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6686 > 0.0)\n    {\n        float _6694 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13946 = _6686;\n        _13947 = _6694;\n        float _6701 = _6694 * _6694;\n        _13948 = _6701;\n        _13949 = _6701 * _6701;\n        float _6713 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13951 = _6713;\n        _13944 = 1.0 - (_6686 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6713, 0.0, 1.0), 5.0))));\n        _13942 = true;\n    }\n    vec3 _6732 = max(s.sheen_color, vec3(0.0));\n    float _6741 = max(_6732.x, max(_6732.y, _6732.z));\n    if (_6741 > 0.0)\n    {\n        float _6749 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13952 = true;\n        _13953 = _6732;\n        _13954 = _6749;\n        _13955 = _6749 * _6749;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6749;\n        float _6766 = fa_sheen_albedo(param, param_1);\n        _13957 = _6766;\n        _13956 = 1.0 - min(_6741 * _6766, 1.0);\n        _13942 = true;\n    }\n    _13945 = _13944 * _13956;\n    float _6785 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6785 != 0.0)\n    {\n        vec3 _6800 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6800;\n        if (dot(_6800, _6800) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6812 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6812.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6812.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6812.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6816 = t;\n        vec3 _6817 = normalize(_6816);\n        t = _6817;\n        vec3 _6842 = normalize((_6817 * cos(s.anisotropy_rotation)) + ((cross(n, _6817) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _13959 = _6842;\n        _13960 = cross(n, _6842);\n        float _6852 = roughness * roughness;\n        float _6858 = mix(_6852, 1.0, _6785 * _6785);\n        bool _6860 = _6785 > 0.0;\n        _13961 = _6860 ? _6858 : _6852;\n        _13962 = _6860 ? _6852 : _6858;\n        _13958 = _6785;\n        _13942 = true;\n    }\n    float _6877 = clamp(s.hair, 0.0, 1.0);\n    if (_6877 > 0.0)\n    {\n        vec3 _6892 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6892;\n        if (dot(_6892, _6892) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6903 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6903.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6903.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6903.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6907 = t_1;\n        vec3 _6908 = normalize(_6907);\n        t_1 = _6908;\n        vec3 _6917 = cross(n, _6908) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13965 = normalize((t_1 * s.hair_flow.x) + (_6917 * s.hair_flow.y));\n        }\n        else\n        {\n            _13965 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6917 * sin(s.anisotropy_rotation)));\n        }\n        _13963 = true;\n        _13964 = _6877;\n        _13966 = clamp(s.hair_shift, -1.0, 1.0);\n        _13967 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13968 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _13969 = clamp(s.hair_wrap, 0.0, 1.0) * _6877;\n        _13942 = true;\n    }\n    return FaLayers(_13942, _13943, _13944, _13945, _13946, _13947, _13948, _13949, i.world_normal, _13951, _13952, _13953, _13954, _13955, _13956, _13957, _13958, _13959, _13960, _13961, _13962, _13963, _13964, _13965, _13966, _13967, _13968, _13969);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5636 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5636;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6288 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6293 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6288 > 0.0005000000237487256526947021484375)\n    {\n        if (_6293)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6288;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6288;\n        }\n    }\n    bool _6343 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6343)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6374 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6374)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6293 || _6343) || _6374)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5656 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5659 = _5656.x;\n    float _5661 = _5656.z;\n    vec2 e = vec2(_5659, _5661);\n    if (_5656.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5661)) * ((_5659 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5659)) * ((_5661 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _11843 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _11848 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _11853 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _11858 = fa_light_texel(param_3);\n    bool _11861 = _11858.z < 0.5;\n    bool _11869;\n    if (!_11861)\n    {\n        _11869 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _11869 = _11861;\n    }\n    if (_11869)\n    {\n        return vec3(0.0);\n    }\n    float _11876 = max(_11843.w, 9.9999997473787516355514526367188e-05);\n    vec3 _11879 = _11848.xyz;\n    vec3 _11883 = _11843.xyz;\n    vec3 _11887 = (fa_world_pos - _11883) / vec3(_11876);\n    vec3 _11896 = min(_11887 + vec3(0.5), (_11879 - vec3(0.5)) - _11887);\n    float _11905 = min(_11896.x, min(_11896.y, _11896.z));\n    if (!(_11905 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _11920 = _11879 - vec3(1.0);\n    vec3 _11921 = clamp(_11887, vec3(0.0), _11920);\n    vec3 _11929 = min(floor(_11921), max(_11879 - vec3(2.0), vec3(0.0)));\n    vec3 _11933 = _11921 - _11929;\n    vec3 _11944 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _11876));\n    int _11949 = int(_11853.y + 0.5);\n    float _11954 = 0.3257350027561187744140625 * n.y;\n    float _11958 = 0.3257350027561187744140625 * n.z;\n    float _11962 = 0.3257350027561187744140625 * n.x;\n    float _11969 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11976 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11985 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11992 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12005 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _12012 = 8 + int(_11858.w);\n    float _12039;\n    float _12052;\n    float _12066;\n    for (int k = 0; k < _12012; k++)\n    {\n        float _12025 = float(k & 1);\n        float _12029 = float((k >> 1) & 1);\n        float _12033 = float((k >> 2) & 1);\n        if (_12025 > 0.5)\n        {\n            _12039 = _11933.x;\n        }\n        else\n        {\n            _12039 = 1.0 - _11933.x;\n        }\n        if (_12029 > 0.5)\n        {\n            _12052 = _11933.y;\n        }\n        else\n        {\n            _12052 = 1.0 - _11933.y;\n        }\n        if (_12033 > 0.5)\n        {\n            _12066 = _11933.z;\n        }\n        else\n        {\n            _12066 = 1.0 - _11933.z;\n        }\n        float _12076 = (_12039 * _12052) * _12066;\n        if (!(_12076 > 0.0))\n        {\n            continue;\n        }\n        vec3 _12089 = min(_11929 + vec3(_12025, _12029, _12033), _11920);\n        int _12109 = int(((_11853.x + _12089.x) + (_11848.x * (_12089.y + (_11848.y * _12089.z)))) + 0.5);\n        vec2 _12123 = vec2(float(_12109 % _11949) * 10.0, 1024.0 + (float(_12109 / _11949) * 11.0));\n        vec2 param_4 = _12123 + vec2(9.5, 10.5);\n        vec4 _12131 = fa_gi_fetch(param_4);\n        bool _12134 = _12131.y < 0.5;\n        bool _12143;\n        if (!_12134)\n        {\n            _12143 = _12131.x > _11858.y;\n        }\n        else\n        {\n            _12143 = _12134;\n        }\n        if (_12143)\n        {\n            continue;\n        }\n        vec3 _12155 = _11944 - (_11883 + (_12089 * _11876));\n        float _12158 = length(_12155);\n        vec3 _12164 = _12155 / vec3(max(_12158, 9.9999997473787516355514526367188e-05));\n        float _12174 = max(9.9999997473787516355514526367188e-05, (dot(-_12164, n) + 1.0) * 0.5);\n        float w = _12076 * (_12174 * _12174);\n        vec3 param_5 = _12164;\n        vec2 param_6 = (_12123 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _12193 = fa_gi_fetch(param_6);\n        float _12200 = _12158 / max(_11853.z, 9.9999997473787516355514526367188e-05);\n        float _12203 = _12193.x;\n        if (_12200 > _12203)\n        {\n            float _12216 = max(_12193.y - (_12203 * _12203), 0.0);\n            float _12221 = _12200 - _12203;\n            float _12230 = _12216 / max(_12216 + (_12221 * _12221), 9.9999999600419720025001879548654e-13);\n            w *= ((_12230 * _12230) * _12230);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _12123 + vec2(0.5, 10.5);\n        vec2 param_8 = _12123 + vec2(1.5, 10.5);\n        vec2 param_9 = _12123 + vec2(2.5, 10.5);\n        vec2 param_10 = _12123 + vec2(3.5, 10.5);\n        vec2 param_11 = _12123 + vec2(4.5, 10.5);\n        vec2 param_12 = _12123 + vec2(5.5, 10.5);\n        vec2 param_13 = _12123 + vec2(6.5, 10.5);\n        vec2 param_14 = _12123 + vec2(7.5, 10.5);\n        vec2 param_15 = _12123 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _11954)) + (fa_gi_fetch(param_9).xyz * _11958)) + (fa_gi_fetch(param_10).xyz * _11962)) + (fa_gi_fetch(param_11).xyz * _11969)) + (fa_gi_fetch(param_12).xyz * _11976)) + (fa_gi_fetch(param_13).xyz * _11985)) + (fa_gi_fetch(param_14).xyz * _11992)) + (fa_gi_fetch(param_15).xyz * _12005)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_11905 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _12354;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _12354 = _11858.x;\n    }\n    else\n    {\n        _12354 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_11853.w * _12354);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _12375 = fa_mesh_fs_params[70].x > 0.0;\n    bool _12383;\n    if (_12375)\n    {\n        _12383 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _12383 = _12375;\n    }\n    vec4 _12384;\n    if (_12383)\n    {\n        _12384 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _12384 = fa_mesh_fs_params[0];\n    }\n    vec3 _12396 = normalize(_12384.xyz - fa_world_pos);\n    int _12401 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _12406 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _12406) && (k < 8); k++)\n    {\n        int param = _12401 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _12396;\n        vec3 _12431 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12436 = param_3 * left;\n        acc += (_12431 * _12436);\n        left -= _12436;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _12465 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _12465;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _12506 = vec4(fa_world_pos, 1.0);\n        vec2 _12525 = vec2(dot(fa_mesh_fs_params[26], _12506), dot(fa_mesh_fs_params[27], _12506)) / vec2(max(dot(fa_mesh_fs_params[28], _12506), 9.9999997473787516355514526367188e-05));\n        float _12534;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _12534 = (_12525.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _12534 = 0.5 - (_12525.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_12525.x * 0.5) + 0.5, _12534) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8464;\n    if (fa_lm.z > 0.5)\n    {\n        _8464 = 0.0;\n    }\n    else\n    {\n        _8464 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _8477 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_8464 >= 1.0) && (!_8477))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _8492 = fa_light_texel(param_1);\n    bool _8507;\n    if (_8477)\n    {\n        _8507 = (int(_8492.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _8507 = _8477;\n    }\n    if (_8507)\n    {\n        return 0.0;\n    }\n    bool _8512 = _8464 < 1.0;\n    bool _8518;\n    if (_8512)\n    {\n        _8518 = _8492.w > 0.5;\n    }\n    else\n    {\n        _8518 = _8512;\n    }\n    return _8518 ? _8464 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _8773 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _8779;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _8779 = normalize(_8773);\n    }\n    else\n    {\n        _8779 = normalize(_8773 - world_pos);\n    }\n    vec3 _8794;\n    if (dot(gn, _8779) < 0.0)\n    {\n        _8794 = -gn;\n    }\n    else\n    {\n        _8794 = gn;\n    }\n    return _8794;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1062 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1075 = (c - (ru * hx)) - p;\n        vec3 _1081 = ru * (2.0 * hx);\n        float _1087 = max(dot(_1081, _1081), 9.9999999392252902907785028219223e-09);\n        float _1091 = dot(_1075, _1081);\n        float t = clamp((-_1091) / _1087, 0.0, 1.0);\n        if (_1062)\n        {\n            float _1106 = dot(r, _1081);\n            float _1112 = _1087 - (_1106 * _1106);\n            if (abs(_1112) > (9.9999997473787516355514526367188e-06 * _1087))\n            {\n                t = clamp(((dot(r, _1075) * _1106) - _1091) / _1112, 0.0, 1.0);\n            }\n        }\n        return (p + _1075) + (_1081 * t);\n    }\n    vec3 q = p;\n    float _1144 = dot(r, axis);\n    bool _1152;\n    if (_1062)\n    {\n        _1152 = abs(_1144) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1152 = _1062;\n    }\n    if (_1152)\n    {\n        float _1162 = dot(c - p, axis) / _1144;\n        if (_1162 > 0.0)\n        {\n            q = p + (r * _1162);\n        }\n    }\n    vec3 _1175 = q - c;\n    vec2 xy = vec2(dot(_1175, ru), dot(_1175, uu));\n    if (shape > 0.5)\n    {\n        float _1190 = length(xy);\n        if (_1190 > hx)\n        {\n            xy *= (hx / _1190);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _757 = abs(d);\n    float _759 = _757.x;\n    float _761 = _757.y;\n    bool _762 = _759 >= _761;\n    bool _770;\n    if (_762)\n    {\n        _770 = _759 >= _757.z;\n    }\n    else\n    {\n        _770 = _762;\n    }\n    int _771;\n    if (_770)\n    {\n        _771 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _785;\n        if (_761 >= _757.z)\n        {\n            _785 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _785 = (d.z > 0.0) ? 4 : 5;\n        }\n        _771 = _785;\n    }\n    return _771;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _981 = dot(d, right);\n    float _985 = dot(d, up);\n    float _996;\n    if (((_981 * _981) + (_985 * _985)) > 1.0000000133514319600180897396058e-10)\n    {\n        _996 = atan(_985, _981) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _996 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_996 - floor(_996)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1228 = fa_light_base(param);\n    bool _1232 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1228;\n    vec4 _1236 = fa_light_texel(param_1);\n    int param_2 = _1228 + 1;\n    vec4 _1241 = fa_light_texel(param_2);\n    float _1244 = _1241.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1256 = _1232 && (_1244 > 2.5);\n    fa_light_is_area = _1256;\n    bool _1258 = _1244 < 0.5;\n    vec3 l;\n    if (_1258)\n    {\n        l = normalize(_1236.xyz);\n        if (_1232)\n        {\n            int param_3 = _1228 + 6;\n            vec4 _1272 = fa_light_texel(param_3);\n            if (_1272.z > 0.5)\n            {\n                int param_4 = _1228 + 4;\n                vec4 _1282 = fa_light_texel(param_4);\n                int param_5 = _1228 + 5;\n                vec4 _1287 = fa_light_texel(param_5);\n                vec2 param_6 = _1272.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1282.xyz) * _1282.w, (-dot(world_pos, _1287.xyz)) * _1287.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1317 = _1236.xyz;\n        vec3 _1319 = _1317 - world_pos;\n        vec3 to_light = _1319;\n        float _1322 = length(_1319);\n        float reach = _1322;\n        bool front = true;\n        if (_1256)\n        {\n            int param_8 = _1228 + 7;\n            reach = max(_1322 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1228 + 4;\n            vec4 _1346 = fa_light_texel(param_9);\n            int param_10 = _1228 + 5;\n            vec4 _1351 = fa_light_texel(param_10);\n            int param_11 = _1228 + 6;\n            vec4 _1356 = fa_light_texel(param_11);\n            float _1357 = _1356.w;\n            int param_12 = _1228 + 2;\n            vec3 _1364 = normalize(fa_light_texel(param_12).xyz);\n            bool _1366 = _1357 > 1.5;\n            bool _1374;\n            if (!_1366)\n            {\n                _1374 = dot(_1364, to_light) < 0.0;\n            }\n            else\n            {\n                _1374 = _1366;\n            }\n            front = _1374;\n            vec3 r = vec3(0.0);\n            bool _1381 = fa_mesh_fs_params[70].x > 0.0;\n            bool _1392;\n            if (_1381)\n            {\n                _1392 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n            }\n            else\n            {\n                _1392 = _1381;\n            }\n            vec4 _1393;\n            if (_1392)\n            {\n                _1393 = fa_mesh_fs_params[69];\n            }\n            else\n            {\n                _1393 = fa_mesh_fs_params[0];\n            }\n            vec3 _1406 = _1393.xyz - world_pos;\n            bool _1410 = dot(n, n) > 0.5;\n            bool _1418;\n            if (_1410)\n            {\n                _1418 = dot(_1406, _1406) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1418 = _1410;\n            }\n            if (_1418)\n            {\n                r = reflect(-normalize(_1406), normalize(n));\n            }\n            vec3 param_13 = _1317;\n            vec3 param_14 = _1364;\n            vec3 param_15 = _1346.xyz;\n            vec3 param_16 = _1351.xyz;\n            float param_17 = _1346.w;\n            float param_18 = _1351.w;\n            float param_19 = _1357;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1454 = length(to_light);\n        dist = _1454;\n        l = to_light / vec3(max(_1454, 9.9999997473787516355514526367188e-05));\n        float _1468 = reach / max(_1236.w, 0.001000000047497451305389404296875);\n        float _1474 = clamp(1.0 - (_1468 * _1468), 0.0, 1.0);\n        float _1476;\n        if (front)\n        {\n            _1476 = _1474 * _1474;\n        }\n        else\n        {\n            _1476 = 0.0;\n        }\n        atten = _1476;\n        bool _1487 = _1244 < 2.5;\n        if ((_1244 > 1.5) && _1487)\n        {\n            int param_22 = _1228 + 2;\n            vec4 _1495 = fa_light_texel(param_22);\n            float _1505 = _1495.w;\n            int param_23 = _1228 + 3;\n            vec4 _1510 = fa_light_texel(param_23);\n            float _1511 = _1510.x;\n            float cos_inner = _1511;\n            if (_1511 > 1.5)\n            {\n                cos_inner = mix(_1505, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1505, cos_inner, dot(-l, normalize(_1495.xyz)));\n        }\n        if (_1232 && (_1244 < 1.5))\n        {\n            int param_24 = _1228 + 6;\n            vec4 _1535 = fa_light_texel(param_24);\n            if (_1535.z > 0.5)\n            {\n                vec3 _1543 = -to_light;\n                int param_25 = _1228 + 4;\n                int param_26 = _1228 + 5;\n                vec3 _1557 = fa_light_texel(param_25).xyz;\n                vec3 _1561 = fa_light_texel(param_26).xyz;\n                vec3 _1570 = vec3(dot(_1543, _1557), dot(_1543, _1561), dot(_1543, cross(_1557, _1561)));\n                vec3 param_27 = _1570;\n                int _1574 = fa_cube_face(param_27);\n                int param_28 = _1574;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1601 = vec2(dot(_1570, cross(param_29, param_30)), dot(_1570, param_30)) / vec2(max(dot(_1570, param_29), 9.9999997473787516355514526367188e-05));\n                int _1605 = _1574 / 3;\n                vec2 param_31 = _1535.xy + (vec2(float(_1574 - (_1605 * 3)), float(_1605)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1601.x), 0.5 - (0.5 * _1601.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1228 + 7;\n            vec4 _1635 = fa_light_texel(param_33);\n            if (_1635.z > 0.5)\n            {\n                int param_34 = _1228 + 2;\n                int param_35 = _1228 + 4;\n                int param_36 = _1228 + 5;\n                vec2 param_37 = _1635.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1232 && _1487)\n            {\n                int param_42 = _1228 + 6;\n                vec4 _1682 = fa_light_texel(param_42);\n                int param_43 = _1228 + 7;\n                vec4 _1687 = fa_light_texel(param_43);\n                bool _1690 = _1682.z > 0.5;\n                bool _1697;\n                if (!_1690)\n                {\n                    _1697 = _1687.z > 0.5;\n                }\n                else\n                {\n                    _1697 = _1690;\n                }\n                if (_1697)\n                {\n                    int param_44 = _1228 + 2;\n                    vec4 _1704 = fa_light_texel(param_44);\n                    vec3 _1708 = normalize(_1704.xyz);\n                    int param_45 = _1228 + 4;\n                    vec4 _1713 = fa_light_texel(param_45);\n                    int param_46 = _1228 + 5;\n                    vec4 _1718 = fa_light_texel(param_46);\n                    if (_1690)\n                    {\n                        vec3 _1726 = -to_light;\n                        float _1733 = _1704.w;\n                        float _1749 = 0.5 / max(dot(_1726, _1708) * (sqrt(max(1.0 - (_1733 * _1733), 0.0)) / max(_1733, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1682.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1726, _1713.xyz) * _1749), 0.5 - (dot(_1726, _1718.xyz) * _1749));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1687.z > 0.5)\n                    {\n                        vec2 param_49 = _1687.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1708;\n                        vec3 param_52 = _1713.xyz;\n                        vec3 param_53 = _1718.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _13930 = _1241.xyz * atten;\n    if (_1232)\n    {\n        _13930 *= fa_light_tint;\n    }\n    int _1818;\n    if (_1258)\n    {\n        _1818 = 0;\n    }\n    else\n    {\n        _1818 = ((_1244 > 1.5) && (_1244 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _13930, atten, 1.0, dist, _1818);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2562;\n    if (i == 0)\n    {\n        _2562 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2580;\n        if (i == 1)\n        {\n            _2580 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2588;\n            if (i == 2)\n            {\n                _2588 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2588 = fa_shadows[24].w;\n            }\n            _2580 = _2588;\n        }\n        _2562 = _2580;\n    }\n    return _2562;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3031 = fa_vsm_texel(param);\n    int _3034 = entry & 3;\n    float _3037;\n    if (_3034 == 0)\n    {\n        _3037 = _3031.x;\n    }\n    else\n    {\n        float _3045;\n        if (_3034 == 1)\n        {\n            _3045 = _3031.y;\n        }\n        else\n        {\n            float _3053;\n            if (_3034 == 2)\n            {\n                _3053 = _3031.z;\n            }\n            else\n            {\n                _3053 = _3031.w;\n            }\n            _3045 = _3053;\n        }\n        _3037 = _3045;\n    }\n    return _3037;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3080 = 0.125 * exp2(float(level));\n    float _3086 = exp2(float(got - level));\n    float _3109 = _3080 * _3086;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3080)) + vec2(0.5))) / vec2(_3086)) * _3109), _3109, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3128 = 0.125 * exp2(float(level));\n    vec2 _3137 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3128));\n    float _3139 = _3137.x;\n    bool _3140 = _3139 < 0.0;\n    bool _3147;\n    if (!_3140)\n    {\n        _3147 = _3137.y < 0.0;\n    }\n    else\n    {\n        _3147 = _3140;\n    }\n    bool _3154;\n    if (!_3147)\n    {\n        _3154 = _3139 >= 64.0;\n    }\n    else\n    {\n        _3154 = _3147;\n    }\n    bool _3161;\n    if (!_3154)\n    {\n        _3161 = _3137.y >= 64.0;\n    }\n    else\n    {\n        _3161 = _3154;\n    }\n    if (_3161)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3177 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3137)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3177.y * 64) + _3177.x;\n    float _3189 = fa_vsm_entry(param, param_1);\n    if (_3189 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3201 = (int(_3189 + 0.5) >> 14) & 15;\n    if (_3201 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3201;\n        vec2 param_4 = _3137;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3189);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3137 * _3128), _3128, _3189);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3238 = int(found.w + 0.5);\n    int _3246 = (_3238 & 16383) - 1;\n    int _3252 = int(fa_shadows[44].w + 0.5);\n    float _3256 = found.z * 0.0078125;\n    float _3261;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3261 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3261 = found.z * 0.01171875;\n    }\n    float _3274 = _3261 * b.z;\n    int _3300 = _3246 / _3252;\n    vec2 _3311 = vec2(float(_3246 - (_3300 * _3252)), float(_3300)) * 136.0;\n    uv = ((_3311 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3274)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3311 + vec2(0.5)) / fa_shadows[46].xy, (_3311 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3345 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3350;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3350 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3350 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3274)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3350 * (1.0 + (0.5 * b.w))) / _3345), _3256, _3345, ((_3256 * min(b.w, 3.0)) * 0.5) / _3345);\n    fa_vsm_fresh = float(_3238 >> 18);\n    return (_3238 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2878 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2883 = clamp(dot(n, l), 0.0, 1.0);\n    float _2889 = sqrt(1.0 - (_2883 * _2883));\n    float _2897 = min(_2889 / max(_2883, 0.20000000298023223876953125), 4.0);\n    float _2902;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2902 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2902 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2927 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2902 * _2889)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2927.xy;\n    z = vec4(0.0);\n    float _2935 = _2927.x;\n    bool _2938 = _2935 < rect.x;\n    bool _2947;\n    if (!_2938)\n    {\n        _2947 = _2935 > rect.z;\n    }\n    else\n    {\n        _2947 = _2938;\n    }\n    bool _2956;\n    if (!_2947)\n    {\n        _2956 = _2927.y < rect.y;\n    }\n    else\n    {\n        _2956 = _2947;\n    }\n    bool _2965;\n    if (!_2956)\n    {\n        _2965 = _2927.y > rect.w;\n    }\n    else\n    {\n        _2965 = _2956;\n    }\n    bool _2972;\n    if (!_2965)\n    {\n        _2972 = _2927.z > 1.0;\n    }\n    else\n    {\n        _2972 = _2965;\n    }\n    if (_2972)\n    {\n        return false;\n    }\n    float _2981;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2981 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2981 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2927.z - ((_2981 * (1.0 + (0.5 * _2897))) / _2878), fa_shadows[ci * 1 + 20].x, _2878, ((fa_shadows[ci * 1 + 20].x * min(_2897, 3.0)) * 0.5) / _2878);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2621 = fa_shadow_depth(param, param_1);\n    float _2625;\n    if (conv.x < 0.5)\n    {\n        _2625 = _2621;\n    }\n    else\n    {\n        _2625 = (conv.y * conv.z) / (conv.z - (_2621 * (conv.z - conv.y)));\n    }\n    return _2625;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2523;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[70].x)\n    {\n        _2523 = fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _2523 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2523, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2671 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2677 = vec2(cos(_2671), sin(_2671));\n    vec2 dir = _2677;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2686;\n        if (k < 0.0)\n        {\n            _2686 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2686 = k;\n        }\n        float _2709 = clamp((_2686 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2727 = sqrt((float(i) + 0.5) * 0.0625) * _2709;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2727));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2741 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2741 < (zr - (_2727 * plane)))\n            {\n                sum += _2741;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2769 = sum / cnt;\n        float _2779;\n        if (k < 0.0)\n        {\n            _2779 = (-k) / max(_2769, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2779 = k;\n        }\n        fa_shadow_want = ((max(zr - _2769, 0.0) * unit) * _2779) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2677;\n    }\n    float lit = 0.0;\n    int _2813 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2813; i_1++)\n    {\n        float _2832 = sqrt((float(i_1) + 0.5) / float(_2813)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2832));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2832 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2813);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4334 = int(fa_shadows[25].x + 0.5);\n    if (_4334 < 1)\n    {\n        return 1.0;\n    }\n    bool _4343 = fa_shadows[29].y > 0.5;\n    float _4353 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4356;\n    if (_4343)\n    {\n        _4356 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4334 - 1;\n        _4356 = fa_shadow_split_at(param);\n    }\n    if (_4353 > _4356)\n    {\n        return 1.0;\n    }\n    int _4378 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4343)\n    {\n        int _4395 = int(fa_shadows[45].w + 0.5);\n        float _4410 = log2(max(((fa_shadows[45].x * _4353) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4415 = clamp(int(floor(_4410)), 0, _4395);\n        own = _4415;\n        if (((fa_shadows[25].y > 0.0) && (_4410 > 0.0)) && (_4415 < _4395))\n        {\n            t = clamp((fract(_4410) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4440 = (_4378 == 2) && (own < _4395);\n        wide = _4440;\n        int _4442;\n        if (_4440)\n        {\n            _4442 = min((own + 2), _4395);\n        }\n        else\n        {\n            _4442 = own;\n        }\n        m = _4442;\n        end = _4395 + 1;\n        tries = _4395 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4458 = _4334 > 1;\n        bool _4465;\n        if (_4458)\n        {\n            _4465 = _4353 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4465 = _4458;\n        }\n        if (_4465)\n        {\n            m = 1;\n        }\n        bool _4469 = _4334 > 2;\n        bool _4476;\n        if (_4469)\n        {\n            _4476 = _4353 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4476 = _4469;\n        }\n        if (_4476)\n        {\n            m = 2;\n        }\n        bool _4480 = _4334 > 3;\n        bool _4487;\n        if (_4480)\n        {\n            _4487 = _4353 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4487 = _4480;\n        }\n        if (_4487)\n        {\n            m = 3;\n        }\n        int _4491 = min(_4334, 4);\n        end = _4491;\n        tries = _4491;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4343)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4527 = clamp(dot(n, l), 0.0, 1.0);\n        float _4533 = sqrt(1.0 - (_4527 * _4527));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4533, min(_4533 / max(_4527, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4626;\n    int _4697;\n    float _4725;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4343)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4580 = fa_vsm_page_at(param_1, param_2);\n            float _4582 = _4580.w;\n            bool _4583 = _4582 >= 0.0;\n            has = _4583;\n            none = (_4582 > (-1.5)) && (!_4583);\n            if (_4583)\n            {\n                vec4 param_3 = _4580;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4603 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4603;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4619 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4619;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4626 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4626 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4378;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4626;\n            float _4668 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4668;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4697 = end;\n            }\n            else\n            {\n                _4697 = m + 1;\n            }\n            m = _4697;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4343)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4725 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4725 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4744 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4725, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4353 - (fa_shadow_split_at(param_29) - _4744)) / _4744, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4343)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4343)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4793 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4353 - (fa_shadows[24].x - _4793)) / _4793, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4814;\n        if ((found + 1) < _4334)\n        {\n            _4814 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4814 = 1.0;\n        }\n        s = mix(s, _4814, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4986 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4992;\n    if (_4986)\n    {\n        _4992 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4992 = _4986;\n    }\n    if (_4992)\n    {\n        float _5006 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5014 = vec4(fa_world_pos, 1.0);\n        float _5020 = dot(fa_mesh_fs_params[28], _5014);\n        if (_5020 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5039 = vec2(dot(fa_mesh_fs_params[26], _5014), dot(fa_mesh_fs_params[27], _5014)) / vec2(_5020);\n            float _5044 = (_5039.x * 0.5) + 0.5;\n            float _5048;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5048 = (_5039.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5048 = 0.5 - (_5039.y * 0.5);\n            }\n            bool _5064 = _5044 >= 0.0;\n            bool _5070;\n            if (_5064)\n            {\n                _5070 = _5044 < 1.0;\n            }\n            else\n            {\n                _5070 = _5064;\n            }\n            bool _5076;\n            if (_5070)\n            {\n                _5076 = _5048 >= 0.0;\n            }\n            else\n            {\n                _5076 = _5070;\n            }\n            bool _5082;\n            if (_5076)\n            {\n                _5082 = _5048 < 1.0;\n            }\n            else\n            {\n                _5082 = _5076;\n            }\n            if (_5082)\n            {\n                vec4 _5107 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5044, _5048) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _5110 = _5107.w > 0.5;\n                bool _5126;\n                if (_5110)\n                {\n                    _5126 = abs(_5006 - _5107.x) <= (((0.00200000009499490261077880859375 * _5006) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5126 = _5110;\n                }\n                if (_5126)\n                {\n                    rt_hit = true;\n                    rt_vis = _5107.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5133 = !rt_hit;\n    bool _5140;\n    if (!_5133)\n    {\n        _5140 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5140 = _5133;\n    }\n    if (_5140)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _5149 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5149;\n    }\n    if (rt_hit)\n    {\n        float _5156;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _5156 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5156 = rt_vis;\n        }\n        return _5156;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _5179 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _5182 = _5179.w > 0.5;\n    bool _5192;\n    if (_5182)\n    {\n        _5192 = abs(d - _5179.x) <= tol;\n    }\n    else\n    {\n        _5192 = _5182;\n    }\n    if (_5192)\n    {\n        best = min(best, mod(floor(_5179.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3409 = int(face.y + 0.5);\n    int _3420 = 32 >> _3409;\n    int _3423 = 32 >> ((want < _3409) ? _3409 : want);\n    int n = _3423;\n    vec2 _3435 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3447 = ivec2(clamp(floor(_3435 * float(_3423)), vec2(0.0), vec2(float(_3423 - 1))));\n    ivec2 page = _3447;\n    int _3465 = (((((_3420 * _3420) - (_3423 * _3423)) * 4) / 3) + (_3447.y * _3423)) + _3447.x;\n    int param = int(face.x + 0.5) + (_3465 >> 2);\n    vec4 _3475 = fa_light_texel(param);\n    int _3478 = _3465 & 3;\n    float _3482;\n    if (_3478 == 0)\n    {\n        _3482 = _3475.x;\n    }\n    else\n    {\n        float _3490;\n        if (_3478 == 1)\n        {\n            _3490 = _3475.y;\n        }\n        else\n        {\n            float _3498;\n            if (_3478 == 2)\n            {\n                _3498 = _3475.z;\n            }\n            else\n            {\n                _3498 = _3475.w;\n            }\n            _3490 = _3498;\n        }\n        _3482 = _3490;\n    }\n    if (_3482 < 0.5)\n    {\n        return -1;\n    }\n    int _3517 = int(_3482 + 0.5);\n    int _3521 = (_3517 >> 14) & 15;\n    int _3523 = 32 >> _3521;\n    n = _3523;\n    float _3526 = float(_3523);\n    page = ivec2(clamp(floor(_3435 * _3526), vec2(0.0), vec2(float(_3523 - 1))));\n    int _3538 = (_3517 & 16383) - 1;\n    int _3543 = int(fa_shadows[44].w + 0.5);\n    float _3554 = ((2.0 * face.z) * q.z) / (_3526 * 128.0);\n    float _3559;\n    if (biases.y > 0.0)\n    {\n        _3559 = biases.y;\n    }\n    else\n    {\n        _3559 = 1.5 * _3554;\n    }\n    vec3 _3573 = q + (dq * _3559);\n    float _3581 = _3573.z;\n    int _3601 = _3538 / _3543;\n    vec2 _3611 = vec2(float(_3538 - (_3601 * _3543)), float(_3601)) * 136.0;\n    uv = ((_3611 + vec2(4.0)) + clamp(((((_3573.xy / vec2((2.0 * face.z) * max(_3581, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3611 + vec2(0.5)) / fa_shadows[46].xy, (_3611 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3641;\n    if (biases.x > 0.0)\n    {\n        _3641 = biases.x;\n    }\n    else\n    {\n        _3641 = 1.5 * _3554;\n    }\n    z = vec4(_3581 - (_3641 * (1.0 + (0.5 * biases.z))), _3554, (_3554 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3517 >> 18);\n    return _3521;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3675 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3682;\n    if (!_3675)\n    {\n        _3682 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3682 = _3675;\n    }\n    if (_3682)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3695 = fa_light_texel(param);\n    float _3696 = _3695.x;\n    if (_3696 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3705 = int(_3696 + 0.5);\n    int param_1 = _3705;\n    vec4 _3709 = fa_light_texel(param_1);\n    int param_2 = _3705 + 1;\n    vec4 _3714 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3717 = _3709.y;\n    if (_3717 > 0.0)\n    {\n        float _3734 = 1.0 - smoothstep(0.75 * _3717, _3717, length(world - fa_shadows[27].xyz));\n        fade = _3734;\n        if (_3734 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3742 = _3709.x;\n    bool _3743 = _3742 > 2.5;\n    int face = 0;\n    bool _3747 = _3742 > 3.5;\n    bool _3759;\n    if (!_3747)\n    {\n        bool _3752 = !_3743;\n        bool _3758;\n        if (_3752)\n        {\n            _3758 = _3742 > 1.5;\n        }\n        else\n        {\n            _3758 = _3752;\n        }\n        _3759 = _3758;\n    }\n    else\n    {\n        _3759 = _3747;\n    }\n    if (_3759)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3773 = clamp(dot(n, l), 0.0, 1.0);\n    float _3779 = sqrt(1.0 - (_3773 * _3773));\n    int _3784 = int(_3709.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3743)\n    {\n        int param_4 = _3705 + 2;\n        vec4 _3803 = fa_light_texel(param_4);\n        int param_5 = (_3705 + 3) + face;\n        vec4 _3810 = fa_light_texel(param_5);\n        if (_3810.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3821 = world - lpos;\n        vec3 axis;\n        if (_3747)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3821;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3779;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3705 + 4;\n            vec3 _3851 = fa_light_texel(param_12).xyz;\n            int param_13 = _3705 + 5;\n            vec3 _3857 = fa_light_texel(param_13).xyz;\n            int param_14 = _3705 + 6;\n            vec3 _3863 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3821, _3851), dot(_3821, _3857), dot(_3821, _3863));\n            vec3 _3883 = vec3(dot(n, _3851), dot(n, _3857), dot(n, _3863));\n            axis = _3883;\n            dq = _3883 * _3779;\n        }\n        planes = _3803.xy;\n        bool _3893 = q.z < _3803.x;\n        bool _3902;\n        if (!_3893)\n        {\n            _3902 = q.z > planes.y;\n        }\n        else\n        {\n            _3902 = _3893;\n        }\n        bool _3915;\n        if (!_3902)\n        {\n            _3915 = abs(q.x) > (_3803.w * q.z);\n        }\n        else\n        {\n            _3915 = _3902;\n        }\n        bool _3928;\n        if (!_3915)\n        {\n            _3928 = abs(q.y) > (_3803.w * q.z);\n        }\n        else\n        {\n            _3928 = _3915;\n        }\n        if (_3928)\n        {\n            return 1.0;\n        }\n        float _3935 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3714.xy, min(sqrt(1.0 - (_3935 * _3935)) / max(abs(dot(n, _3821)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3810.xy, _3803.w, 0.0);\n        int _4008 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3803.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3714.z)), int(_3810.z + 0.5), 5);\n        own = _4008;\n        bool _4013 = (_3784 == 2) && (_4008 < 5);\n        wide = _4013;\n        tries = _4013 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4022 = (_3705 + 2) + (face * 6);\n        int param_15 = _4022;\n        int param_16 = _4022 + 1;\n        int param_17 = _4022 + 3;\n        vec4 _4036 = fa_light_texel(param_17);\n        int param_18 = _4022 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4022 + 5;\n        vec4 _4045 = fa_light_texel(param_19);\n        float _4057 = _4045.x * max(dot(_4036, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4074 = clamp(dot(n, _4036.xyz), -1.0, 1.0);\n        float _4093 = min(sqrt(1.0 - (_4074 * _4074)) / max(abs(dot(n, world - lpos)) / max(dot(_4036, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4096 = _3714.y;\n        float _4098;\n        if (_4096 > 0.0)\n        {\n            _4098 = _4096;\n        }\n        else\n        {\n            _4098 = 1.5 * _4057;\n        }\n        vec4 _4118 = vec4(world + (n * (_4098 * _3779)), 1.0);\n        float _4122 = dot(_4036, _4118);\n        if (_4122 < _4045.y)\n        {\n            return 1.0;\n        }\n        vec2 _4139 = vec2(dot(fa_light_texel(param_15), _4118), dot(fa_light_texel(param_16), _4118)) / vec2(_4122);\n        uv = _4139;\n        bool _4144 = _4139.x < rect.x;\n        bool _4153;\n        if (!_4144)\n        {\n            _4153 = uv.x > rect.z;\n        }\n        else\n        {\n            _4153 = _4144;\n        }\n        bool _4162;\n        if (!_4153)\n        {\n            _4162 = uv.y < rect.y;\n        }\n        else\n        {\n            _4162 = _4153;\n        }\n        bool _4171;\n        if (!_4162)\n        {\n            _4171 = uv.y > rect.w;\n        }\n        else\n        {\n            _4171 = _4162;\n        }\n        if (_4171)\n        {\n            return 1.0;\n        }\n        float _4177 = _3714.x;\n        float _4179;\n        if (_4177 > 0.0)\n        {\n            _4179 = _4177;\n        }\n        else\n        {\n            _4179 = 1.5 * _4057;\n        }\n        z = vec4(_4122 - (_4179 * (1.0 + (0.5 * _4093))), _4057, (_4057 * min(_4093, 3.0)) * 0.5, 0.0);\n        planes = _4045.yz;\n    }\n    float s = -1.0;\n    int _4219;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4251;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3743)\n        {\n            if (wide)\n            {\n                _4219 = min((own + 2), 5);\n            }\n            else\n            {\n                _4219 = own;\n            }\n            int param_20 = _4219;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4240 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4240;\n            if (_4240 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4251 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4251 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3784;\n        float param_37 = _3709.w;\n        float param_38 = _4251;\n        float _4294 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4294 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4294;\n        if (_3743)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4314;\n    if (s < 0.0)\n    {\n        _4314 = 1.0;\n    }\n    else\n    {\n        _4314 = mix(1.0, s, fade);\n    }\n    return _4314;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5212 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5218;\n    if (_5212)\n    {\n        _5218 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5218 = _5212;\n    }\n    bool _5224;\n    if (_5218)\n    {\n        _5224 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5224 = _5218;\n    }\n    if (_5224)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5236 = fa_light_texel(param);\n        float _5237 = _5236.z;\n        if (_5237 > 0.5)\n        {\n            traced = true;\n            float _5250 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5256 = ((0.00200000009499490261077880859375 * _5250) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5262 = vec4(world, 1.0);\n            float _5267 = dot(fa_mesh_fs_params[28], _5262);\n            if (_5267 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5284 = vec2(dot(fa_mesh_fs_params[26], _5262), dot(fa_mesh_fs_params[27], _5262)) / vec2(_5267);\n                float _5289 = (_5284.x * 0.5) + 0.5;\n                float _5293;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5293 = (_5284.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5293 = 0.5 - (_5284.y * 0.5);\n                }\n                bool _5309 = _5289 >= 0.0;\n                bool _5315;\n                if (_5309)\n                {\n                    _5315 = _5289 < 1.0;\n                }\n                else\n                {\n                    _5315 = _5309;\n                }\n                bool _5321;\n                if (_5315)\n                {\n                    _5321 = _5293 >= 0.0;\n                }\n                else\n                {\n                    _5321 = _5315;\n                }\n                bool _5327;\n                if (_5321)\n                {\n                    _5327 = _5293 < 1.0;\n                }\n                else\n                {\n                    _5327 = _5321;\n                }\n                if (_5327)\n                {\n                    ivec2 _5334 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5345 = clamp(ivec2(vec2(_5289, _5293) * fa_mesh_fs_params[24].zw), ivec2(0), _5334 - ivec2(1));\n                    float _5349;\n                    if (_5237 < 1.5)\n                    {\n                        _5349 = 1.0;\n                    }\n                    else\n                    {\n                        _5349 = (_5237 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5364 = texelFetch(fa_screen_tex_fa_shadow_smp, _5345, 0);\n                    bool _5367 = _5364.w > 0.5;\n                    bool _5377;\n                    if (_5367)\n                    {\n                        _5377 = abs(_5250 - _5364.x) <= _5256;\n                    }\n                    else\n                    {\n                        _5377 = _5367;\n                    }\n                    if (_5377)\n                    {\n                        best = mod(floor(_5364.z / _5349), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5345 + ivec2(-1);\n                        ivec2 param_2 = _5334;\n                        float param_3 = _5250;\n                        float param_4 = _5256;\n                        float param_5 = _5349;\n                        float param_6 = best;\n                        float _5402 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5402;\n                        ivec2 param_7 = _5345 + ivec2(0, -1);\n                        ivec2 param_8 = _5334;\n                        float param_9 = _5250;\n                        float param_10 = _5256;\n                        float param_11 = _5349;\n                        float param_12 = _5402;\n                        float _5417 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5417;\n                        ivec2 param_13 = _5345 + ivec2(1, -1);\n                        ivec2 param_14 = _5334;\n                        float param_15 = _5250;\n                        float param_16 = _5256;\n                        float param_17 = _5349;\n                        float param_18 = _5417;\n                        float _5432 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5432;\n                        ivec2 param_19 = _5345 + ivec2(-1, 0);\n                        ivec2 param_20 = _5334;\n                        float param_21 = _5250;\n                        float param_22 = _5256;\n                        float param_23 = _5349;\n                        float param_24 = _5432;\n                        float _5447 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5447;\n                        ivec2 param_25 = _5345 + ivec2(1, 0);\n                        ivec2 param_26 = _5334;\n                        float param_27 = _5250;\n                        float param_28 = _5256;\n                        float param_29 = _5349;\n                        float param_30 = _5447;\n                        float _5462 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5462;\n                        ivec2 param_31 = _5345 + ivec2(-1, 1);\n                        ivec2 param_32 = _5334;\n                        float param_33 = _5250;\n                        float param_34 = _5256;\n                        float param_35 = _5349;\n                        float param_36 = _5462;\n                        float _5477 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5477;\n                        ivec2 param_37 = _5345 + ivec2(0, 1);\n                        ivec2 param_38 = _5334;\n                        float param_39 = _5250;\n                        float param_40 = _5256;\n                        float param_41 = _5349;\n                        float param_42 = _5477;\n                        float _5492 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5492;\n                        ivec2 param_43 = _5345 + ivec2(1);\n                        ivec2 param_44 = _5334;\n                        float param_45 = _5250;\n                        float param_46 = _5256;\n                        float param_47 = _5349;\n                        float param_48 = _5492;\n                        float _5507 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5507;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5510 = !traced;\n    bool _5517;\n    if (!_5510)\n    {\n        _5517 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5517 = _5510;\n    }\n    if (_5517)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5530 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5530;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7662 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7669;\n    if (!_7662)\n    {\n        _7669 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7669 = _7662;\n    }\n    if (_7669)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7682 = fa_light_texel(param);\n    float _7683 = _7682.y;\n    float len = _7683;\n    if (_7683 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7693 = fa_mesh_fs_params[70].x > 0.0;\n    bool _7701;\n    if (_7693)\n    {\n        _7701 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _7701 = _7693;\n    }\n    vec4 _7702;\n    if (_7701)\n    {\n        _7702 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _7702 = fa_mesh_fs_params[0];\n    }\n    float _7713 = length(world - _7702.xyz);\n    float _7722 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7713);\n    if (_7722 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7728 = len;\n    float _7731 = min(_7728, 0.89999997615814208984375 * dist);\n    len = _7731;\n    float _7736 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7713);\n    float _7741 = _7736 + (0.5 * _7731);\n    vec3 _7747 = world + (gn * _7736);\n    float _7749 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7810;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7764 = (float(k) + _7749) * 0.083333335816860198974609375;\n        vec3 _7772 = _7747 + (l * (_7764 * len));\n        vec4 _7778 = vec4(_7772, 1.0);\n        float _7783 = dot(fa_mesh_fs_params[28], _7778);\n        if (_7783 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7801 = vec2(dot(fa_mesh_fs_params[26], _7778), dot(fa_mesh_fs_params[27], _7778)) / vec2(_7783);\n        float _7805 = _7801.x * 0.5;\n        float _7806 = _7805 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7810 = (_7801.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7810 = 0.5 - (_7801.y * 0.5);\n        }\n        bool _7826 = _7806 < 0.0;\n        bool _7833;\n        if (!_7826)\n        {\n            _7833 = _7806 >= 1.0;\n        }\n        else\n        {\n            _7833 = _7826;\n        }\n        bool _7840;\n        if (!_7833)\n        {\n            _7840 = _7810 < 0.0;\n        }\n        else\n        {\n            _7840 = _7833;\n        }\n        bool _7847;\n        if (!_7840)\n        {\n            _7847 = _7810 >= 1.0;\n        }\n        else\n        {\n            _7847 = _7840;\n        }\n        if (_7847)\n        {\n            break;\n        }\n        vec4 _7871 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7806, _7810) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7871.w < 0.5)\n        {\n            continue;\n        }\n        float _7889 = (dot(fa_mesh_fs_params[29].xyz, _7772) + fa_mesh_fs_params[29].w) - _7871.x;\n        if ((_7889 > _7736) && (_7889 < _7741))\n        {\n            occ = max(occ, (1.0 - (_7764 * _7764)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7806, 0.5 - _7805), min(_7810, 1.0 - _7810))));\n        }\n    }\n    return 1.0 - (occ * _7722);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8585 = fa_baked_keep(param);\n    if (_8585 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _8611 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _14013 = _8611.color;\n    float _14014 = _8611.attenuation;\n    float _14015 = _8611.shadow;\n    bool _8615 = shadow_always || fa_light_is_area;\n    bool _8622;\n    if (!_8615)\n    {\n        _8622 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _8622 = _8615;\n    }\n    bool _8631;\n    if (!_8622)\n    {\n        _8631 = dot(seen, _8611.direction) > 0.0;\n    }\n    else\n    {\n        _8631 = _8622;\n    }\n    bool _8640;\n    if (!_8631)\n    {\n        _8640 = dot(coat, _8611.direction) > 0.0;\n    }\n    else\n    {\n        _8640 = _8631;\n    }\n    bool _8647;\n    if (_8640)\n    {\n        _8647 = _8611.type == 0;\n    }\n    else\n    {\n        _8647 = _8640;\n    }\n    if (_8647 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _8611.direction;\n        float _8658 = fa_shadow_factor(param_5, param_6);\n        _14015 = _8658;\n        _14013 *= _8658;\n    }\n    else\n    {\n        bool _8673;\n        if (_8640)\n        {\n            _8673 = _8611.type != 0;\n        }\n        else\n        {\n            _8673 = _8640;\n        }\n        bool _8679;\n        if (_8673)\n        {\n            _8679 = _14014 > 0.0;\n        }\n        else\n        {\n            _8679 = _8673;\n        }\n        if (_8679)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _8611.direction;\n            float _8698 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _14015 = _8698;\n            _14013 *= _8698;\n        }\n    }\n    bool _8712;\n    if (_8640)\n    {\n        _8712 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _8712 = _8640;\n    }\n    bool _8718;\n    if (_8712)\n    {\n        _8718 = _14014 > 0.0;\n    }\n    else\n    {\n        _8718 = _8712;\n    }\n    if (_8718)\n    {\n        float _8725;\n        if (_8611.type == 0)\n        {\n            _8725 = 1000000000.0;\n        }\n        else\n        {\n            _8725 = _8611._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _8611.direction;\n        float param_18 = _8725;\n        float _8743 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _14015 *= _8743;\n        _14013 *= _8743;\n    }\n    float _8756 = _14014;\n    float _8757 = _8756 * _8585;\n    _14014 = _8757;\n    vec3 _8761 = _14013;\n    vec3 _8762 = _8761 * _8585;\n    _14013 = _8762;\n    return LightSample(_8611.direction, _8762, _8757, _14015, _8611._distance, _8611.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _8833 = v - (n * dot(v, n));\n    vec3 t = _8833;\n    float _8837 = dot(_8833, _8833);\n    float l2 = _8837;\n    if (_8837 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _8847;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8847 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8847 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _8847;\n        l2 = dot(_8847, _8847);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9234;\n    if ((j == 0) || (j == 7))\n    {\n        _9234 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9244;\n        if ((j == 3) || (j == 4))\n        {\n            _9244 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9244 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9234 = _9244;\n    }\n    float _9265;\n    if ((j == 1) || (j == 2))\n    {\n        _9265 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9274;\n        if ((j == 5) || (j == 6))\n        {\n            _9274 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9274 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9265 = _9274;\n    }\n    return (pc + (ex * _9234)) + (ey * _9265);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _8882 = dot(a, a);\n    float _8886 = dot(b, b);\n    if ((_8882 < 1.0000000195414813782625560981111e-24) || (_8886 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8900 = a * inversesqrt(_8882);\n    vec3 _8905 = b * inversesqrt(_8886);\n    float _8909 = dot(_8900, _8905);\n    float _8912 = abs(_8909);\n    float g = (((((((((((0.0416471660137176513671875 * _8912) - 0.1924748718738555908203125) * _8912) + 0.4179156124591827392578125) * _8912) - 0.616057217121124267578125) * _8912) + 0.777722418308258056640625) * _8912) - 0.999542415142059326171875) * _8912) + 1.570791721343994140625;\n    if (_8909 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_8909 * _8909), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8900, _8905) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _8969 = a.z > 0.0;\n    bool _8973 = b.z > 0.0;\n    if (_8969 && _8973)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8969 != _8973)\n        {\n            vec3 _9008 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9008.z = 0.0;\n            if (_8969)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _9008;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9008;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _9008;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9008;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9057 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9083 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9109 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9135 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9057;\n    vec3 param_1 = _9083;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9083;\n    vec3 param_7 = _9109;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9109;\n    vec3 param_13 = _9135;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9135;\n    vec3 param_19 = _9057;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9303 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9321;\n    for (int k = 0; k < (2 * _9303); k++)\n    {\n        bool _9318 = k >= _9303;\n        if (_9318)\n        {\n            _9321 = k - _9303;\n        }\n        else\n        {\n            _9321 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9303 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9367 = 2 * _9321;\n            int param_4 = _9367 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9367 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9367 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9404 = bvec4(_9318);\n        vec4 param_16 = vec4(_9404.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9404.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9404.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9404.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9415 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9318)\n        {\n            vec2 _14339 = sum;\n            _14339.y = _14339.y + _9415;\n            sum = _14339;\n        }\n        else\n        {\n            vec2 _14342 = sum;\n            _14342.x = _14342.x + _9415;\n            sum = _14342;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9439 = fa_light_base(param);\n    int param_1 = _9439;\n    int param_2 = _9439 + 1;\n    int param_3 = _9439 + 2;\n    int param_4 = _9439 + 4;\n    vec4 _9461 = fa_light_texel(param_4);\n    int param_5 = _9439 + 5;\n    vec4 _9466 = fa_light_texel(param_5);\n    int param_6 = _9439 + 6;\n    vec4 _9471 = fa_light_texel(param_6);\n    float _9472 = _9471.w;\n    vec3 _9477 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9479 = _9472 < 1.5;\n    bool _9486;\n    if (_9479)\n    {\n        _9486 = dot(normalize(fa_light_texel(param_3).xyz), _9477) >= 0.0;\n    }\n    else\n    {\n        _9486 = _9479;\n    }\n    if (_9486)\n    {\n        return vec3(0.0);\n    }\n    bool _9495 = (_9472 > 0.5) && _9479;\n    float _9499 = _9495 ? 1.0539000034332275390625 : 1.0;\n    vec3 _9502 = _9461.xyz;\n    float _9504 = _9461.w;\n    vec3 _9510 = _9466.xyz;\n    float _9512 = _9466.w;\n    vec3 up = _9510 * (_9512 * _9499);\n    float _9518;\n    if (_9495)\n    {\n        _9518 = (3.1415927410125732421875 * _9504) * _9504;\n    }\n    else\n    {\n        _9518 = (4.0 * _9504) * _9512;\n    }\n    if (_9472 > 1.5)\n    {\n        vec3 _9544 = cross(_9502, -_9477);\n        vec3 perp = _9544;\n        float _9548 = dot(_9544, _9544);\n        vec3 _9551;\n        if (_9548 > 1.0000000133514319600180897396058e-10)\n        {\n            _9551 = perp * inversesqrt(_9548);\n        }\n        else\n        {\n            _9551 = _9510;\n        }\n        perp = _9551;\n        up = _9551 * _9512;\n    }\n    float _9572 = max(_9518, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _9582 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _9582;\n    vec3 param_10 = n;\n    vec3 param_11 = _9477;\n    vec3 param_12 = _9582;\n    vec3 param_13 = n;\n    vec3 param_14 = _9502 * (_9504 * _9499);\n    vec3 param_15 = _9582;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _9613 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _9613;\n    vec2 param_21 = _9613 + vec2(64.0, 0.0);\n    vec4 _9623 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9472;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _9635 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9635.x) + (((f0 * _9623.x) + ((vec3(f90) - f0) * _9623.y)) * _9635.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9477, _9477)) + _9572) / _9572) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7273 = 1.0 / alpha;\n    return ((2.0 + _7273) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7273)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7308 = max(dot(L.nc, l), 0.0);\n    float _7314 = max(dot(L.nc, h), 0.0);\n    float _7323 = ((_7314 * _7314) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7323) * _7323)) * (0.5 / max(mix((2.0 * _7308) * L.coat_ndv, _7308 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7308)) * _7308;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _9672;\n    if (L.sheen_on)\n    {\n        _9672 = L.sheen_scale;\n    }\n    else\n    {\n        _9672 = 1.0;\n    }\n    vec3 result = base * (L.keep * _9672);\n    vec3 _9685 = normalize(l + v);\n    int param = li;\n    vec3 _9696 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9705 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9685), 0.0);\n        float param_3 = _9705;\n        float param_4 = ndv;\n        result += ((L.sheen * _9696) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9705)) * _9705) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _9685;\n        float param_8 = max(dot(v, _9685), 0.0);\n        result += (_9696 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7176 = tdh / at;\n    float _7180 = bdh / ab;\n    float _7192 = ((_7176 * _7176) + (_7180 * _7180)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7192) * _7192);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7376 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7380 = max(_7376 * 0.25, 1.0);\n    float _7402 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7406 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7402) * pow(sqrt(max(1.0 - (_7402 * _7402), 0.0)), _7376)) * (_7376 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7406) * pow(sqrt(max(1.0 - (_7406 * _7406), 0.0)), _7380)) * (_7380 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7453 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7466 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7532 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7532) * _7532);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7466 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7453);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7466;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7466 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7453, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7453));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6440 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6443 = _6440.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6443 * _6443, exp2((-9.27999973297119140625) * ndv)) * _6443) + _6440.y)) + _6440.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5875 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5882 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5889 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5895 = dot(bx.xyz, d);\n    float _5899 = dot(by.xyz, d);\n    float _5903 = dot(bz.xyz, d);\n    float _5909;\n    if (_5895 > 9.9999999747524270787835121154785e-07)\n    {\n        _5909 = (1.0 - _5875) / _5895;\n    }\n    else\n    {\n        float _5923;\n        if (_5895 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5923 = ((-1.0) - _5875) / _5895;\n        }\n        else\n        {\n            _5923 = 1000000015047466219876688855040.0;\n        }\n        _5909 = _5923;\n    }\n    float tx = _5909;\n    float _5940;\n    if (_5899 > 9.9999999747524270787835121154785e-07)\n    {\n        _5940 = (1.0 - _5882) / _5899;\n    }\n    else\n    {\n        float _5953;\n        if (_5899 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5953 = ((-1.0) - _5882) / _5899;\n        }\n        else\n        {\n            _5953 = 1000000015047466219876688855040.0;\n        }\n        _5940 = _5953;\n    }\n    float ty = _5940;\n    float _5969;\n    if (_5903 > 9.9999999747524270787835121154785e-07)\n    {\n        _5969 = (1.0 - _5889) / _5903;\n    }\n    else\n    {\n        float _5982;\n        if (_5903 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5982 = ((-1.0) - _5889) / _5903;\n        }\n        else\n        {\n            _5982 = 1000000015047466219876688855040.0;\n        }\n        _5969 = _5982;\n    }\n    float _5994 = tx;\n    float _5997 = (_5994 > 0.0) ? _5994 : 1000000015047466219876688855040.0;\n    tx = _5997;\n    float _5998 = ty;\n    float _6001 = (_5998 > 0.0) ? _5998 : 1000000015047466219876688855040.0;\n    ty = _6001;\n    float _6011 = min(_5997, min(_6001, (_5969 > 0.0) ? _5969 : 1000000015047466219876688855040.0));\n    if (_6011 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6027 = (fa_world_pos + (d * _6011)) - posw.xyz;\n    vec3 _6032;\n    if (dot(_6027, _6027) > 1.0000000133514319600180897396058e-10)\n    {\n        _6032 = normalize(_6027);\n    }\n    else\n    {\n        _6032 = d;\n    }\n    return _6032;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5708;\n    if (lv == 0)\n    {\n        _5708 = 0.0;\n    }\n    else\n    {\n        _5708 = res + 2.0;\n    }\n    float _5718;\n    if (lv == 0)\n    {\n        _5718 = 0.0;\n    }\n    else\n    {\n        _5718 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5708, _5718)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5764;\n    if (res > 64.5)\n    {\n        _5764 = 5.0;\n    }\n    else\n    {\n        _5764 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5779 = clamp(rough, 0.0, 1.0) * (_5764 - 1.0);\n    int _5786 = int(min(floor(_5779), _5764 - 2.0));\n    float _5791 = _5779 - float(_5786);\n    vec3 param = d;\n    vec2 _5795 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5786;\n    vec2 param_4 = _5795;\n    vec3 _5805 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5791 < 0.00200000009499490261077880859375)\n    {\n        return _5805;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5786 + 1;\n    vec2 param_8 = _5795;\n    return mix(_5805, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5791));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6058 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6062 = _6058 > 0.0005000000237487256526947021484375;\n    bool _6068;\n    if (_6062)\n    {\n        _6068 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6068 = _6062;\n    }\n    if (_6068)\n    {\n        float _6074 = rough * rough;\n        float _6103 = 0.60000002384185791015625 * _6074;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6074)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6103, 0.0500000007450580596923828125 + _6103, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6074 * 0.60000002384185791015625)) * _6058;\n    }\n    vec4 _6167;\n    vec4 _6188;\n    vec4 _6202;\n    vec4 _6216;\n    vec4 _6230;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6058;\n        bool _6157;\n        if (_6062)\n        {\n            _6157 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6157 = _6062;\n        }\n        bool run = _6157;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6167 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6167 = fa_mesh_fs_params[47];\n            }\n            origin = _6167.xy;\n            res = _6167.z;\n            wgt = _6167.w;\n            run = _6167.w > 0.0;\n            if (t == 1)\n            {\n                _6188 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6188 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6202 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6202 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6216 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6216 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6230 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6230 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6188;\n                vec4 param_2 = _6202;\n                vec4 param_3 = _6216;\n                vec4 param_4 = _6230;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6996 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6996, _6996) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6996), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7024;\n            if (L.aniso >= 0.0)\n            {\n                _7024 = L.b;\n            }\n            else\n            {\n                _7024 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7024, v), _7024), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7055 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7055.x) + (vec3(L.f90) * _7055.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7125 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7125.x) + _7125.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _7992 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _7996 = fa_xm_origin(param_1);\n    vec2 _8002 = (uv * _7992) - vec2(0.5);\n    vec2 _8005 = fract(_8002);\n    vec2 _8008 = floor(_8002);\n    vec2 param_2 = _7992;\n    vec2 param_3 = _7996;\n    vec2 param_4 = _8008;\n    vec2 param_5 = _7992;\n    vec2 param_6 = _7996;\n    vec2 param_7 = _8008 + vec2(1.0, 0.0);\n    vec2 param_8 = _7992;\n    vec2 param_9 = _7996;\n    vec2 param_10 = _8008 + vec2(0.0, 1.0);\n    vec2 param_11 = _7992;\n    vec2 param_12 = _7996;\n    vec2 param_13 = _8008 + vec2(1.0);\n    vec3 _8050 = vec3(_8005.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8050), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8050), vec3(_8005.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8069 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8073 = clamp(lod, 0.0, _8069);\n    int _8077 = int(floor(_8073));\n    int param = _8077;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8087 = float(_8077);\n    float _8088 = _8073 - _8087;\n    bool _8090 = _8088 > 0.001000000047497451305389404296875;\n    bool _8097;\n    if (_8090)\n    {\n        _8097 = _8087 < _8069;\n    }\n    else\n    {\n        _8097 = _8090;\n    }\n    if (_8097)\n    {\n        int param_2 = _8077 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8088));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8123 = fa_env_brdf(param, param_1);\n    vec3 _8147 = ((vec3(1.0) - clamp((f0 * _8123.x) + (vec3(f90) * _8123.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8147;\n    float _8153 = max(s.thickness, 0.0);\n    bool _8158 = _8153 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8158)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8153);\n    }\n    bool _8183 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8189;\n    if (_8183)\n    {\n        _8189 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8189 = _8183;\n    }\n    bool _8196;\n    if (!_8189)\n    {\n        _8196 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8196 = _8189;\n    }\n    if (_8196)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8211 = vec4(fa_world_pos, 1.0);\n    float _8216 = dot(fa_mesh_fs_params[28], _8211);\n    vec2 uv0 = vec2(0.5);\n    if (_8216 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8234 = vec2(dot(fa_mesh_fs_params[26], _8211), dot(fa_mesh_fs_params[27], _8211)) / vec2(_8216);\n        float _8242;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8242 = (_8234.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8242 = 0.5 - (_8234.y * 0.5);\n        }\n        uv0 = vec2((_8234.x * 0.5) + 0.5, _8242);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8263 = fa_xm_size(param_2);\n        vec2 _8271 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8263);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8271), 0).w > 0.5)\n        {\n            int _8291 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8314 = abs(dx) > _8291;\n                    bool _8322;\n                    if (!_8314)\n                    {\n                        _8322 = abs(dy) > _8291;\n                    }\n                    else\n                    {\n                        _8322 = _8314;\n                    }\n                    if (_8322)\n                    {\n                        continue;\n                    }\n                    vec4 _8343 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8271 + vec2(float(dx), float(dy)), vec2(0.0), _8263 - vec2(1.0))), 0);\n                    if (_8343.w > 0.5)\n                    {\n                        acc += _8343.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8147 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8158)\n    {\n        vec4 _8391 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8153), 1.0);\n        float _8396 = dot(fa_mesh_fs_params[28], _8391);\n        uv = vec2(0.5);\n        if (_8396 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8413 = vec2(dot(fa_mesh_fs_params[26], _8391), dot(fa_mesh_fs_params[27], _8391)) / vec2(_8396);\n            float _8421;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8421 = (_8413.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8421 = 0.5 - (_8413.y * 0.5);\n            }\n            uv = vec2((_8413.x * 0.5) + 0.5, _8421);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4858 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4861;\n            if (_4858 == 0)\n            {\n                _4861 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4869;\n                if (_4858 == 1)\n                {\n                    _4869 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4877;\n                    if (_4858 == 2)\n                    {\n                        _4877 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4885;\n                        if (_4858 == 3)\n                        {\n                            _4885 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4895 = bvec3(_4858 == 4);\n                            _4885 = vec3(_4895.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4895.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4895.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4877 = _4885;\n                    }\n                    _4869 = _4877;\n                }\n                _4861 = _4869;\n            }\n            paint = mix(_4861, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4917 = int(fa_shadows[25].x + 0.5);\n    float _4927 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint_1 = vec3(0.3499999940395355224609375);\n    bool _4930 = _4917 > 0;\n    bool _4939;\n    if (_4930)\n    {\n        int param = _4917 - 1;\n        _4939 = _4927 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4939 = _4930;\n    }\n    if (_4939)\n    {\n        tint_1 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4943 = _4917 > 1;\n        bool _4950;\n        if (_4943)\n        {\n            _4950 = _4927 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4950 = _4943;\n        }\n        if (_4950)\n        {\n            tint_1 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4954 = _4917 > 2;\n        bool _4961;\n        if (_4954)\n        {\n            _4961 = _4927 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4961 = _4954;\n        }\n        if (_4961)\n        {\n            tint_1 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4965 = _4917 > 3;\n        bool _4972;\n        if (_4965)\n        {\n            _4972 = _4927 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4972 = _4965;\n        }\n        if (_4972)\n        {\n            tint_1 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint_1, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _10243 = ivec2(frag) & ivec2(3);\n    int _10246 = _10243.x;\n    int _10249 = _10243.y;\n    int _10250 = _10249 & 1;\n    int _10263 = _10249 >> 1;\n    return (float((4 * ((2 * ((_10246 & 1) ^ _10250)) + _10250)) + ((2 * ((_10246 >> 1) ^ _10263)) + _10263)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _10286 = fa_mesh_fs_params[54].z > 0.5;\n    if (_10286)\n    {\n        vec3 param = c;\n        vec3 _10291 = fa_linear_to_srgb(param);\n        c = _10291;\n    }\n    float _10296 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _10301;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _10311;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[70].x)\n        {\n            _10311 = fa_mesh_fs_params[70].x;\n        }\n        else\n        {\n            _10311 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_10311, 0.0);\n        _10301 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10301 = 0.5;\n    }\n    c = floor((c * _10296) + vec3(_10301)) / vec3(_10296);\n    if (_10286)\n    {\n        vec3 param_2 = c;\n        vec3 _10341 = fa_srgb_to_linear(param_2);\n        c = _10341;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _13534 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13534 = -_13534;\n    }\n    vec2 param = fa_uv;\n    vec2 _12640 = fa_retro_uv(param);\n    bool _12647 = fa_mesh_fs_params[70].x > 0.0;\n    bool _12655;\n    if (_12647)\n    {\n        _12655 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _12655 = _12647;\n    }\n    vec4 _12656;\n    if (_12655)\n    {\n        _12656 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _12656 = fa_mesh_fs_params[0];\n    }\n    vec3 _12668 = normalize(_12656.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _13534, fa_world_tangent, _12640, fa_vertex_color, _12668, gl_FrontFacing);\n    Surface _12676 = fa_standard_surface(param_2);\n    vec3 _13565 = _12676.albedo;\n    float _13566 = _12676.alpha;\n    vec3 _13567 = _12676.normal;\n    float _13568 = _12676.metallic;\n    float _13569 = _12676.roughness;\n    float _13570 = _12676.occlusion;\n    vec3 _13571 = _12676.emission;\n    float _13572 = _12676.clearcoat;\n    float _13573 = _12676.clearcoat_roughness;\n    vec3 _13574 = _12676.sheen_color;\n    float _13575 = _12676.sheen_roughness;\n    float _13576 = _12676.anisotropy;\n    float _13577 = _12676.anisotropy_rotation;\n    float _13578 = _12676.specular;\n    float _13579 = _12676.ior;\n    vec3 _13580 = _12676.specular_color;\n    float _13581 = _12676.transmission;\n    float _13582 = _12676.thickness;\n    vec3 _13583 = _12676.attenuation_color;\n    float _13584 = _12676.attenuation_distance;\n    float _13585 = _12676.hair;\n    float _13586 = _12676.hair_shift;\n    float _13587 = _12676.hair_secondary_shift;\n    vec3 _13588 = _12676.hair_secondary_color;\n    float _13589 = _12676.hair_wrap;\n    vec2 _13590 = _12676.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _13534, fa_world_tangent, _12640, fa_vertex_color, _12668, gl_FrontFacing);\n    Surface param_4 = _12676;\n    surface(param_3, param_4);\n    _13565 = param_4.albedo;\n    _13566 = param_4.alpha;\n    _13567 = param_4.normal;\n    _13568 = param_4.metallic;\n    _13569 = param_4.roughness;\n    _13570 = param_4.occlusion;\n    _13571 = param_4.emission;\n    _13572 = param_4.clearcoat;\n    _13573 = param_4.clearcoat_roughness;\n    _13574 = param_4.sheen_color;\n    _13575 = param_4.sheen_roughness;\n    _13576 = param_4.anisotropy;\n    _13577 = param_4.anisotropy_rotation;\n    _13578 = param_4.specular;\n    _13579 = param_4.ior;\n    _13580 = param_4.specular_color;\n    _13581 = param_4.transmission;\n    _13582 = param_4.thickness;\n    _13583 = param_4.attenuation_color;\n    _13584 = param_4.attenuation_distance;\n    _13585 = param_4.hair;\n    _13586 = param_4.hair_shift;\n    _13587 = param_4.hair_secondary_shift;\n    _13588 = param_4.hair_secondary_color;\n    _13589 = param_4.hair_wrap;\n    _13590 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _13534;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _13565 = param_7;\n    _13567 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_13565, _13566, _13567, _13568, _13569, _13570, _13571, _13572, _13573, _13574, _13575, _13576, _13577, _13578, _13579, _13580, _13581, _13582, _13583, _13584, _13585, _13586, _13587, _13588, _13589, _13590);\n        vec3 param_10 = _13534;\n        fa_apply_weather(param_9, param_10);\n        _13565 = param_9.albedo;\n        _13566 = param_9.alpha;\n        _13567 = param_9.normal;\n        _13568 = param_9.metallic;\n        _13569 = param_9.roughness;\n        _13570 = param_9.occlusion;\n        _13571 = param_9.emission;\n        _13572 = param_9.clearcoat;\n        _13573 = param_9.clearcoat_roughness;\n        _13574 = param_9.sheen_color;\n        _13575 = param_9.sheen_roughness;\n        _13576 = param_9.anisotropy;\n        _13577 = param_9.anisotropy_rotation;\n        _13578 = param_9.specular;\n        _13579 = param_9.ior;\n        _13580 = param_9.specular_color;\n        _13581 = param_9.transmission;\n        _13582 = param_9.thickness;\n        _13583 = param_9.attenuation_color;\n        _13584 = param_9.attenuation_distance;\n        _13585 = param_9.hair;\n        _13586 = param_9.hair_shift;\n        _13587 = param_9.hair_secondary_shift;\n        _13588 = param_9.hair_secondary_color;\n        _13589 = param_9.hair_wrap;\n        _13590 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _13565;\n    }\n    else\n    {\n        vec3 _12728 = normalize(_13567);\n        float _12735 = clamp(_13568, 0.0, 1.0);\n        float _12739 = clamp(_13569, 0.0500000007450580596923828125, 1.0);\n        float _12743 = _12739 * _12739;\n        float _12747 = _12743 * _12743;\n        float _12752 = max(dot(_12728, _12668), 9.9999997473787516355514526367188e-05);\n        float _12758 = 1.0 - _12735;\n        float _12759 = clamp(_13581, 0.0, 1.0) * _12758;\n        vec3 _12768 = (_13565 * _12758) * (1.0 - _12759);\n        vec3 _12775 = mix(vec3(0.039999999105930328369140625), _13565, vec3(_12735));\n        vec3 f0 = _12775;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _13534, fa_world_tangent, _12640, fa_vertex_color, _12668, gl_FrontFacing);\n        Surface param_12 = Surface(_13565, _13566, _13567, _13568, _13569, _13570, _13571, _13572, _13573, _13574, _13575, _13576, _13577, _13578, _13579, _13580, _13581, _13582, _13583, _13584, _13585, _13586, _13587, _13588, _13589, _13590);\n        vec3 param_13 = _12728;\n        vec3 param_14 = _12668;\n        float param_15 = _12735;\n        float param_16 = _12739;\n        vec3 param_17 = _12775;\n        FaLayers _12791 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _12728;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _12768) * _13570;\n        if (_12791.on)\n        {\n            lit *= _12791.base_scale;\n        }\n        int _12813 = fa_cl_ndir + fa_cl_local;\n        vec3 _12866;\n        float _12937;\n        for (int ln = 0; ln < _12813; ln++)\n        {\n            int param_19 = ln;\n            int _12826 = fa_cl_light(param_19);\n            int param_20 = _12826;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _13534;\n            bool _12839 = fa_mesh_fs_params[58].x > 0.0;\n            bool _12846;\n            if (_12839)\n            {\n                int param_21 = _12826;\n                _12846 = fa_light_type(param_21) < 2.5;\n            }\n            else\n            {\n                _12846 = _12839;\n            }\n            if (_12846)\n            {\n                int param_22 = _12826;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _13534;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            bool _12865;\n            if (_12791.on)\n            {\n                _12865 = _12791.coat > 0.0;\n            }\n            else\n            {\n                _12865 = _12791.on;\n            }\n            if (_12865)\n            {\n                _12866 = _12791.nc;\n            }\n            else\n            {\n                _12866 = _12728;\n            }\n            bool _12886;\n            if (!_12839)\n            {\n                _12886 = _12791.on && _12791.hair_on;\n            }\n            else\n            {\n                _12886 = _12839;\n            }\n            int param_25 = _12826;\n            vec3 param_26 = fa_world_pos;\n            vec3 param_27 = sgn;\n            vec3 param_28 = _12728;\n            vec3 param_29 = _12866;\n            bool param_30 = _12886;\n            LightSample _12901 = fa_light_shadowed(param_25, param_26, param_27, param_28, param_29, param_30);\n            float _12908 = dot(_12728, _12901.direction);\n            float _12909 = max(_12908, 0.0);\n            float _12915 = _12901.attenuation * _12901.shadow;\n            vec3 _12920 = normalize(_12901.direction + _12668);\n            float _12925 = max(dot(_12728, _12920), 0.0);\n            float _12930 = max(dot(_12668, _12920), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_12791.on)\n                {\n                    _12937 = _12791.f90;\n                }\n                else\n                {\n                    _12937 = 1.0;\n                }\n                int param_31 = _12826;\n                vec3 param_32 = fa_world_pos;\n                vec3 param_33 = _12728;\n                vec3 param_34 = _12668;\n                vec3 param_35 = _12768;\n                vec3 param_36 = f0;\n                float param_37 = _12937;\n                float param_38 = _12739;\n                float param_39 = _12752;\n                float param_40 = _12915;\n                vec3 area = fa_area_shade(param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40);\n                if (_12791.on)\n                {\n                    FaLayers param_41 = _12791;\n                    vec3 param_42 = area;\n                    int param_43 = _12826;\n                    vec3 param_44 = _12728;\n                    vec3 param_45 = _12668;\n                    vec3 param_46 = _12901.direction;\n                    float param_47 = _12752;\n                    float param_48 = _12915;\n                    area = fa_area_layers(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_12791.on)\n                {\n                    FaLayers param_49 = _12791;\n                    vec3 param_50 = _12768;\n                    vec3 param_51 = f0;\n                    vec3 param_52 = _12728;\n                    vec3 param_53 = _12668;\n                    vec3 param_54 = _12901.direction;\n                    vec3 param_55 = _12920;\n                    float param_56 = _12909;\n                    float param_57 = _12752;\n                    float param_58 = _12925;\n                    float param_59 = _12930;\n                    float param_60 = _12743;\n                    float param_61 = _12747;\n                    int param_62 = _12826;\n                    lit += (fa_layers_light(param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61) * ((fa_light_rgb(param_62) * fa_light_tint) * _12915));\n                }\n                else\n                {\n                    float _13039 = ((_12925 * _12925) * (_12747 - 1.0)) + 1.0;\n                    int param_63 = _12826;\n                    lit += (((_12768 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _12930, 5.0))) * (((_12747 / ((3.1415927410125732421875 * _13039) * _13039)) * (0.5 / max(mix((2.0 * _12909) * _12752, _12909 + _12752, _12743), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _12909))) * (fa_light_rgb(param_63) * fa_light_tint)) * (_12909 * _12915));\n                }\n            }\n            if (_12839 && (!fa_light_is_area))\n            {\n                float _13107 = clamp(-_12908, 0.0, 1.0);\n                if (_13107 > 0.0)\n                {\n                    int param_64 = _12826;\n                    lit += (((_12768 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_64) * fa_light_tint)) * (((_12915 * _13107) * pow(clamp(dot(_12668, -_12901.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_65 = _12791;\n        vec3 param_66 = _12728;\n        vec3 param_67 = _12668;\n        vec3 param_68 = f0;\n        float param_69 = _12739;\n        float param_70 = _13570;\n        lit += fa_layers_ibl(param_65, param_66, param_67, param_68, param_69, param_70);\n        if (_12759 > 0.0)\n        {\n            float _13168;\n            if (_12791.on)\n            {\n                _13168 = _12791.f90;\n            }\n            else\n            {\n                _13168 = 1.0;\n            }\n            float _13176;\n            if (_12791.on)\n            {\n                _13176 = _12791.base_scale;\n            }\n            else\n            {\n                _13176 = 1.0;\n            }\n            Surface param_71 = Surface(_13565, _13566, _13567, _13568, _13569, _13570, _13571, _13572, _13573, _13574, _13575, _13576, _13577, _13578, _13579, _13580, _13581, _13582, _13583, _13584, _13585, _13586, _13587, _13588, _13589, _13590);\n            vec3 param_72 = _12728;\n            vec3 param_73 = _12668;\n            float param_74 = _12739;\n            vec3 param_75 = f0;\n            float param_76 = _13168;\n            float param_77 = _13176;\n            float param_78 = _12759;\n            float param_79 = fa_tr_blend;\n            vec3 _13200 = fa_transmitted(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79);\n            fa_tr_blend = param_79;\n            lit += _13200;\n        }\n        result = lit;\n    }\n    vec3 _13207 = result;\n    vec3 _13208 = _13207 + _13571;\n    result = _13208;\n    vec3 param_80 = _13208;\n    vec3 param_81 = fa_world_pos;\n    result = fa_shadow_debug(param_80, param_81);\n    bool _13217 = fa_mesh_fs_params[7].w > 0.0;\n    bool _13224;\n    if (!_13217)\n    {\n        _13224 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _13224 = _13217;\n    }\n    if (_13224)\n    {\n        bool _13240;\n        if (_12647)\n        {\n            _13240 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n        }\n        else\n        {\n            _13240 = _12647;\n        }\n        vec4 _13241;\n        if (_13240)\n        {\n            _13241 = fa_mesh_fs_params[69];\n        }\n        else\n        {\n            _13241 = fa_mesh_fs_params[0];\n        }\n        vec3 _13251 = fa_world_pos - _13241.xyz;\n        float _13257 = dot(_13251, fa_mesh_fs_params[9].xyz);\n        bool _13261 = fa_mesh_fs_params[9].w > 0.5;\n        float _13262;\n        if (_13261)\n        {\n            _13262 = _13257;\n        }\n        else\n        {\n            _13262 = length(_13251);\n        }\n        float _13274 = _13262 - fa_mesh_fs_params[8].x;\n        if (_13274 > 0.0)\n        {\n            float _13283 = fa_mesh_fs_params[7].w * _13274;\n            float tau = _13283 * _13283;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _13299;\n                if (_13261)\n                {\n                    _13299 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _13257);\n                }\n                else\n                {\n                    bool _13319;\n                    if (_12647)\n                    {\n                        _13319 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n                    }\n                    else\n                    {\n                        _13319 = _12647;\n                    }\n                    vec4 _13320;\n                    if (_13319)\n                    {\n                        _13320 = fa_mesh_fs_params[69];\n                    }\n                    else\n                    {\n                        _13320 = fa_mesh_fs_params[0];\n                    }\n                    _13299 = _13320.y;\n                }\n                float _13339 = mix(_13299, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _13262, 0.0, 1.0));\n                float _13343 = fa_world_pos.y - _13339;\n                float _13348 = _13339 - fa_mesh_fs_params[8].z;\n                float _13353 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _13356 = _13348 <= 0.0;\n                bool _13357 = !_13356;\n                bool _13363;\n                if (_13357)\n                {\n                    _13363 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13363 = _13356;\n                }\n                float _13364;\n                if (_13363)\n                {\n                    _13364 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _13364 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _13348, 80.0));\n                }\n                bool _13391;\n                if (_13357)\n                {\n                    _13391 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13391 = _13356;\n                }\n                float _13392;\n                if (_13391)\n                {\n                    _13392 = fa_mesh_fs_params[8].y * _13348;\n                }\n                else\n                {\n                    _13392 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _13348, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _13417 = _13353 <= 0.0;\n                bool _13424;\n                if (!_13417)\n                {\n                    _13424 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13424 = _13417;\n                }\n                float _13425;\n                if (_13424)\n                {\n                    _13425 = fa_mesh_fs_params[8].y * _13353;\n                }\n                else\n                {\n                    _13425 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _13353, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _13452;\n                if (abs(_13343) < 0.001000000047497451305389404296875)\n                {\n                    _13452 = _13364;\n                }\n                else\n                {\n                    _13452 = (_13425 - _13392) / _13343;\n                }\n                tau += (_13274 * max(_13452, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_13262 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _13505 = 1.0 - fa_tr_blend;\n        result /= vec3(_13505);\n        _13566 *= _13505;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_82 = result;\n        vec3 _13522 = fa_retro_depth(param_82);\n        result = _13522;\n    }\n    fa_frag_color = vec4(result, _13566);\n}\n\n",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_885",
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
            "inst_name": "_2574",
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
            "inst_name": "_9773",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_885",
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
            "inst_name": "_2574",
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
            "inst_name": "_9773",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_885",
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
            "inst_name": "_2574",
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
            "inst_name": "_9773",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_885",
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
            "inst_name": "_2574",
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
            "inst_name": "_9773",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _167 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_167 >> 16) & 255), float((_167 >> 8) & 255), float(_167 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _233 = cross(model[1].xyz, model[2].xyz);\n    float _237 = (dot(model[0].xyz, _233) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_233 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _237, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _237), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _94 = fa_mesh_vs_params[11].x > 0.0;\n    bool _101;\n    if (_94)\n    {\n        _101 = p.w > 0.0;\n    }\n    else\n    {\n        _101 = _94;\n    }\n    if (_101)\n    {\n        vec2 _115 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _116 = p;\n        float _119 = p.w;\n        float _130 = p.w;\n        vec2 _131 = (floor(((_116.xy / vec2(_119)) * _115) + vec2(0.5)) / _115) * _130;\n        p.x = _131.x;\n        p.y = _131.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _143;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _143 = uv * p.w;\n    }\n    else\n    {\n        _143 = uv;\n    }\n    return _143;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _368;\n    if (has_prev)\n    {\n        _368 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _368 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _383 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _654 = _383.uv;\n    VertexData param_6 = _383;\n    vertex(param_6);\n    _654 = param_6.uv;\n    mat4 _391 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _398 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _417 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _398;\n    vec4 clip = _417;\n    vec4 param_7 = _417;\n    vec4 _423 = fa_retro_snap(param_7);\n    clip = _423;\n    vec2 param_8 = _654;\n    vec4 param_9 = _423;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_391 * _398).z;\n    fa_pre_r0 = vec3(_391[0].x, _391[1].x, _391[2].x);\n    fa_pre_r1 = vec3(_391[0].y, _391[1].y, _391[2].y);\n    fa_pre_r2 = vec3(_391[0].z, _391[1].z, _391[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_368)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _398).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_material[1];\nuniform vec4 fa_mesh_fs_params[71];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 8) in vec3 fa_pre_r0;\nlayout(location = 9) in vec3 fa_pre_r1;\nlayout(location = 10) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 7) in float fa_pre_depth;\nlayout(location = 11) in vec3 fa_vel_cur;\nlayout(location = 12) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _692;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _692 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _692 = uv;\n    }\n    return _692;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _223;\n    if (info.x < 0.0)\n    {\n        _223 = (-1.0) - info.x;\n    }\n    else\n    {\n        _223 = info.x;\n    }\n    int _235 = int(_223);\n    int param = _235 + (level >> 1);\n    vec4 _242 = fa_vt_texel(param);\n    vec2 _247;\n    if ((level & 1) == 0)\n    {\n        _247 = _242.xy;\n    }\n    else\n    {\n        _247 = _242.zw;\n    }\n    vec2 _266 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _269 = fract(uv);\n    vec2 _284 = min(floor((_269 * _266) * vec2(0.0078125)), ceil(_266 * vec2(0.0078125)) - vec2(1.0));\n    int _300 = (int(_247.x) + (int(_284.y) * int(_247.y))) + int(_284.x);\n    int param_1 = (_235 + 8) + (_300 >> 2);\n    vec4 _309 = fa_vt_texel(param_1);\n    int _313 = _300 & 3;\n    float _317;\n    if (_313 == 0)\n    {\n        _317 = _309.x;\n    }\n    else\n    {\n        float _325;\n        if (_313 == 1)\n        {\n            _325 = _309.y;\n        }\n        else\n        {\n            float _333;\n            if (_313 == 2)\n            {\n                _333 = _309.z;\n            }\n            else\n            {\n                _333 = _309.w;\n            }\n            _325 = _333;\n        }\n        _317 = _325;\n    }\n    float _347 = max(_317 - 1.0, 0.0);\n    float _352 = floor(_347 * 0.000244140625);\n    float _357 = _347 - (_352 * 4096.0);\n    float _362 = floor(_357 * 0.015625);\n    vec2 _378 = max(floor(info.yz * exp2(-_352)), vec2(1.0));\n    return vec4((((vec2(_357 - (_362 * 64.0), _362) * 136.0) + vec2(4.0)) + clamp((_269 * _378) - (min(floor(_284 * exp2(float(level) - _352)), ceil(_378 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _378 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _435 = dx * info.yz;\n    vec2 _440 = dy * info.yz;\n    float _444 = dot(_435, _435);\n    float _448 = dot(_440, _440);\n    float _470 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _481 = clamp((0.5 * log2(max(max(min(_444, _448), max(_444, _448) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _470);\n    float _484 = floor(_481);\n    weight = _481 - _484;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_484);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_484 + 1.0, _470));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _511 = dx * tap.zw;\n    vec2 _516 = dy * tap.zw;\n    float _524 = max(length(_511), length(_516)) * side;\n    float _528;\n    if (_524 > 4.0)\n    {\n        _528 = 4.0 / _524;\n    }\n    else\n    {\n        _528 = 1.0;\n    }\n    return vec4(_511 * _528, _516 * _528);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _570 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _576 = min(_570, vec2(128.0) - _570);\n    vec3 _591 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _602 = bvec3(min(_576.x, _576.y) < 2.0);\n    return vec4(vec3(_602.x ? vec3(0.0).x : _591.x, _602.y ? vec3(0.0).y : _591.y, _602.z ? vec3(0.0).z : _591.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _669 = fa_linear_to_srgb(param);\n        c = _669;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _677 = fa_srgb_to_linear(param_1);\n            c = _677;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _109;\n    if (i.front_facing)\n    {\n        _109 = i.world_normal;\n    }\n    else\n    {\n        _109 = -i.world_normal;\n    }\n    vec3 _133 = normalize(i.world_tangent.xyz - (_109 * dot(_109, i.world_tangent.xyz)));\n    vec3 _161 = normalize(((_133 * m.x) + ((cross(_109, _133) * i.world_tangent.w) * m.y)) + (_109 * m.z));\n    vec3 _164;\n    if (i.front_facing)\n    {\n        _164 = _161;\n    }\n    else\n    {\n        _164 = -_161;\n    }\n    return _164;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _718 = dFdx(i.uv);\n    vec2 _722 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[62].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[62];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _718;\n        vec2 param_3 = _722;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _718;\n        vec2 param_9 = _722;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[62].w;\n        vec4 _764 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _718;\n        vec2 param_13 = _722;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[62].w;\n        vec4 _775 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _764.xy, _764.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _775.xy, _775.zw), vec4(param_7));\n        if (fa_mesh_fs_params[62].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[62];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _834 = fa_tex_fix(param_21, param_22);\n    vec4 _1936 = base_t;\n    _1936.x = _834.x;\n    _1936.y = _834.y;\n    _1936.z = _834.z;\n    base_t = _1936;\n    vec4 _849 = (_1936 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1868 = i.world_normal;\n    vec2 _1891 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _871 = dFdx(i.uv);\n        vec2 _875 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[63].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[63];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _871;\n            vec2 param_26 = _875;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _871;\n            vec2 param_32 = _875;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[63].w;\n            vec4 _914 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _871;\n            vec2 param_36 = _875;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[63].w;\n            vec4 _925 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _914.xy, _914.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _925.xy, _925.zw), vec4(param_30));\n            if (fa_mesh_fs_params[63].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[63];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _984 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_984 * 2.0) - vec3(1.0);\n        bool _991 = fa_mesh_fs_params[57].w > 0.5;\n        bool _998;\n        if (_991)\n        {\n            _998 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _998 = _991;\n        }\n        if (_998)\n        {\n            _1891 = m.xy;\n        }\n        else\n        {\n            vec3 _1007 = m;\n            vec2 _1009 = _1007.xy * fa_mesh_fs_params[6].x;\n            vec3 _1945 = _1007;\n            _1945.x = _1009.x;\n            _1945.y = _1009.y;\n            m = _1945;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1945;\n            _1868 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _1023 = dFdx(i.uv);\n    vec2 _1027 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[64].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[64];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _1023;\n        vec2 param_51 = _1027;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _1023;\n        vec2 param_57 = _1027;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[64].w;\n        vec4 _1066 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _1023;\n        vec2 param_61 = _1027;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[64].w;\n        vec4 _1077 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1066.xy, _1066.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1077.xy, _1077.zw), vec4(param_55));\n        if (fa_mesh_fs_params[64].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[64];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1135 = fa_tex_fix(param_69, param_70);\n    vec4 _1949 = mrt;\n    _1949.x = _1135.x;\n    _1949.y = _1135.y;\n    _1949.z = _1135.z;\n    mrt = _1949;\n    vec2 _1161 = dFdx(i.uv);\n    vec2 _1165 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[65];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1161;\n        vec2 param_74 = _1165;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1161;\n        vec2 param_80 = _1165;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[65].w;\n        vec4 _1204 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1161;\n        vec2 param_84 = _1165;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[65].w;\n        vec4 _1215 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1204.xy, _1204.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1215.xy, _1215.zw), vec4(param_78));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[65];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1275 = fa_tex_fix(param_92, param_93);\n    vec2 _1287 = dFdx(i.uv);\n    vec2 _1291 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[66];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1287;\n        vec2 param_97 = _1291;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1287;\n        vec2 param_103 = _1291;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[66].w;\n        vec4 _1330 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1287;\n        vec2 param_107 = _1291;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[66].w;\n        vec4 _1341 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1330.xy, _1330.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1341.xy, _1341.zw), vec4(param_101));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[66];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1405 = fa_tex_fix(param_115, param_116);\n    float _1873 = fa_mesh_fs_params[20].x;\n    float _1874 = fa_mesh_fs_params[20].y;\n    float _1877 = fa_mesh_fs_params[20].z;\n    float _1876 = fa_mesh_fs_params[21].w;\n    float _1879 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1873 *= _1275.y;\n            _1874 *= _1275.z;\n            _1876 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1877 *= mrt.x;\n            _1879 *= mrt.w;\n        }\n    }\n    return Surface(_849.xyz, _849.w, _1868, clamp(fa_mesh_fs_params[5].x * _1135.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1135.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1275.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1405), _1873, _1874, fa_mesh_fs_params[21].xyz, _1876, _1877, fa_mesh_fs_params[20].w, _1879, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _1891);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1739 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1739 = -_1739;\n    }\n    vec2 param = fa_uv;\n    vec2 _1573 = fa_retro_uv(param);\n    bool _1581 = fa_mesh_fs_params[70].x > 0.0;\n    bool _1589;\n    if (_1581)\n    {\n        _1589 = gl_FragCoord.x >= fa_mesh_fs_params[70].x;\n    }\n    else\n    {\n        _1589 = _1581;\n    }\n    vec4 _1590;\n    if (_1589)\n    {\n        _1590 = fa_mesh_fs_params[69];\n    }\n    else\n    {\n        _1590 = fa_mesh_fs_params[0];\n    }\n    vec3 _1603 = normalize(_1590.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1739, fa_world_tangent, _1573, fa_vertex_color, _1603, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1739, fa_world_tangent, _1573, fa_vertex_color, _1603, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1618 = normalize(param_3.normal);\n    vec3 _1633 = normalize(vec3(dot(fa_pre_r0, _1618), dot(fa_pre_r1, _1618), dot(fa_pre_r2, _1618)));\n    float _1645 = _1633.z;\n    vec2 e = _1633.xy / vec2((abs(_1633.x) + abs(_1633.y)) + abs(_1645));\n    if (_1645 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1688 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1695;\n    if (_1688)\n    {\n        _1695 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1695 = _1688;\n    }\n    if (_1695)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_187",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_687",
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
            "inst_name": "_187",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_687",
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
            "inst_name": "_187",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_687",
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
            "inst_name": "_187",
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
            "size": 1136,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_687",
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
