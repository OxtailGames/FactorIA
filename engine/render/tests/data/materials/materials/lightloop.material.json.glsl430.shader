{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
  "slang": "glsl430",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6641[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[75];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[2];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 10) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_fog_behind;\nfloat fa_fog_behind_k;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8532;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _8532 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8532 = uv;\n    }\n    return _8532;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _2116 = fa_mesh_fs_params[19].x < 0.0;\n    bool _2123;\n    if (!_2116)\n    {\n        _2123 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _2123 = _2116;\n    }\n    bool _2131;\n    if (!_2123)\n    {\n        _2131 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _2131 = _2123;\n    }\n    bool _2138;\n    if (!_2131)\n    {\n        _2138 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _2138 = _2131;\n    }\n    bool _2145;\n    if (!_2138)\n    {\n        _2145 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _2145 = _2138;\n    }\n    if (_2145)\n    {\n        return vec4(0.0);\n    }\n    vec4 _2154 = vec4(world_pos, 1.0);\n    float _2160 = dot(fa_mesh_fs_params[16], _2154);\n    if (!(_2160 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _2182 = vec2(dot(fa_mesh_fs_params[14], _2154), dot(fa_mesh_fs_params[15], _2154)) / vec2(_2160);\n    int _2186 = int(fa_mesh_fs_params[18].x);\n    int _2190 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _2190) + clamp(int(floor(((_2182.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _2190 - 1)) * _2186)) + clamp(int(floor(((_2182.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _2186 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2266 = fa_cluster_texel(param);\n    return ivec2(int(_2266.x), int(_2266.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7672 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7675 = fwidth(_7672);\n    bool _7678 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7685;\n    if (!_7678)\n    {\n        _7685 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7685 = _7678;\n    }\n    if (_7685)\n    {\n        fa_rt_slope = min(1.5 * _7675, 0.100000001490116119384765625 * _7672);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7700 = fa_cluster_lookup(param);\n    fa_cl_slot = _7700.x;\n    fa_cl_local = _7700.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _8111;\n    if (info.x < 0.0)\n    {\n        _8111 = (-1.0) - info.x;\n    }\n    else\n    {\n        _8111 = info.x;\n    }\n    int _8122 = int(_8111);\n    int param = _8122 + (level >> 1);\n    vec4 _8129 = fa_vt_texel(param);\n    vec2 _8134;\n    if ((level & 1) == 0)\n    {\n        _8134 = _8129.xy;\n    }\n    else\n    {\n        _8134 = _8129.zw;\n    }\n    vec2 _8152 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _8155 = fract(uv);\n    vec2 _8169 = min(floor((_8155 * _8152) * vec2(0.0078125)), ceil(_8152 * vec2(0.0078125)) - vec2(1.0));\n    int _8185 = (int(_8134.x) + (int(_8169.y) * int(_8134.y))) + int(_8169.x);\n    int param_1 = (_8122 + 8) + (_8185 >> 2);\n    vec4 _8193 = fa_vt_texel(param_1);\n    int _8196 = _8185 & 3;\n    float _8200;\n    if (_8196 == 0)\n    {\n        _8200 = _8193.x;\n    }\n    else\n    {\n        float _8208;\n        if (_8196 == 1)\n        {\n            _8208 = _8193.y;\n        }\n        else\n        {\n            float _8216;\n            if (_8196 == 2)\n            {\n                _8216 = _8193.z;\n            }\n            else\n            {\n                _8216 = _8193.w;\n            }\n            _8208 = _8216;\n        }\n        _8200 = _8208;\n    }\n    float _8230 = max(_8200 - 1.0, 0.0);\n    float _8234 = floor(_8230 * 0.000244140625);\n    float _8239 = _8230 - (_8234 * 4096.0);\n    float _8243 = floor(_8239 * 0.015625);\n    vec2 _8259 = max(floor(info.yz * exp2(-_8234)), vec2(1.0));\n    return vec4((((vec2(_8239 - (_8243 * 64.0), _8243) * 136.0) + vec2(4.0)) + clamp((_8155 * _8259) - (min(floor(_8169 * exp2(float(level) - _8234)), ceil(_8259 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _8259 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _8312 = dx * info.yz;\n    vec2 _8317 = dy * info.yz;\n    float _8321 = dot(_8312, _8312);\n    float _8325 = dot(_8317, _8317);\n    float _8346 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _8355 = clamp((0.5 * log2(max(max(min(_8321, _8325), max(_8321, _8325) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _8346);\n    float _8358 = floor(_8355);\n    weight = _8355 - _8358;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_8358);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_8358 + 1.0, _8346));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _8385 = dx * tap.zw;\n    vec2 _8390 = dy * tap.zw;\n    float _8398 = max(length(_8385), length(_8390)) * side;\n    float _8402;\n    if (_8398 > 4.0)\n    {\n        _8402 = 4.0 / _8398;\n    }\n    else\n    {\n        _8402 = 1.0;\n    }\n    return vec4(_8385 * _8402, _8390 * _8402);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _8444 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _8450 = min(_8444, vec2(128.0) - _8444);\n    vec3 _8463 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _8471 = bvec3(min(_8450.x, _8450.y) < 2.0);\n    return vec4(vec3(_8471.x ? vec3(0.0).x : _8463.x, _8471.y ? vec3(0.0).y : _8463.y, _8471.z ? vec3(0.0).z : _8463.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8516 = fa_linear_to_srgb(param);\n        c = _8516;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8524 = fa_srgb_to_linear(param_1);\n            c = _8524;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _873;\n    if (i.front_facing)\n    {\n        _873 = i.world_normal;\n    }\n    else\n    {\n        _873 = -i.world_normal;\n    }\n    vec3 _896 = normalize(i.world_tangent.xyz - (_873 * dot(_873, i.world_tangent.xyz)));\n    vec3 _919 = normalize(((_896 * m.x) + ((cross(_873, _896) * i.world_tangent.w) * m.y)) + (_873 * m.z));\n    vec3 _922;\n    if (i.front_facing)\n    {\n        _922 = _919;\n    }\n    else\n    {\n        _922 = -_919;\n    }\n    return _922;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _8661 = dFdx(i.uv);\n    vec2 _8665 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _8661;\n        vec2 param_3 = _8665;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _8661;\n        vec2 param_9 = _8665;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _8705 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _8661;\n        vec2 param_13 = _8665;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _8716 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _8705.xy, _8705.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _8716.xy, _8716.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _8775 = fa_tex_fix(param_21, param_22);\n    vec4 _13464 = base_t;\n    _13464.x = _8775.x;\n    _13464.y = _8775.y;\n    _13464.z = _8775.z;\n    base_t = _13464;\n    vec4 _8789 = (_13464 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _13137 = i.world_normal;\n    vec2 _13160 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _8809 = dFdx(i.uv);\n        vec2 _8813 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _8809;\n            vec2 param_26 = _8813;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _8809;\n            vec2 param_32 = _8813;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _8852 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _8809;\n            vec2 param_36 = _8813;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _8863 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _8852.xy, _8852.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _8863.xy, _8863.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _8922 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_8922 * 2.0) - vec3(1.0);\n        bool _8929 = fa_mesh_fs_params[58].w > 0.5;\n        bool _8936;\n        if (_8929)\n        {\n            _8936 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _8936 = _8929;\n        }\n        if (_8936)\n        {\n            _13160 = m.xy;\n        }\n        else\n        {\n            vec3 _8945 = m;\n            vec2 _8947 = _8945.xy * fa_mesh_fs_params[6].x;\n            vec3 _13473 = _8945;\n            _13473.x = _8947.x;\n            _13473.y = _8947.y;\n            m = _13473;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _13473;\n            _13137 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _8961 = dFdx(i.uv);\n    vec2 _8965 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _8961;\n        vec2 param_51 = _8965;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _8961;\n        vec2 param_57 = _8965;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _9004 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _8961;\n        vec2 param_61 = _8965;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _9015 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _9004.xy, _9004.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _9015.xy, _9015.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _9073 = fa_tex_fix(param_69, param_70);\n    vec4 _13477 = mrt;\n    _13477.x = _9073.x;\n    _13477.y = _9073.y;\n    _13477.z = _9073.z;\n    mrt = _13477;\n    vec2 _9097 = dFdx(i.uv);\n    vec2 _9101 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _9097;\n        vec2 param_74 = _9101;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _9097;\n        vec2 param_80 = _9101;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _9140 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _9097;\n        vec2 param_84 = _9101;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _9151 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _9140.xy, _9140.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _9151.xy, _9151.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _9210 = fa_tex_fix(param_92, param_93);\n    vec2 _9222 = dFdx(i.uv);\n    vec2 _9226 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _9222;\n        vec2 param_97 = _9226;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _9222;\n        vec2 param_103 = _9226;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _9265 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _9222;\n        vec2 param_107 = _9226;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _9276 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _9265.xy, _9265.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _9276.xy, _9276.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _9346 = fa_tex_fix(param_115, param_116);\n    float _13142 = fa_mesh_fs_params[20].x;\n    float _13143 = fa_mesh_fs_params[20].y;\n    float _13146 = fa_mesh_fs_params[20].z;\n    float _13145 = fa_mesh_fs_params[21].w;\n    float _13148 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _13142 *= _9210.y;\n            _13143 *= _9210.z;\n            _13145 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _13146 *= mrt.x;\n            _13148 *= mrt.w;\n        }\n    }\n    return Surface(_8789.xyz, _8789.w, _13137, clamp(fa_mesh_fs_params[5].x * _9073.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _9073.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_9210.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _9346), _13142, _13143, fa_mesh_fs_params[21].xyz, _13145, _13146, fa_mesh_fs_params[20].w, _13148, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _13160);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    vec4 _11432 = fa_light_texel(param);\n    vec2 _11437;\n    if ((level & 1) == 0)\n    {\n        _11437 = _11432.xy;\n    }\n    else\n    {\n        _11437 = _11432.zw;\n    }\n    vec2 _11455 = max(floor(g0.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _11469 = min(floor((uv * _11455) * vec2(0.0078125)), ceil(_11455 * vec2(0.0078125)) - vec2(1.0));\n    int _11485 = (int(_11437.x) + (int(_11469.y) * int(_11437.y))) + int(_11469.x);\n    int param_1 = (base_levels + 8) + (_11485 >> 2);\n    vec4 _11493 = fa_light_texel(param_1);\n    int _11496 = _11485 & 3;\n    float _11500;\n    if (_11496 == 0)\n    {\n        _11500 = _11493.x;\n    }\n    else\n    {\n        float _11508;\n        if (_11496 == 1)\n        {\n            _11508 = _11493.y;\n        }\n        else\n        {\n            float _11516;\n            if (_11496 == 2)\n            {\n                _11516 = _11493.z;\n            }\n            else\n            {\n                _11516 = _11493.w;\n            }\n            _11508 = _11516;\n        }\n        _11500 = _11508;\n    }\n    float _11530 = max(_11500 - 1.0, 0.0);\n    float _11534 = floor(_11530 * 0.000244140625);\n    float _11539 = _11530 - (_11534 * 4096.0);\n    float _11543 = floor(_11539 * 0.015625);\n    vec2 _11559 = max(floor(g0.yz * exp2(-_11534)), vec2(1.0));\n    return vec4(((vec2(_11539 - (_11543 * 64.0), _11543) * 136.0) + vec2(4.0)) + clamp((uv * _11559) - (min(floor(_11469 * exp2(float(level) - _11534)), ceil(_11559 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.0), vec2(131.0)), _11559);\n}\n\nvoid fa_ground_blend(vec3 world, inout Surface s)\n{\n    int _11606 = int(fa_mesh_fs_params[56].w + 0.5);\n    int param = _11606 - 1;\n    vec4 _11611 = fa_light_texel(param);\n    int param_1 = _11606;\n    vec4 _11616 = fa_light_texel(param_1);\n    int param_2 = _11606 + 1;\n    vec4 _11621 = fa_light_texel(param_2);\n    int param_3 = _11606 + 2;\n    vec4 _11626 = fa_light_texel(param_3);\n    int param_4 = _11606 + 3;\n    vec4 _11631 = fa_light_texel(param_4);\n    int param_5 = _11606 + 4;\n    vec4 _11636 = fa_light_texel(param_5);\n    vec4 _11642 = vec4(world, 1.0);\n    float _11649 = dot(_11616, _11642);\n    vec3 _11656 = dFdx(world);\n    vec3 _11659 = dFdy(world);\n    vec2 _11664 = _11631.xy;\n    vec2 _11667 = (vec3(dot(_11611, _11642), _11649, dot(_11621, _11642)).xz * _11664) + vec2(0.5);\n    bool _11671 = any(lessThan(_11667, vec2(0.0)));\n    bool _11678;\n    if (!_11671)\n    {\n        _11678 = any(greaterThan(_11667, vec2(1.0)));\n    }\n    else\n    {\n        _11678 = _11671;\n    }\n    if (_11678)\n    {\n        return;\n    }\n    vec3 _11684 = _11611.xyz;\n    vec3 _11688 = _11621.xyz;\n    vec2 _11696 = _11626.yz;\n    vec2 _11697 = (vec2(dot(_11684, _11656), dot(_11688, _11656)) * _11664) * _11696;\n    vec2 _11713 = (vec2(dot(_11684, _11659), dot(_11688, _11659)) * _11664) * _11696;\n    float _11717 = dot(_11697, _11697);\n    float _11721 = dot(_11713, _11713);\n    vec4 param_6 = _11626;\n    int param_7 = int(_11626.x + 0.5);\n    vec2 param_8 = _11667;\n    int param_9 = int(clamp((0.5 * log2(max(max(min(_11717, _11721), max(_11717, _11721) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _11631.z - 1.0));\n    vec4 _11754 = fa_ground_page(param_6, param_7, param_8, param_9);\n    vec2 _11759 = _11754.xy - vec2(0.5);\n    vec2 _11762 = floor(_11759);\n    ivec2 _11763 = ivec2(_11762);\n    vec2 _11774 = _11759 - _11762;\n    vec4 _11781 = texelFetch(fa_emissive_tex_fa_smp, _11763, 0);\n    vec4 _11789 = texelFetch(fa_emissive_tex_fa_smp, _11763 + ivec2(1, 0), 0);\n    vec4 _11797 = texelFetch(fa_emissive_tex_fa_smp, _11763 + ivec2(0, 1), 0);\n    vec4 _11805 = texelFetch(fa_emissive_tex_fa_smp, _11763 + ivec2(1), 0);\n    ivec2 _11812 = _11763 + ivec2(int(_11626.w + 0.5), 0);\n    vec4 _11814 = texelFetch(fa_emissive_tex_fa_smp, _11812, 0);\n    vec4 _11824 = texelFetch(fa_emissive_tex_fa_smp, _11812 + ivec2(1, 0), 0);\n    vec4 _11834 = texelFetch(fa_emissive_tex_fa_smp, _11812 + ivec2(0, 1), 0);\n    vec4 _11844 = texelFetch(fa_emissive_tex_fa_smp, _11812 + ivec2(1), 0);\n    float _11855 = ((_11781.w * 65280.0) + (_11814.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11864 = ((_11789.w * 65280.0) + (_11824.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11873 = ((_11797.w * 65280.0) + (_11834.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11882 = ((_11805.w * 65280.0) + (_11844.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11889 = _11774.x;\n    float _11897 = _11774.y;\n    float _11900 = _11636.y;\n    float _11915 = 1.0 - smoothstep(0.0, fa_mesh_fs_params[60].w, (_11649 - (_11636.x + (mix(mix(_11855, _11864, _11889), mix(_11873, _11882, _11889), _11897) * _11900))) * _11636.z);\n    if (_11915 <= 0.0)\n    {\n        return;\n    }\n    vec4 _11926 = vec4(_11889);\n    vec4 _11936 = vec4(_11897);\n    vec4 _11937 = mix(mix(_11781, _11789, _11926), mix(_11797, _11805, _11926), _11936);\n    vec4 _11954 = mix(mix(_11814, _11824, _11926), mix(_11834, _11844, _11926), _11936);\n    vec2 _11964 = vec2(1.0) / max(_11664 * _11754.zw, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _12002 = (_11954.xy * 2.0) - vec2(1.0);\n    vec3 _12022 = (normalize(vec3(-((mix(_11864 - _11855, _11882 - _11873, _11897) * _11900) / _11964.x), 1.0, -((mix(_11873 - _11855, _11882 - _11864, _11889) * _11900) / _11964.y))) * sqrt(max(1.0 - dot(_12002, _12002), 0.0))) + vec3(_12002.x, 0.0, _12002.y);\n    vec3 _12047;\n    if (_11631.w > 0.5)\n    {\n        vec3 param_10 = _11937.xyz;\n        float param_11 = 1.0;\n        vec3 _12054 = fa_tex_fix(param_10, param_11);\n        _12047 = _12054;\n    }\n    else\n    {\n        _12047 = _11937.xyz;\n    }\n    vec3 _12060 = vec3(_11915);\n    s.albedo = mix(s.albedo, _12047, _12060);\n    s.normal = normalize(mix(s.normal, normalize(((_11684 * _12022.x) + (_11616.xyz * _12022.y)) + (_11688 * _12022.z)), _12060));\n    s.roughness = mix(s.roughness, _11954.z, _11915);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2346 = rect.zw - rect.xy;\n    vec2 _2350 = _2346 * atlas;\n    vec2 _2354 = ddx * _2350;\n    vec2 _2358 = ddy * _2350;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2346), clamp(0.5 * log2(max(max(dot(_2354, _2354), dot(_2358, _2358)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2391 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2398;\n    if (!_2391)\n    {\n        _2398 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2398 = _2391;\n    }\n    if (_2398)\n    {\n        return;\n    }\n    vec3 _2404 = dFdx(world_pos);\n    vec3 _2407 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2411 = fa_cluster_texel(param);\n    int _2415 = int(_2411.w);\n    if (_2415 < 1)\n    {\n        return;\n    }\n    int _2425 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2425;\n    vec4 _2429 = fa_light_texel(param_1);\n    vec2 _2432 = _2429.yz;\n    int _2436 = int(_2429.w);\n    int param_2 = _2425 + 1;\n    vec4 _2441 = fa_light_texel(param_2);\n    float _2442 = _2441.x;\n    int _2448 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2452 = int(_2411.z);\n    vec3 _2717;\n    for (int k = 0; k < _2415; k++)\n    {\n        int _2465 = _2452 + k;\n        int param_3 = _2436 + (_2465 >> 2);\n        int _2482 = (_2425 + 2) + (int(fa_light_texel(param_3)[_2465 & 3]) * 7);\n        int param_4 = _2482 + 6;\n        vec4 _2487 = fa_light_texel(param_4);\n        if (((int(_2487.w + 0.5) >> _2448) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2482;\n        vec4 _2502 = fa_light_texel(param_5);\n        int param_6 = _2482 + 1;\n        vec4 _2507 = fa_light_texel(param_6);\n        int param_7 = _2482 + 2;\n        vec4 _2512 = fa_light_texel(param_7);\n        vec3 _2515 = _2502.xyz;\n        float _2520 = dot(_2515, world_pos) + _2502.w;\n        vec3 _2522 = _2507.xyz;\n        float _2527 = dot(_2522, world_pos) + _2507.w;\n        vec3 _2529 = _2512.xyz;\n        float _2534 = dot(_2529, world_pos) + _2512.w;\n        bool _2539 = abs(_2520) > 0.5;\n        bool _2547;\n        if (!_2539)\n        {\n            _2547 = abs(_2527) > 0.5;\n        }\n        else\n        {\n            _2547 = _2539;\n        }\n        bool _2555;\n        if (!_2547)\n        {\n            _2555 = abs(_2534) > 0.5;\n        }\n        else\n        {\n            _2555 = _2547;\n        }\n        if (_2555)\n        {\n            continue;\n        }\n        float _2570 = clamp(dot(geo_normal, normalize(_2529)) * _2487.z, 0.0, 1.0);\n        if (_2570 <= 0.0)\n        {\n            continue;\n        }\n        float _2590 = (clamp((0.5 - abs(_2534)) * 10.0, 0.0, 1.0) * _2570) * _2487.x;\n        vec2 _2598 = vec2(_2520 + 0.5, 0.5 - _2527);\n        vec2 _2608 = vec2(dot(_2515, _2404), dot(_2522, _2404));\n        vec2 _2618 = vec2(dot(_2515, _2407), dot(_2522, _2407));\n        int param_8 = _2482 + 5;\n        vec4 _2623 = fa_light_texel(param_8);\n        int param_9 = _2482 + 3;\n        vec4 _2628 = fa_light_texel(param_9);\n        int param_10 = _2482 + 4;\n        vec4 _2633 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2623.xyz;\n        bool _2643 = _2628.z > _2628.x;\n        if (_2643)\n        {\n            vec4 param_11 = _2628;\n            vec2 param_12 = _2598;\n            vec2 param_13 = _2432;\n            vec2 param_14 = _2608;\n            vec2 param_15 = _2618;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2442 > 0.5) && (_2442 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2669 = fa_dc_to_linear(param_16);\n                vec4 _13256 = tx;\n                _13256.x = _2669.x;\n                _13256.y = _2669.y;\n                _13256.z = _2669.z;\n                tx = _13256;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2590 * tex_a) * _2623.w, 0.0, 1.0)));\n        if (_2633.z > _2633.x)\n        {\n            vec4 param_17 = _2633;\n            vec2 param_18 = _2598;\n            vec2 param_19 = _2432;\n            vec2 param_20 = _2608;\n            vec2 param_21 = _2618;\n            vec4 _2713 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2442 > 1.5)\n            {\n                vec3 param_22 = _2713.xyz;\n                vec3 _2723 = fa_dc_to_srgb(param_22);\n                _2717 = _2723;\n            }\n            else\n            {\n                _2717 = _2713.xyz;\n            }\n            vec3 _2732 = (_2717 * 2.0) - vec3(1.0);\n            vec2 _2737 = _2732.xy * _2487.y;\n            vec3 _2759 = (normalize(_2515) * _2737.x) + (normalize(_2522) * _2737.y);\n            vec3 _2762 = normalize(normal);\n            normal = normalize(mix(_2762, normalize((_2762 * max(_2732.z, 0.0500000007450580596923828125)) + (_2759 - (_2762 * dot(_2762, _2759)))), vec3(clamp(_2590 * (_2643 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _9677 = ix < org.x;\n    bool _9686;\n    if (!_9677)\n    {\n        _9686 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9686 = _9677;\n    }\n    bool _9694;\n    if (!_9686)\n    {\n        _9694 = iz < org.y;\n    }\n    else\n    {\n        _9694 = _9686;\n    }\n    bool _9703;\n    if (!_9694)\n    {\n        _9703 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9703 = _9694;\n    }\n    if (_9703)\n    {\n        return 0.0;\n    }\n    int _9713 = ((ix & 31) * 32) + (iz & 31);\n    int _9718 = base + (_9713 >> 2);\n    vec4 _9729 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9718 & 1023, _9718 >> 10), 0);\n    int _9732 = _9713 & 3;\n    float _9736;\n    if (_9732 == 0)\n    {\n        _9736 = _9729.x;\n    }\n    else\n    {\n        float _9744;\n        if (_9732 == 1)\n        {\n            _9744 = _9729.y;\n        }\n        else\n        {\n            float _9752;\n            if (_9732 == 2)\n            {\n                _9752 = _9729.z;\n            }\n            else\n            {\n                _9752 = _9729.w;\n            }\n            _9744 = _9752;\n        }\n        _9736 = _9744;\n    }\n    return float(y < (_9736 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9782 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9787 = _9782.xz - vec2(0.5);\n    vec2 _9790 = floor(_9787);\n    vec2 _9794 = _9787 - _9790;\n    int _9798 = int(_9790.x);\n    int _9802 = int(_9790.y);\n    int _9806 = int(fa_mesh_fs_params[68].x);\n    ivec2 _9814 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _9798;\n    int param_1 = _9802;\n    float _9822 = _9782.y;\n    float param_2 = _9822;\n    int param_3 = _9806;\n    ivec2 param_4 = _9814;\n    int _9830 = _9798 + 1;\n    int param_5 = _9830;\n    int param_6 = _9802;\n    float param_7 = _9822;\n    int param_8 = _9806;\n    ivec2 param_9 = _9814;\n    int _9844 = _9802 + 1;\n    int param_10 = _9798;\n    int param_11 = _9844;\n    float param_12 = _9822;\n    int param_13 = _9806;\n    ivec2 param_14 = _9814;\n    int param_15 = _9830;\n    int param_16 = _9844;\n    float param_17 = _9822;\n    int param_18 = _9806;\n    ivec2 param_19 = _9814;\n    float _9874 = _9794.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9874), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9874), _9794.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _9464 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _9474 = _9464 + vec3(dot(_9464, _9464.yzx + vec3(33.3300018310546875)));\n    return fract((_9474.x + _9474.y) * _9474.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _9488 = floor(p);\n    vec2 _9491 = fract(p);\n    vec2 _9499 = (_9491 * _9491) * (vec2(3.0) - (_9491 * 2.0));\n    vec2 _9504 = mod(_9488, vec2(period));\n    vec2 _9511 = mod(_9488 + vec2(1.0), vec2(period));\n    vec2 param = _9504;\n    vec2 param_1 = vec2(_9511.x, _9504.y);\n    float _9523 = _9499.x;\n    vec2 param_2 = vec2(_9504.x, _9511.y);\n    vec2 param_3 = _9511;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9523), mix(fa_hash21(param_2), fa_hash21(param_3), _9523), _9499.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _9566 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9566 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _9574 = xz * 3.0;\n    vec2 _9580 = mod(floor(_9574), vec2(3840.0));\n    vec2 param = _9580 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _9598 = fract(_9574) - vec2(0.5);\n    vec2 param_1 = _9580 + vec2(3.0);\n    vec2 param_2 = _9580 + vec2(29.0);\n    vec2 _9616 = _9598 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _9580 + vec2(17.0);\n    float _9628 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _9631 = length(_9616);\n    float _9636 = _9631 - (_9628 * 0.3499999940395355224609375);\n    return (_9616 / vec2(max(_9631, 9.9999997473787516355514526367188e-05))) * ((sin(_9636 * 70.0) * (((1.0 - _9628) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9636)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_9598.x), abs(_9598.y))))) * _9566);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9890 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _9890;\n    float _9894 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _9894;\n    float _9898 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _9898;\n    if (((_9890 <= 0.0) && (_9894 <= 0.0)) && (_9898 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9916 = 1.0 - fa_shelter(param);\n    float _9918 = wet;\n    float _9919 = _9918 * _9916;\n    wet = _9919;\n    float _9921 = snow;\n    float _9922 = _9921 * _9916;\n    snow = _9922;\n    float _9924 = pud;\n    float _9925 = _9924 * _9916;\n    pud = _9925;\n    if (((_9919 <= 0.0) && (_9922 <= 0.0)) && (_9925 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9940 = s.normal;\n    float _9944 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9940).y);\n    float _9947 = s.metallic;\n    float _9949 = 1.0 - clamp(_9947, 0.0, 1.0);\n    float _9953 = 1.0 - _9944;\n    float _9954 = wet * _9953;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9954) * _9949));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9954);\n    float _9977 = (0.300000011920928955078125 * _9954) * _9949;\n    if (_9977 > s.clearcoat)\n    {\n        s.clearcoat = _9977;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9990;\n    if (pud > 0.0)\n    {\n        _9990 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9990 = 0.0;\n    }\n    if (_9990 > 0.0)\n    {\n        vec2 _10008 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _10008 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_10008 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10041 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9990) * _9953;\n        if (_10041 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_10041));\n            float _10056 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_10056 > 0.0)\n            {\n                vec2 param_5 = _10008;\n                float param_6 = _10056;\n                float param_7 = fa_footprint;\n                vec2 _10068 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_10068.x, 0.0, _10068.y) * _10041);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10041));\n            s.metallic *= (1.0 - _10041);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10041);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10041);\n            s.clearcoat = max(s.clearcoat, _10041);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9944 * 0.949999988079071044921875));\n    s.metallic *= _9953;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9944);\n    s.clearcoat *= _9953;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _10157 = float(3 << rootLevel);\n    float span = _10157;\n    vec3 _10163 = floor(rel / vec3(_10157));\n    bool _10166 = any(lessThan(_10163, vec3(0.0)));\n    bool _10174;\n    if (!_10166)\n    {\n        _10174 = any(greaterThanEqual(_10163, dims));\n    }\n    else\n    {\n        _10174 = _10166;\n    }\n    if (_10174)\n    {\n        return 0;\n    }\n    int _10194 = int((_10163.x + (dims.x * (_10163.y + (dims.y * _10163.z)))) + 0.5);\n    int param = base + (_10194 / 4);\n    int code = int(fa_light_texel(param)[_10194 & 3]);\n    vec3 org = _10163 * span;\n    int _10212 = rootLevel + 2;\n    for (int k = 0; (k < _10212) && (code > 0); k++)\n    {\n        float _10225 = span;\n        float _10226 = _10225 * 0.5;\n        span = _10226;\n        vec3 _10228 = org;\n        vec3 _10233 = step(_10228 + vec3(_10226), rel);\n        org = _10228 + (_10233 * _10226);\n        int _10251 = int(((_10233.x + (2.0 * _10233.y)) + (4.0 * _10233.z)) + 0.5);\n        int param_1 = (base + code) + (_10251 / 4);\n        code = int(fa_light_texel(param_1)[_10251 & 3]);\n    }\n    int _10268;\n    if (code < 0)\n    {\n        _10268 = -code;\n    }\n    else\n    {\n        _10268 = 0;\n    }\n    return _10268;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5925 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5928 = _5925.x;\n    float _5930 = _5925.z;\n    vec2 e = vec2(_5928, _5930);\n    if (_5925.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5930)) * ((_5928 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5928)) * ((_5930 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _10283 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _10291 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _10299 = fa_light_texel(param_2);\n    float _10303 = max(_10283.w, 9.9999997473787516355514526367188e-05);\n    vec3 _10311 = (fa_world_pos - _10283.xyz) / vec3(_10303);\n    int _10318 = region + int(_10299.x + 0.5);\n    int param_3 = _10318;\n    vec3 param_4 = _10311;\n    vec3 param_5 = _10291.xyz;\n    int param_6 = int(_10291.w + 0.5);\n    int _10332 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_10332 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _10346 = _10311 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _10350 = _10318 + _10332;\n    int param_7 = _10350;\n    vec4 _10352 = fa_light_texel(param_7);\n    bool _10356 = _10352.x < 0.0;\n    int _10359;\n    if (_10356)\n    {\n        _10359 = min(int(_10352.y + 0.5), 8);\n    }\n    else\n    {\n        _10359 = 1;\n    }\n    float _10375 = 0.3257350027561187744140625 * n.y;\n    float _10379 = 0.3257350027561187744140625 * n.z;\n    float _10383 = 0.3257350027561187744140625 * n.x;\n    float _10391 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _10398 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10408 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10415 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10429 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _10439 = 8 + int(_10299.w);\n    int _10451;\n    float _10608;\n    float _10621;\n    float _10635;\n    for (int i = 0; i < _10359; i++)\n    {\n        if (_10356)\n        {\n            int param_8 = (_10350 + 1) + (i / 4);\n            _10451 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _10451 = _10332;\n        }\n        vec4 brick = _10352;\n        if (_10356)\n        {\n            int param_9 = _10318 + _10451;\n            brick = fa_light_texel(param_9);\n        }\n        int _10484 = int(brick.x + 0.5);\n        int _10487 = _10484 & 15;\n        float _10491 = float(1 << _10487);\n        bool _10494 = !_10356;\n        bool _10500;\n        if (_10494)\n        {\n            _10500 = (_10484 & 16) != 0;\n        }\n        else\n        {\n            _10500 = _10494;\n        }\n        bool _10504 = (_10484 & 32) != 0;\n        vec3 spot = _10311;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_10356)\n        {\n            vec3 _10513 = spot;\n            vec3 _10522 = clamp(_10513, brick.yzw, brick.yzw + vec3(3.0 * _10491));\n            float _10529 = 1.0 - (length(_10513 - _10522) / _10491);\n            within = _10529;\n            spot = _10522;\n            if (!(_10529 > 0.0))\n            {\n                continue;\n            }\n            float _10539 = 1.0 - within;\n            pull = within / max(_10539 * _10539, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _10303 * _10491;\n            info.x = float(_10487);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _10566 = (spot - brick.yzw) / vec3(_10491);\n        vec3 _10569 = floor(_10566);\n        vec3 _10571 = clamp(_10569, vec3(0.0), vec3(2.0));\n        vec3 _10576 = clamp(_10566 - _10571, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _10439; k++)\n        {\n            float _10594 = float(k & 1);\n            float _10598 = float((k >> 1) & 1);\n            float _10602 = float((k >> 2) & 1);\n            if (_10594 > 0.5)\n            {\n                _10608 = _10576.x;\n            }\n            else\n            {\n                _10608 = 1.0 - _10576.x;\n            }\n            if (_10598 > 0.5)\n            {\n                _10621 = _10576.y;\n            }\n            else\n            {\n                _10621 = 1.0 - _10576.y;\n            }\n            if (_10602 > 0.5)\n            {\n                _10635 = _10576.z;\n            }\n            else\n            {\n                _10635 = 1.0 - _10576.z;\n            }\n            float w = (_10608 * _10621) * _10635;\n            vec3 _10649 = _10571 + vec3(_10594, _10598, _10602);\n            int _10662 = int(((_10649.x + (4.0 * _10649.y)) + (16.0 * _10649.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_10318 + _10451) + 1) + (_10662 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _10682 = int(blocks[_10662 & 3]);\n            if (_10682 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_10682 < 0))\n            {\n                continue;\n            }\n            vec2 _10710 = vec2(float(_10682 % 102) * 10.0, 1024.0 + (float(_10682 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_10504)\n            {\n                vec2 param_11 = _10710 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _10736 = ((_10346 - (brick.yzw + (_10649 * _10491))) * _10303) - moved;\n            float _10739 = length(_10736);\n            if (_10739 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _10748 = _10736 / vec3(_10739);\n                float _10755 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_10748, n)) * 0.5);\n                w *= (_10755 * _10755);\n                if (!_10500)\n                {\n                    vec3 param_12 = _10748;\n                    vec2 param_13 = (_10710 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _10776 = fa_gi_fetch(param_13);\n                    float _10783 = min(_10739 / _10299.y, 1.0);\n                    float _10786 = _10776.x;\n                    if (_10783 > _10786)\n                    {\n                        float _10799 = max(_10776.y - (_10786 * _10786), 0.0);\n                        float _10804 = _10783 - _10786;\n                        float _10813 = _10799 / max(_10799 + (_10804 * _10804), 9.9999999600419720025001879548654e-13);\n                        w *= ((_10813 * _10813) * _10813);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _10710 + vec2(0.5, 10.5);\n            vec4 _10834 = fa_gi_fetch(param_14);\n            vec2 param_15 = _10710 + vec2(1.5, 10.5);\n            vec4 _10840 = fa_gi_fetch(param_15);\n            vec2 param_16 = _10710 + vec2(2.5, 10.5);\n            vec4 _10846 = fa_gi_fetch(param_16);\n            vec2 param_17 = _10710 + vec2(3.5, 10.5);\n            vec4 _10852 = fa_gi_fetch(param_17);\n            vec2 param_18 = _10710 + vec2(4.5, 10.5);\n            vec4 _10858 = fa_gi_fetch(param_18);\n            vec2 param_19 = _10710 + vec2(5.5, 10.5);\n            vec4 _10864 = fa_gi_fetch(param_19);\n            vec2 param_20 = _10710 + vec2(6.5, 10.5);\n            here += ((((((((((_10834.xyz * 0.2820948064327239990234375) + (vec3(_10834.w, _10840.xy) * _10375)) + (vec3(_10840.zw, _10846.x) * _10379)) + (_10846.yzw * _10383)) + (_10852.xyz * _10391)) + (vec3(_10852.w, _10858.xy) * _10398)) + (vec3(_10858.zw, _10864.x) * _10408)) + (_10864.yzw * _10415)) + (fa_gi_fetch(param_20).xyz * _10429)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _10956 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_10956 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_10956 / total));\n        weights += _10956;\n        if (_10494 || (_10956 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_10569, vec3(1.0)), 2.0);\n        }\n        if (_10356 && (_10956 > strongest))\n        {\n            strongest = _10956;\n            spacing = _10303 * _10491;\n            info.x = float(_10487);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _10299.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _11030 = !moving;\n    bool _11037;\n    if (_11030)\n    {\n        _11037 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _11037 = _11030;\n    }\n    if (_11037)\n    {\n        return;\n    }\n    vec4 _11042 = slot;\n    float _11044 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _11042;\n    spacing = _11044;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _11053 = left * layer.w;\n    bool _11056 = !(left > 0.001000000047497451305389404296875);\n    bool _11063;\n    if (!_11056)\n    {\n        _11063 = !(_11053 > 0.0);\n    }\n    else\n    {\n        _11063 = _11056;\n    }\n    if (_11063)\n    {\n        return;\n    }\n    acc += (layer.xyz * _11053);\n    left -= _11053;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _11081 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _11086 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _11086) && (i < 8); i++)\n    {\n        int param = _11081;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _11128 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _11128;\n        if (!(_11128.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_11086 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, 0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7602;\n    if (fa_lm.z > 0.5)\n    {\n        _7602 = 0.0;\n    }\n    else\n    {\n        _7602 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _7618 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_7602 >= 1.0) && (!_7618))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _7633 = fa_light_texel(param_1);\n    bool _7648;\n    if (_7618)\n    {\n        _7648 = (int(_7633.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _7648 = _7618;\n    }\n    if (_7648)\n    {\n        return 0.0;\n    }\n    bool _7653 = _7602 < 1.0;\n    bool _7659;\n    if (_7653)\n    {\n        _7659 = _7633.w > 0.5;\n    }\n    else\n    {\n        _7659 = _7653;\n    }\n    return _7659 ? _7602 : 1.0;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1309 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1322 = (c - (ru * hx)) - p;\n        vec3 _1328 = ru * (2.0 * hx);\n        float _1334 = max(dot(_1328, _1328), 9.9999999392252902907785028219223e-09);\n        float _1338 = dot(_1322, _1328);\n        float t = clamp((-_1338) / _1334, 0.0, 1.0);\n        if (_1309)\n        {\n            float _1353 = dot(r, _1328);\n            float _1359 = _1334 - (_1353 * _1353);\n            if (abs(_1359) > (9.9999997473787516355514526367188e-06 * _1334))\n            {\n                t = clamp(((dot(r, _1322) * _1353) - _1338) / _1359, 0.0, 1.0);\n            }\n        }\n        return (p + _1322) + (_1328 * t);\n    }\n    vec3 q = p;\n    float _1391 = dot(r, axis);\n    bool _1398;\n    if (_1309)\n    {\n        _1398 = abs(_1391) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1398 = _1309;\n    }\n    if (_1398)\n    {\n        float _1408 = dot(c - p, axis) / _1391;\n        if (_1408 > 0.0)\n        {\n            q = p + (r * _1408);\n        }\n    }\n    vec3 _1421 = q - c;\n    vec2 xy = vec2(dot(_1421, ru), dot(_1421, uu));\n    if (shape > 0.5)\n    {\n        float _1436 = length(xy);\n        if (_1436 > hx)\n        {\n            xy *= (hx / _1436);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1229 = dot(d, right);\n    float _1233 = dot(d, up);\n    float _1244;\n    if (((_1229 * _1229) + (_1233 * _1233)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1244 = atan(_1233, _1229) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1244 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1244 - floor(_1244)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _934 = abs(d);\n    float _936 = _934.x;\n    float _938 = _934.y;\n    bool _939 = _936 >= _938;\n    bool _947;\n    if (_939)\n    {\n        _947 = _936 >= _934.z;\n    }\n    else\n    {\n        _947 = _939;\n    }\n    int _948;\n    if (_947)\n    {\n        _948 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _961;\n        if (_938 >= _934.z)\n        {\n            _961 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _961 = (d.z > 0.0) ? 4 : 5;\n        }\n        _948 = _961;\n    }\n    return _948;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nvec3 fa_cloud_shadow(vec4 e, vec2 centre, vec3 p, vec3 l)\n{\n    vec2 _1155 = ((p.xz - ((l.xz / vec2(max(l.y, 0.07999999821186065673828125))) * p.y)) * vec2(e.w, -e.w)) + vec2(0.5);\n    vec2 _1168 = abs(_1155 - ((centre * vec2(e.w, -e.w)) + vec2(0.5)));\n    float _1174 = floor(e.z * 0.000244140625);\n    vec2 param = vec2(e.z - (_1174 * 4096.0), _1174);\n    vec2 param_1 = fract(_1155);\n    return mix(mix(fa_cookie_sample(param, param_1), vec3(e.x), vec3(clamp((max(_1168.x, _1168.y) - 0.4199999868869781494140625) * 12.5, 0.0, 1.0))), vec3(1.0), vec3(clamp((p.y - e.y) * 0.0024999999441206455230712890625, 0.0, 1.0)));\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1474 = fa_light_base(param);\n    bool _1478 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1474;\n    vec4 _1482 = fa_light_texel(param_1);\n    int param_2 = _1474 + 1;\n    vec4 _1487 = fa_light_texel(param_2);\n    float _1490 = _1487.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1500 = _1478 && (_1490 > 2.5);\n    fa_light_is_area = _1500;\n    bool _1502 = _1490 < 0.5;\n    vec3 l;\n    if (_1502)\n    {\n        l = normalize(_1482.xyz);\n        if (_1478)\n        {\n            int param_3 = _1474 + 6;\n            vec4 _1516 = fa_light_texel(param_3);\n            float _1518 = _1516.z;\n            if (_1518 > 0.5)\n            {\n                int param_4 = _1474 + 4;\n                vec4 _1526 = fa_light_texel(param_4);\n                int param_5 = _1474 + 5;\n                vec4 _1531 = fa_light_texel(param_5);\n                bool _1552 = _1518 < 1.5;\n                bool _1559;\n                if (!_1552)\n                {\n                    _1559 = _1518 > 2.5;\n                }\n                else\n                {\n                    _1559 = _1552;\n                }\n                if (_1559)\n                {\n                    vec2 param_6 = _1516.xy;\n                    vec2 param_7 = fract(vec2(dot(world_pos, _1526.xyz) * _1526.w, (-dot(world_pos, _1531.xyz)) * _1531.w) + vec2(0.5));\n                    fa_light_tint = fa_cookie_sample(param_6, param_7);\n                }\n                if (_1518 > 1.5)\n                {\n                    int param_8 = _1474 + 7;\n                    int param_9 = _1474 + 2;\n                    vec4 param_10 = fa_light_texel(param_8);\n                    vec2 param_11 = vec2(_1516.w, fa_light_texel(param_9).w);\n                    vec3 param_12 = world_pos;\n                    vec3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13);\n                }\n            }\n        }\n    }\n    else\n    {\n        vec3 _1599 = _1482.xyz;\n        vec3 _1601 = _1599 - world_pos;\n        vec3 to_light = _1601;\n        float _1604 = length(_1601);\n        float reach = _1604;\n        bool front = true;\n        if (_1500)\n        {\n            int param_14 = _1474 + 7;\n            reach = max(_1604 - fa_light_texel(param_14).w, 0.0);\n            int param_15 = _1474 + 4;\n            vec4 _1627 = fa_light_texel(param_15);\n            int param_16 = _1474 + 5;\n            vec4 _1632 = fa_light_texel(param_16);\n            int param_17 = _1474 + 6;\n            vec4 _1637 = fa_light_texel(param_17);\n            float _1638 = _1637.w;\n            int param_18 = _1474 + 2;\n            vec3 _1645 = normalize(fa_light_texel(param_18).xyz);\n            bool _1647 = _1638 > 1.5;\n            bool _1655;\n            if (!_1647)\n            {\n                _1655 = dot(_1645, to_light) < 0.0;\n            }\n            else\n            {\n                _1655 = _1647;\n            }\n            front = _1655;\n            vec3 r = vec3(0.0);\n            bool _1661 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1672;\n            if (_1661)\n            {\n                _1672 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1672 = _1661;\n            }\n            vec4 _1673;\n            if (_1672)\n            {\n                _1673 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1673 = fa_mesh_fs_params[0];\n            }\n            vec3 _1686 = _1673.xyz - world_pos;\n            bool _1690 = dot(n, n) > 0.5;\n            bool _1698;\n            if (_1690)\n            {\n                _1698 = dot(_1686, _1686) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1698 = _1690;\n            }\n            if (_1698)\n            {\n                r = reflect(-normalize(_1686), normalize(n));\n            }\n            vec3 param_19 = _1599;\n            vec3 param_20 = _1645;\n            vec3 param_21 = _1627.xyz;\n            vec3 param_22 = _1632.xyz;\n            float param_23 = _1627.w;\n            float param_24 = _1632.w;\n            float param_25 = _1638;\n            vec3 param_26 = world_pos;\n            vec3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1734 = length(to_light);\n        dist = _1734;\n        l = to_light / vec3(max(_1734, 9.9999997473787516355514526367188e-05));\n        float _1748 = reach / max(_1482.w, 0.001000000047497451305389404296875);\n        float _1754 = clamp(1.0 - (_1748 * _1748), 0.0, 1.0);\n        float _1756;\n        if (front)\n        {\n            _1756 = _1754 * _1754;\n        }\n        else\n        {\n            _1756 = 0.0;\n        }\n        atten = _1756;\n        bool _1767 = _1490 < 2.5;\n        if ((_1490 > 1.5) && _1767)\n        {\n            int param_28 = _1474 + 2;\n            vec4 _1775 = fa_light_texel(param_28);\n            float _1785 = _1775.w;\n            int param_29 = _1474 + 3;\n            vec4 _1790 = fa_light_texel(param_29);\n            float _1791 = _1790.x;\n            float cos_inner = _1791;\n            if (_1791 > 1.5)\n            {\n                cos_inner = mix(_1785, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1785, cos_inner, dot(-l, normalize(_1775.xyz)));\n        }\n        if (_1478 && (_1490 < 1.5))\n        {\n            int param_30 = _1474 + 6;\n            vec4 _1815 = fa_light_texel(param_30);\n            if (_1815.z > 0.5)\n            {\n                vec3 _1823 = -to_light;\n                int param_31 = _1474 + 4;\n                int param_32 = _1474 + 5;\n                vec3 _1837 = fa_light_texel(param_31).xyz;\n                vec3 _1841 = fa_light_texel(param_32).xyz;\n                vec3 _1850 = vec3(dot(_1823, _1837), dot(_1823, _1841), dot(_1823, cross(_1837, _1841)));\n                vec3 param_33 = _1850;\n                int _1854 = fa_cube_face(param_33);\n                int param_34 = _1854;\n                vec3 param_35;\n                vec3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                vec2 _1881 = vec2(dot(_1850, cross(param_35, param_36)), dot(_1850, param_36)) / vec2(max(dot(_1850, param_35), 9.9999997473787516355514526367188e-05));\n                int _1885 = _1854 / 3;\n                vec2 param_37 = _1815.xy + (vec2(float(_1854 - (_1885 * 3)), float(_1885)) * 256.0);\n                vec2 param_38 = vec2(0.5 + (0.5 * _1881.x), 0.5 - (0.5 * _1881.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38);\n            }\n            int param_39 = _1474 + 7;\n            vec4 _1915 = fa_light_texel(param_39);\n            if (_1915.z > 0.5)\n            {\n                int param_40 = _1474 + 2;\n                int param_41 = _1474 + 4;\n                int param_42 = _1474 + 5;\n                vec2 param_43 = _1915.xy;\n                vec3 param_44 = -l;\n                vec3 param_45 = normalize(fa_light_texel(param_40).xyz);\n                vec3 param_46 = fa_light_texel(param_41).xyz;\n                vec3 param_47 = fa_light_texel(param_42).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47);\n            }\n        }\n        else\n        {\n            if (_1478 && _1767)\n            {\n                int param_48 = _1474 + 6;\n                vec4 _1962 = fa_light_texel(param_48);\n                int param_49 = _1474 + 7;\n                vec4 _1967 = fa_light_texel(param_49);\n                bool _1970 = _1962.z > 0.5;\n                bool _1977;\n                if (!_1970)\n                {\n                    _1977 = _1967.z > 0.5;\n                }\n                else\n                {\n                    _1977 = _1970;\n                }\n                if (_1977)\n                {\n                    int param_50 = _1474 + 2;\n                    vec4 _1984 = fa_light_texel(param_50);\n                    vec3 _1988 = normalize(_1984.xyz);\n                    int param_51 = _1474 + 4;\n                    vec4 _1993 = fa_light_texel(param_51);\n                    int param_52 = _1474 + 5;\n                    vec4 _1998 = fa_light_texel(param_52);\n                    if (_1970)\n                    {\n                        vec3 _2006 = -to_light;\n                        float _2013 = _1984.w;\n                        float _2029 = 0.5 / max(dot(_2006, _1988) * (sqrt(max(1.0 - (_2013 * _2013), 0.0)) / max(_2013, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_53 = _1962.xy;\n                        vec2 param_54 = vec2(0.5 + (dot(_2006, _1993.xyz) * _2029), 0.5 - (dot(_2006, _1998.xyz) * _2029));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54);\n                    }\n                    if (_1967.z > 0.5)\n                    {\n                        vec2 param_55 = _1967.xy;\n                        vec3 param_56 = -l;\n                        vec3 param_57 = _1988;\n                        vec3 param_58 = _1993.xyz;\n                        vec3 param_59 = _1998.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _12908 = _1487.xyz * atten;\n    if (_1478)\n    {\n        _12908 *= fa_light_tint;\n    }\n    int _2098;\n    if (_1502)\n    {\n        _2098 = 0;\n    }\n    else\n    {\n        _2098 = ((_1490 > 1.5) && (_1490 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _12908, atten, 1.0, dist, _2098);\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _7954 = n < 0;\n    bool _7961;\n    if (!_7954)\n    {\n        _7961 = n >= fa_light_count();\n    }\n    else\n    {\n        _7961 = _7954;\n    }\n    if (_7961)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _7969 = fa_cl_light(param);\n    int param_1 = _7969;\n    float _7973 = fa_baked_keep(param_1);\n    if (_7973 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _7969;\n    vec3 param_3 = i.world_pos;\n    vec3 param_4 = i.world_normal;\n    LightSample _7989 = fa_light_sample_n(param_2, param_3, param_4);\n    return LightSample(_7989.direction, _7989.color * _7973, _7989.attenuation * _7973, _7989.shadow, _7989._distance, _7989.type);\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5490 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5497 = texelFetch(fa_screen_tex_fa_shadow_smp, _5490, 0);\n    bool _5500 = _5497.w > 0.5;\n    bool _5510;\n    if (_5500)\n    {\n        _5510 = abs(d - _5497.x) <= tol;\n    }\n    else\n    {\n        _5510 = _5500;\n    }\n    if (_5510)\n    {\n        best = min(best, mod(floor(_5497.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5490;\n    }\n    return best;\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3687 = int(face.y + 0.5);\n    int _3698 = 32 >> _3687;\n    int _3701 = 32 >> ((want < _3687) ? _3687 : want);\n    int n = _3701;\n    vec2 _3713 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3725 = ivec2(clamp(floor(_3713 * float(_3701)), vec2(0.0), vec2(float(_3701 - 1))));\n    ivec2 page = _3725;\n    int _3743 = (((((_3698 * _3698) - (_3701 * _3701)) * 4) / 3) + (_3725.y * _3701)) + _3725.x;\n    int param = int(face.x + 0.5) + (_3743 >> 2);\n    vec4 _3753 = fa_light_texel(param);\n    int _3756 = _3743 & 3;\n    float _3760;\n    if (_3756 == 0)\n    {\n        _3760 = _3753.x;\n    }\n    else\n    {\n        float _3768;\n        if (_3756 == 1)\n        {\n            _3768 = _3753.y;\n        }\n        else\n        {\n            float _3776;\n            if (_3756 == 2)\n            {\n                _3776 = _3753.z;\n            }\n            else\n            {\n                _3776 = _3753.w;\n            }\n            _3768 = _3776;\n        }\n        _3760 = _3768;\n    }\n    if (_3760 < 0.5)\n    {\n        return -1;\n    }\n    int _3795 = int(_3760 + 0.5);\n    int _3799 = (_3795 >> 14) & 15;\n    int _3801 = 32 >> _3799;\n    n = _3801;\n    float _3804 = float(_3801);\n    page = ivec2(clamp(floor(_3713 * _3804), vec2(0.0), vec2(float(_3801 - 1))));\n    int _3816 = (_3795 & 16383) - 1;\n    int _3821 = int(fa_shadows[44].w + 0.5);\n    float _3832 = ((2.0 * face.z) * q.z) / (_3804 * 128.0);\n    float _3837;\n    if (biases.y > 0.0)\n    {\n        _3837 = biases.y;\n    }\n    else\n    {\n        _3837 = 1.5 * _3832;\n    }\n    vec3 _3851 = q + (dq * _3837);\n    float _3859 = _3851.z;\n    int _3879 = _3816 / _3821;\n    vec2 _3889 = vec2(float(_3816 - (_3879 * _3821)), float(_3879)) * 136.0;\n    uv = ((_3889 + vec2(4.0)) + clamp(((((_3851.xy / vec2((2.0 * face.z) * max(_3859, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3889 + vec2(0.5)) / fa_shadows[46].xy, (_3889 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3919;\n    if (biases.x > 0.0)\n    {\n        _3919 = biases.x;\n    }\n    else\n    {\n        _3919 = 1.5 * _3832;\n    }\n    z = vec4(_3859 - (_3919 * (1.0 + (0.5 * biases.z))), _3832, (_3832 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3795 >> 18);\n    return _3799;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2900 = fa_shadow_depth(param, param_1);\n    float _2904;\n    if (conv.x < 0.5)\n    {\n        _2904 = _2900;\n    }\n    else\n    {\n        _2904 = (conv.y * conv.z) / (conv.z - (_2900 * (conv.z - conv.y)));\n    }\n    return _2904;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2802;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2802 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2802 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2802, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2950 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2956 = vec2(cos(_2950), sin(_2950));\n    vec2 dir = _2956;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2965;\n        if (k < 0.0)\n        {\n            _2965 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2965 = k;\n        }\n        float _2988 = clamp((_2965 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _3006 = sqrt((float(i) + 0.5) * 0.0625) * _2988;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _3006));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _3020 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_3020 < (zr - (_3006 * plane)))\n            {\n                sum += _3020;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _3048 = sum / cnt;\n        float _3058;\n        if (k < 0.0)\n        {\n            _3058 = (-k) / max(_3048, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _3058 = k;\n        }\n        fa_shadow_want = ((max(zr - _3048, 0.0) * unit) * _3058) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2956;\n    }\n    float lit = 0.0;\n    int _3092 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3092; i_1++)\n    {\n        float _3111 = sqrt((float(i_1) + 0.5) / float(_3092)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _3111));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_3111 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3092);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3953 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3960;\n    if (!_3953)\n    {\n        _3960 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3960 = _3953;\n    }\n    if (_3960)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3973 = fa_light_texel(param);\n    float _3974 = _3973.x;\n    if (_3974 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3983 = int(_3974 + 0.5);\n    int param_1 = _3983;\n    vec4 _3987 = fa_light_texel(param_1);\n    int param_2 = _3983 + 1;\n    vec4 _3992 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3995 = _3987.y;\n    if (_3995 > 0.0)\n    {\n        float _4012 = 1.0 - smoothstep(0.75 * _3995, _3995, length(world - fa_shadows[27].xyz));\n        fade = _4012;\n        if (_4012 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _4020 = _3987.x;\n    bool _4021 = _4020 > 2.5;\n    int face = 0;\n    bool _4025 = _4020 > 3.5;\n    bool _4037;\n    if (!_4025)\n    {\n        bool _4030 = !_4021;\n        bool _4036;\n        if (_4030)\n        {\n            _4036 = _4020 > 1.5;\n        }\n        else\n        {\n            _4036 = _4030;\n        }\n        _4037 = _4036;\n    }\n    else\n    {\n        _4037 = _4025;\n    }\n    if (_4037)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4051 = clamp(dot(n, l), 0.0, 1.0);\n    float _4057 = sqrt(1.0 - (_4051 * _4051));\n    int _4062 = int(_3987.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_4021)\n    {\n        int param_4 = _3983 + 2;\n        vec4 _4081 = fa_light_texel(param_4);\n        int param_5 = (_3983 + 3) + face;\n        vec4 _4088 = fa_light_texel(param_5);\n        if (_4088.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _4099 = world - lpos;\n        vec3 axis;\n        if (_4025)\n        {\n            int param_6 = face;\n            vec3 param_7 = _4099;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4057;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3983 + 4;\n            vec3 _4129 = fa_light_texel(param_12).xyz;\n            int param_13 = _3983 + 5;\n            vec3 _4135 = fa_light_texel(param_13).xyz;\n            int param_14 = _3983 + 6;\n            vec3 _4141 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_4099, _4129), dot(_4099, _4135), dot(_4099, _4141));\n            vec3 _4161 = vec3(dot(n, _4129), dot(n, _4135), dot(n, _4141));\n            axis = _4161;\n            dq = _4161 * _4057;\n        }\n        planes = _4081.xy;\n        bool _4171 = q.z < _4081.x;\n        bool _4180;\n        if (!_4171)\n        {\n            _4180 = q.z > planes.y;\n        }\n        else\n        {\n            _4180 = _4171;\n        }\n        bool _4193;\n        if (!_4180)\n        {\n            _4193 = abs(q.x) > (_4081.w * q.z);\n        }\n        else\n        {\n            _4193 = _4180;\n        }\n        bool _4206;\n        if (!_4193)\n        {\n            _4206 = abs(q.y) > (_4081.w * q.z);\n        }\n        else\n        {\n            _4206 = _4193;\n        }\n        if (_4206)\n        {\n            return 1.0;\n        }\n        float _4213 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3992.xy, min(sqrt(1.0 - (_4213 * _4213)) / max(abs(dot(n, _4099)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_4088.xy, _4081.w, 0.0);\n        int _4286 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_4081.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3992.z)), int(_4088.z + 0.5), 5);\n        own = _4286;\n        bool _4291 = (_4062 == 2) && (_4286 < 5);\n        wide = _4291;\n        tries = _4291 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4300 = (_3983 + 2) + (face * 6);\n        int param_15 = _4300;\n        int param_16 = _4300 + 1;\n        int param_17 = _4300 + 3;\n        vec4 _4314 = fa_light_texel(param_17);\n        int param_18 = _4300 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4300 + 5;\n        vec4 _4323 = fa_light_texel(param_19);\n        float _4335 = _4323.x * max(dot(_4314, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4352 = clamp(dot(n, _4314.xyz), -1.0, 1.0);\n        float _4371 = min(sqrt(1.0 - (_4352 * _4352)) / max(abs(dot(n, world - lpos)) / max(dot(_4314, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4374 = _3992.y;\n        float _4376;\n        if (_4374 > 0.0)\n        {\n            _4376 = _4374;\n        }\n        else\n        {\n            _4376 = 1.5 * _4335;\n        }\n        vec4 _4396 = vec4(world + (n * (_4376 * _4057)), 1.0);\n        float _4400 = dot(_4314, _4396);\n        if (_4400 < _4323.y)\n        {\n            return 1.0;\n        }\n        vec2 _4417 = vec2(dot(fa_light_texel(param_15), _4396), dot(fa_light_texel(param_16), _4396)) / vec2(_4400);\n        uv = _4417;\n        bool _4422 = _4417.x < rect.x;\n        bool _4431;\n        if (!_4422)\n        {\n            _4431 = uv.x > rect.z;\n        }\n        else\n        {\n            _4431 = _4422;\n        }\n        bool _4440;\n        if (!_4431)\n        {\n            _4440 = uv.y < rect.y;\n        }\n        else\n        {\n            _4440 = _4431;\n        }\n        bool _4449;\n        if (!_4440)\n        {\n            _4449 = uv.y > rect.w;\n        }\n        else\n        {\n            _4449 = _4440;\n        }\n        if (_4449)\n        {\n            return 1.0;\n        }\n        float _4455 = _3992.x;\n        float _4457;\n        if (_4455 > 0.0)\n        {\n            _4457 = _4455;\n        }\n        else\n        {\n            _4457 = 1.5 * _4335;\n        }\n        z = vec4(_4400 - (_4457 * (1.0 + (0.5 * _4371))), _4335, (_4335 * min(_4371, 3.0)) * 0.5, 0.0);\n        planes = _4323.yz;\n    }\n    float s = -1.0;\n    int _4497;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4529;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_4021)\n        {\n            if (wide)\n            {\n                _4497 = min((own + 2), 5);\n            }\n            else\n            {\n                _4497 = own;\n            }\n            int param_20 = _4497;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4518 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4518;\n            if (_4518 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4529 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4529 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _4062;\n        float param_37 = _3987.w;\n        float param_38 = _4529;\n        float _4572 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4572 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4572;\n        if (_4021)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4592;\n    if (s < 0.0)\n    {\n        _4592 = 1.0;\n    }\n    else\n    {\n        _4592 = mix(1.0, s, fade);\n    }\n    return _4592;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5530 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5536;\n    if (_5530)\n    {\n        _5536 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5536 = _5530;\n    }\n    bool _5542;\n    if (_5536)\n    {\n        _5542 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5542 = _5536;\n    }\n    if (_5542)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5554 = fa_light_texel(param);\n        float _5555 = _5554.z;\n        if (_5555 > 0.5)\n        {\n            traced = true;\n            float _5568 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5573 = fa_rt_slope;\n            float _5574 = ((0.00200000009499490261077880859375 * _5568) + 0.00999999977648258209228515625) + _5573;\n            vec4 _5580 = vec4(world, 1.0);\n            float _5585 = dot(fa_mesh_fs_params[28], _5580);\n            if (_5585 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5602 = vec2(dot(fa_mesh_fs_params[26], _5580), dot(fa_mesh_fs_params[27], _5580)) / vec2(_5585);\n                float _5607 = (_5602.x * 0.5) + 0.5;\n                float _5611;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5611 = (_5602.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5611 = 0.5 - (_5602.y * 0.5);\n                }\n                bool _5627 = _5607 >= 0.0;\n                bool _5633;\n                if (_5627)\n                {\n                    _5633 = _5607 < 1.0;\n                }\n                else\n                {\n                    _5633 = _5627;\n                }\n                bool _5639;\n                if (_5633)\n                {\n                    _5639 = _5611 >= 0.0;\n                }\n                else\n                {\n                    _5639 = _5633;\n                }\n                bool _5645;\n                if (_5639)\n                {\n                    _5645 = _5611 < 1.0;\n                }\n                else\n                {\n                    _5645 = _5639;\n                }\n                if (_5645)\n                {\n                    ivec2 _5652 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5663 = clamp(ivec2(vec2(_5607, _5611) * fa_mesh_fs_params[24].zw), ivec2(0), _5652 - ivec2(1));\n                    bool _5666 = _5555 < 1.5;\n                    float _5667;\n                    if (_5666)\n                    {\n                        _5667 = 1.0;\n                    }\n                    else\n                    {\n                        _5667 = (_5555 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5681 = texelFetch(fa_screen_tex_fa_shadow_smp, _5663, 0);\n                    bool _5684 = _5681.w > 0.5;\n                    bool _5694;\n                    if (_5684)\n                    {\n                        _5694 = abs(_5568 - _5681.x) <= _5574;\n                    }\n                    else\n                    {\n                        _5694 = _5684;\n                    }\n                    if (_5694)\n                    {\n                        best = mod(floor(_5681.z / _5667), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5663;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5663 + ivec2(-1);\n                        ivec2 param_2 = _5652;\n                        float param_3 = _5568;\n                        float param_4 = _5574;\n                        float param_5 = _5667;\n                        float param_6 = best;\n                        float _5719 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5719;\n                        ivec2 param_7 = _5663 + ivec2(0, -1);\n                        ivec2 param_8 = _5652;\n                        float param_9 = _5568;\n                        float param_10 = _5574;\n                        float param_11 = _5667;\n                        float param_12 = _5719;\n                        float _5734 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5734;\n                        ivec2 param_13 = _5663 + ivec2(1, -1);\n                        ivec2 param_14 = _5652;\n                        float param_15 = _5568;\n                        float param_16 = _5574;\n                        float param_17 = _5667;\n                        float param_18 = _5734;\n                        float _5749 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5749;\n                        ivec2 param_19 = _5663 + ivec2(-1, 0);\n                        ivec2 param_20 = _5652;\n                        float param_21 = _5568;\n                        float param_22 = _5574;\n                        float param_23 = _5667;\n                        float param_24 = _5749;\n                        float _5764 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5764;\n                        ivec2 param_25 = _5663 + ivec2(1, 0);\n                        ivec2 param_26 = _5652;\n                        float param_27 = _5568;\n                        float param_28 = _5574;\n                        float param_29 = _5667;\n                        float param_30 = _5764;\n                        float _5779 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5779;\n                        ivec2 param_31 = _5663 + ivec2(-1, 1);\n                        ivec2 param_32 = _5652;\n                        float param_33 = _5568;\n                        float param_34 = _5574;\n                        float param_35 = _5667;\n                        float param_36 = _5779;\n                        float _5794 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5794;\n                        ivec2 param_37 = _5663 + ivec2(0, 1);\n                        ivec2 param_38 = _5652;\n                        float param_39 = _5568;\n                        float param_40 = _5574;\n                        float param_41 = _5667;\n                        float param_42 = _5794;\n                        float _5809 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5809;\n                        ivec2 param_43 = _5663 + ivec2(1);\n                        ivec2 param_44 = _5652;\n                        float param_45 = _5568;\n                        float param_46 = _5574;\n                        float param_47 = _5667;\n                        float param_48 = _5809;\n                        float _5824 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5824;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5843 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5652.x, 0), 0);\n                        float _5847;\n                        if (_5666)\n                        {\n                            _5847 = _5843.y;\n                        }\n                        else\n                        {\n                            float _5855;\n                            if (_5555 < 2.5)\n                            {\n                                _5855 = _5843.z;\n                            }\n                            else\n                            {\n                                _5855 = _5843.w;\n                            }\n                            _5847 = _5855;\n                        }\n                        if (_5847 < 16777214.0)\n                        {\n                            float param_49 = _5847;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5874 = !traced;\n    bool _5881;\n    if (!_5874)\n    {\n        _5881 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5881 = _5874;\n    }\n    if (_5881)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5894 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5894;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2841;\n    if (i == 0)\n    {\n        _2841 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2859;\n        if (i == 1)\n        {\n            _2859 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2867;\n            if (i == 2)\n            {\n                _2867 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2867 = fa_shadows[24].w;\n            }\n            _2859 = _2867;\n        }\n        _2841 = _2859;\n    }\n    return _2841;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _3157 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _3162 = clamp(dot(n, l), 0.0, 1.0);\n    float _3168 = sqrt(1.0 - (_3162 * _3162));\n    float _3176 = min(_3168 / max(_3162, 0.20000000298023223876953125), 4.0);\n    float _3181;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3181 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3181 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _3206 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_3181 * _3168)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _3206.xy;\n    z = vec4(0.0);\n    float _3214 = _3206.x;\n    bool _3217 = _3214 < rect.x;\n    bool _3226;\n    if (!_3217)\n    {\n        _3226 = _3214 > rect.z;\n    }\n    else\n    {\n        _3226 = _3217;\n    }\n    bool _3235;\n    if (!_3226)\n    {\n        _3235 = _3206.y < rect.y;\n    }\n    else\n    {\n        _3235 = _3226;\n    }\n    bool _3244;\n    if (!_3235)\n    {\n        _3244 = _3206.y > rect.w;\n    }\n    else\n    {\n        _3244 = _3235;\n    }\n    bool _3251;\n    if (!_3244)\n    {\n        _3251 = _3206.z > 1.0;\n    }\n    else\n    {\n        _3251 = _3244;\n    }\n    if (_3251)\n    {\n        return false;\n    }\n    float _3260;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3260 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3260 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_3206.z - ((_3260 * (1.0 + (0.5 * _3176))) / _3157), fa_shadows[ci * 1 + 20].x, _3157, ((fa_shadows[ci * 1 + 20].x * min(_3176, 3.0)) * 0.5) / _3157);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3310 = fa_vsm_texel(param);\n    int _3313 = entry & 3;\n    float _3316;\n    if (_3313 == 0)\n    {\n        _3316 = _3310.x;\n    }\n    else\n    {\n        float _3324;\n        if (_3313 == 1)\n        {\n            _3324 = _3310.y;\n        }\n        else\n        {\n            float _3332;\n            if (_3313 == 2)\n            {\n                _3332 = _3310.z;\n            }\n            else\n            {\n                _3332 = _3310.w;\n            }\n            _3324 = _3332;\n        }\n        _3316 = _3324;\n    }\n    return _3316;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3359 = 0.125 * exp2(float(level));\n    float _3365 = exp2(float(got - level));\n    float _3388 = _3359 * _3365;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3359)) + vec2(0.5))) / vec2(_3365)) * _3388), _3388, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3407 = 0.125 * exp2(float(level));\n    vec2 _3416 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3407));\n    float _3418 = _3416.x;\n    bool _3419 = _3418 < 0.0;\n    bool _3426;\n    if (!_3419)\n    {\n        _3426 = _3416.y < 0.0;\n    }\n    else\n    {\n        _3426 = _3419;\n    }\n    bool _3433;\n    if (!_3426)\n    {\n        _3433 = _3418 >= 64.0;\n    }\n    else\n    {\n        _3433 = _3426;\n    }\n    bool _3440;\n    if (!_3433)\n    {\n        _3440 = _3416.y >= 64.0;\n    }\n    else\n    {\n        _3440 = _3433;\n    }\n    if (_3440)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3456 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3416)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3456.y * 64) + _3456.x;\n    float _3468 = fa_vsm_entry(param, param_1);\n    if (_3468 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3480 = (int(_3468 + 0.5) >> 14) & 15;\n    if (_3480 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3480;\n        vec2 param_4 = _3416;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3468);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3416 * _3407), _3407, _3468);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3517 = int(found.w + 0.5);\n    int _3525 = (_3517 & 16383) - 1;\n    int _3531 = int(fa_shadows[44].w + 0.5);\n    float _3535 = found.z * 0.0078125;\n    float _3540;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3540 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3540 = found.z * 0.01171875;\n    }\n    float _3553 = _3540 * b.z;\n    int _3579 = _3525 / _3531;\n    vec2 _3590 = vec2(float(_3525 - (_3579 * _3531)), float(_3579)) * 136.0;\n    uv = ((_3590 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3553)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3590 + vec2(0.5)) / fa_shadows[46].xy, (_3590 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3624 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3629;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3629 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3629 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3553)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3629 * (1.0 + (0.5 * b.w))) / _3624), _3535, _3624, ((_3535 * min(b.w, 3.0)) * 0.5) / _3624);\n    fa_vsm_fresh = float(_3517 >> 18);\n    return (_3517 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4612 = int(fa_shadows[25].x + 0.5);\n    if (_4612 < 1)\n    {\n        return 1.0;\n    }\n    bool _4621 = fa_shadows[29].y > 0.5;\n    float _4631 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4634;\n    if (_4621)\n    {\n        _4634 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4612 - 1;\n        _4634 = fa_shadow_split_at(param);\n    }\n    if (_4631 > _4634)\n    {\n        return 1.0;\n    }\n    int _4656 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4621)\n    {\n        int _4673 = int(fa_shadows[45].w + 0.5);\n        float _4688 = log2(max(((fa_shadows[45].x * _4631) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4693 = clamp(int(floor(_4688)), 0, _4673);\n        own = _4693;\n        if (((fa_shadows[25].y > 0.0) && (_4688 > 0.0)) && (_4693 < _4673))\n        {\n            t = clamp((fract(_4688) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4718 = (_4656 == 2) && (own < _4673);\n        wide = _4718;\n        int _4720;\n        if (_4718)\n        {\n            _4720 = min((own + 2), _4673);\n        }\n        else\n        {\n            _4720 = own;\n        }\n        m = _4720;\n        end = _4673 + 1;\n        tries = _4673 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4736 = _4612 > 1;\n        bool _4743;\n        if (_4736)\n        {\n            _4743 = _4631 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4743 = _4736;\n        }\n        if (_4743)\n        {\n            m = 1;\n        }\n        bool _4747 = _4612 > 2;\n        bool _4754;\n        if (_4747)\n        {\n            _4754 = _4631 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4754 = _4747;\n        }\n        if (_4754)\n        {\n            m = 2;\n        }\n        bool _4758 = _4612 > 3;\n        bool _4765;\n        if (_4758)\n        {\n            _4765 = _4631 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4765 = _4758;\n        }\n        if (_4765)\n        {\n            m = 3;\n        }\n        int _4769 = min(_4612, 4);\n        end = _4769;\n        tries = _4769;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4621)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4805 = clamp(dot(n, l), 0.0, 1.0);\n        float _4811 = sqrt(1.0 - (_4805 * _4805));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4811, min(_4811 / max(_4805, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4904;\n    int _4975;\n    float _5003;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4621)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4858 = fa_vsm_page_at(param_1, param_2);\n            float _4860 = _4858.w;\n            bool _4861 = _4860 >= 0.0;\n            has = _4861;\n            none = (_4860 > (-1.5)) && (!_4861);\n            if (_4861)\n            {\n                vec4 param_3 = _4858;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4881 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4881;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4897 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4897;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4904 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4904 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4656;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4904;\n            float _4946 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4946;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4975 = end;\n            }\n            else\n            {\n                _4975 = m + 1;\n            }\n            m = _4975;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4621)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _5003 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _5003 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _5022 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _5003, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4631 - (fa_shadow_split_at(param_29) - _5022)) / _5022, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4621)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4621)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _5071 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4631 - (fa_shadows[24].x - _5071)) / _5071, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _5092;\n        if ((found + 1) < _4612)\n        {\n            _5092 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _5092 = 1.0;\n        }\n        s = mix(s, _5092, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5282 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5288;\n    if (_5282)\n    {\n        _5288 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5288 = _5282;\n    }\n    if (_5288)\n    {\n        float _5302 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5310 = vec4(fa_world_pos, 1.0);\n        float _5316 = dot(fa_mesh_fs_params[28], _5310);\n        if (_5316 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5335 = vec2(dot(fa_mesh_fs_params[26], _5310), dot(fa_mesh_fs_params[27], _5310)) / vec2(_5316);\n            float _5340 = (_5335.x * 0.5) + 0.5;\n            float _5344;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5344 = (_5335.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5344 = 0.5 - (_5335.y * 0.5);\n            }\n            bool _5360 = _5340 >= 0.0;\n            bool _5366;\n            if (_5360)\n            {\n                _5366 = _5340 < 1.0;\n            }\n            else\n            {\n                _5366 = _5360;\n            }\n            bool _5372;\n            if (_5366)\n            {\n                _5372 = _5344 >= 0.0;\n            }\n            else\n            {\n                _5372 = _5366;\n            }\n            bool _5378;\n            if (_5372)\n            {\n                _5378 = _5344 < 1.0;\n            }\n            else\n            {\n                _5378 = _5372;\n            }\n            if (_5378)\n            {\n                ivec2 _5394 = clamp(ivec2(vec2(_5340, _5344) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _5401 = texelFetch(fa_screen_tex_fa_shadow_smp, _5394, 0);\n                bool _5404 = _5401.w > 0.5;\n                bool _5420;\n                if (_5404)\n                {\n                    _5420 = abs(_5302 - _5401.x) <= (((0.00200000009499490261077880859375 * _5302) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5420 = _5404;\n                }\n                if (_5420)\n                {\n                    rt_hit = true;\n                    rt_vis = _5401.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5440 = texelFetch(fa_screen_tex_fa_shadow_smp, _5394 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5441 = _5440.x;\n                        if (_5441 < 16777214.0)\n                        {\n                            float param = _5441;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5454 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5454)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5467 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5467;\n    }\n    if (rt_hit)\n    {\n        float _5472;\n        if (_5454)\n        {\n            _5472 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5472 = rt_vis;\n        }\n        return _5472;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7329 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7336;\n    if (!_7329)\n    {\n        _7336 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7336 = _7329;\n    }\n    if (_7336)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7349 = fa_light_texel(param);\n    float _7350 = _7349.y;\n    float len = _7350;\n    if (_7350 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7360 = fa_mesh_fs_params[71].x > 0.0;\n    bool _7368;\n    if (_7360)\n    {\n        _7368 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _7368 = _7360;\n    }\n    vec4 _7369;\n    if (_7368)\n    {\n        _7369 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _7369 = fa_mesh_fs_params[0];\n    }\n    float _7380 = length(world - _7369.xyz);\n    float _7389 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7380);\n    if (_7389 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7395 = len;\n    float _7398 = min(_7395, 0.89999997615814208984375 * dist);\n    len = _7398;\n    float _7403 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7380);\n    float _7408 = _7403 + (0.5 * _7398);\n    vec3 _7414 = world + (gn * _7403);\n    float _7416 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7477;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7431 = (float(k) + _7416) * 0.083333335816860198974609375;\n        vec3 _7439 = _7414 + (l * (_7431 * len));\n        vec4 _7445 = vec4(_7439, 1.0);\n        float _7450 = dot(fa_mesh_fs_params[28], _7445);\n        if (_7450 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7468 = vec2(dot(fa_mesh_fs_params[26], _7445), dot(fa_mesh_fs_params[27], _7445)) / vec2(_7450);\n        float _7472 = _7468.x * 0.5;\n        float _7473 = _7472 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7477 = (_7468.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7477 = 0.5 - (_7468.y * 0.5);\n        }\n        bool _7493 = _7473 < 0.0;\n        bool _7500;\n        if (!_7493)\n        {\n            _7500 = _7473 >= 1.0;\n        }\n        else\n        {\n            _7500 = _7493;\n        }\n        bool _7507;\n        if (!_7500)\n        {\n            _7507 = _7477 < 0.0;\n        }\n        else\n        {\n            _7507 = _7500;\n        }\n        bool _7514;\n        if (!_7507)\n        {\n            _7514 = _7477 >= 1.0;\n        }\n        else\n        {\n            _7514 = _7507;\n        }\n        if (_7514)\n        {\n            break;\n        }\n        vec4 _7538 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7473, _7477) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7538.w < 0.5)\n        {\n            continue;\n        }\n        float _7556 = (dot(fa_mesh_fs_params[29].xyz, _7439) + fa_mesh_fs_params[29].w) - _7538.x;\n        if ((_7556 > _7403) && (_7556 < _7408))\n        {\n            occ = max(occ, (1.0 - (_7431 * _7431)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7473, 0.5 - _7472), min(_7477, 1.0 - _7477))));\n        }\n    }\n    return 1.0 - (occ * _7389);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7726 = fa_baked_keep(param);\n    if (_7726 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7752 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _13089 = _7752.color;\n    float _13090 = _7752.attenuation;\n    float _13091 = _7752.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _7756 = shadow_always || fa_light_is_area;\n    bool _7763;\n    if (!_7756)\n    {\n        _7763 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _7763 = _7756;\n    }\n    bool _7772;\n    if (!_7763)\n    {\n        _7772 = dot(seen, _7752.direction) > 0.0;\n    }\n    else\n    {\n        _7772 = _7763;\n    }\n    bool _7781;\n    if (!_7772)\n    {\n        _7781 = dot(coat, _7752.direction) > 0.0;\n    }\n    else\n    {\n        _7781 = _7772;\n    }\n    bool _7788;\n    if (_7781)\n    {\n        _7788 = _7752.type == 0;\n    }\n    else\n    {\n        _7788 = _7781;\n    }\n    if (_7788 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7752.direction;\n        float _7799 = fa_shadow_factor(param_5, param_6);\n        _13091 = _7799;\n        _13089 = (_13089 * _7799) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7816;\n        if (_7781)\n        {\n            _7816 = _7752.type != 0;\n        }\n        else\n        {\n            _7816 = _7781;\n        }\n        bool _7822;\n        if (_7816)\n        {\n            _7822 = _13090 > 0.0;\n        }\n        else\n        {\n            _7822 = _7816;\n        }\n        if (_7822)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7752.direction;\n            float _7841 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _13091 = _7841;\n            _13089 = (_13089 * _7841) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7860;\n    if (_7781)\n    {\n        _7860 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _7860 = _7781;\n    }\n    bool _7866;\n    if (_7860)\n    {\n        _7866 = _13090 > 0.0;\n    }\n    else\n    {\n        _7866 = _7860;\n    }\n    if (_7866)\n    {\n        float _7873;\n        if (_7752.type == 0)\n        {\n            _7873 = 1000000000.0;\n        }\n        else\n        {\n            _7873 = _7752._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7752.direction;\n        float param_18 = _7873;\n        float _7891 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _13091 *= _7891;\n        _13089 *= _7891;\n    }\n    float _7904 = _13090;\n    float _7905 = _7904 * _7726;\n    _13090 = _7905;\n    vec3 _7909 = _13089;\n    vec3 _7910 = _7909 * _7726;\n    _13089 = _7910;\n    return LightSample(_7752.direction, _7910, _7905, _13091, _7752._distance, _7752.type);\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _7921 = n < 0;\n    bool _7928;\n    if (!_7921)\n    {\n        _7928 = n >= fa_light_count();\n    }\n    else\n    {\n        _7928 = _7921;\n    }\n    if (_7928)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    vec3 param_2 = i.world_pos;\n    vec3 param_3 = i.world_normal;\n    vec3 param_4 = i.world_normal;\n    vec3 param_5 = i.world_normal;\n    bool param_6 = true;\n    LightSample _7950 = fa_light_shadowed(param_1, param_2, param_3, param_4, param_5, param_6);\n    return _7950;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6566 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6574 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6577 = int(_6566);\n    int _6580 = int(_6574);\n    float _6590 = _6574 - float(_6580);\n    int _6645 = (_6577 * 9) + _6580;\n    int _6665 = ((_6577 + 1) * 9) + _6580;\n    return mix(mix(_6641[_6645], _6641[_6645 + 1], _6590), mix(_6641[_6665], _6641[_6665 + 1], _6590), _6566 - float(_6577));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _12920 = false;\n    float _12921 = 1.0;\n    float _12922 = 1.0;\n    float _12923 = 1.0;\n    float _12924 = 0.0;\n    float _12925 = 0.0;\n    float _12926 = 0.0;\n    float _12927 = 0.0;\n    float _12929 = 1.0;\n    bool _12930 = false;\n    vec3 _12931 = vec3(0.0);\n    float _12932 = 1.0;\n    float _12933 = 1.0;\n    float _12934 = 1.0;\n    float _12935 = 0.0;\n    float _12936 = 0.0;\n    vec3 _12937 = vec3(1.0, 0.0, 0.0);\n    vec3 _12938 = vec3(0.0, 0.0, 1.0);\n    float _12939 = 1.0;\n    float _12940 = 1.0;\n    bool _12941 = false;\n    float _12942 = 0.0;\n    vec3 _12943 = vec3(1.0, 0.0, 0.0);\n    float _12944 = 0.0;\n    float _12945 = 0.0;\n    vec3 _12946 = vec3(1.0);\n    float _12947 = 0.0;\n    float _6724 = clamp(s.specular, 0.0, 1.0);\n    float _6728 = clamp(s.ior, 1.0, 3.0);\n    bool _6733 = (_6724 != 1.0) || (_6728 != 1.5);\n    bool _6741;\n    if (!_6733)\n    {\n        _6741 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6741 = _6733;\n    }\n    if (_6741)\n    {\n        float _6749 = (_6728 - 1.0) / (_6728 + 1.0);\n        f0 = mix(min(vec3(_6749 * _6749) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6724, s.albedo, vec3(metallic));\n        _12921 = mix(_6724, 1.0, metallic);\n        _12920 = true;\n    }\n    float _6776 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6776 > 0.0)\n    {\n        float _6784 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _12924 = _6776;\n        _12925 = _6784;\n        float _6791 = _6784 * _6784;\n        _12926 = _6791;\n        _12927 = _6791 * _6791;\n        float _6803 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _12929 = _6803;\n        _12922 = 1.0 - (_6776 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6803, 0.0, 1.0), 5.0))));\n        _12920 = true;\n    }\n    vec3 _6822 = max(s.sheen_color, vec3(0.0));\n    float _6831 = max(_6822.x, max(_6822.y, _6822.z));\n    if (_6831 > 0.0)\n    {\n        float _6839 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _12930 = true;\n        _12931 = _6822;\n        _12932 = _6839;\n        _12933 = _6839 * _6839;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6839;\n        float _6856 = fa_sheen_albedo(param, param_1);\n        _12935 = _6856;\n        _12934 = 1.0 - min(_6831 * _6856, 1.0);\n        _12920 = true;\n    }\n    _12923 = _12922 * _12934;\n    float _6875 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6875 != 0.0)\n    {\n        vec3 _6890 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6890;\n        if (dot(_6890, _6890) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6902 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6902.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6902.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6902.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6906 = t;\n        vec3 _6907 = normalize(_6906);\n        t = _6907;\n        vec3 _6932 = normalize((_6907 * cos(s.anisotropy_rotation)) + ((cross(n, _6907) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _12937 = _6932;\n        _12938 = cross(n, _6932);\n        float _6942 = roughness * roughness;\n        float _6948 = mix(_6942, 1.0, _6875 * _6875);\n        bool _6950 = _6875 > 0.0;\n        _12939 = _6950 ? _6948 : _6942;\n        _12940 = _6950 ? _6942 : _6948;\n        _12936 = _6875;\n        _12920 = true;\n    }\n    float _6967 = clamp(s.hair, 0.0, 1.0);\n    if (_6967 > 0.0)\n    {\n        vec3 _6982 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6982;\n        if (dot(_6982, _6982) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6993 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6993.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6993.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6993.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6997 = t_1;\n        vec3 _6998 = normalize(_6997);\n        t_1 = _6998;\n        vec3 _7007 = cross(n, _6998) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _12943 = normalize((t_1 * s.hair_flow.x) + (_7007 * s.hair_flow.y));\n        }\n        else\n        {\n            _12943 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7007 * sin(s.anisotropy_rotation)));\n        }\n        _12941 = true;\n        _12942 = _6967;\n        _12944 = clamp(s.hair_shift, -1.0, 1.0);\n        _12945 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _12946 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _12947 = clamp(s.hair_wrap, 0.0, 1.0) * _6967;\n        _12920 = true;\n    }\n    return FaLayers(_12920, _12921, _12922, _12923, _12924, _12925, _12926, _12927, i.world_normal, _12929, _12930, _12931, _12932, _12933, _12934, _12935, _12936, _12937, _12938, _12939, _12940, _12941, _12942, _12943, _12944, _12945, _12946, _12947);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6530 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6533 = _6530.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6533 * _6533, exp2((-9.27999973297119140625) * ndv)) * _6533) + _6530.y)) + _6530.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6111 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6118 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6125 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6131 = dot(bx.xyz, d);\n    float _6135 = dot(by.xyz, d);\n    float _6139 = dot(bz.xyz, d);\n    float _6145;\n    if (_6131 > 9.9999999747524270787835121154785e-07)\n    {\n        _6145 = (1.0 - _6111) / _6131;\n    }\n    else\n    {\n        float _6159;\n        if (_6131 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6159 = ((-1.0) - _6111) / _6131;\n        }\n        else\n        {\n            _6159 = 1000000015047466219876688855040.0;\n        }\n        _6145 = _6159;\n    }\n    float tx = _6145;\n    float _6176;\n    if (_6135 > 9.9999999747524270787835121154785e-07)\n    {\n        _6176 = (1.0 - _6118) / _6135;\n    }\n    else\n    {\n        float _6189;\n        if (_6135 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6189 = ((-1.0) - _6118) / _6135;\n        }\n        else\n        {\n            _6189 = 1000000015047466219876688855040.0;\n        }\n        _6176 = _6189;\n    }\n    float ty = _6176;\n    float _6205;\n    if (_6139 > 9.9999999747524270787835121154785e-07)\n    {\n        _6205 = (1.0 - _6125) / _6139;\n    }\n    else\n    {\n        float _6218;\n        if (_6139 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6218 = ((-1.0) - _6125) / _6139;\n        }\n        else\n        {\n            _6218 = 1000000015047466219876688855040.0;\n        }\n        _6205 = _6218;\n    }\n    float _6230 = tx;\n    float _6233 = (_6230 > 0.0) ? _6230 : 1000000015047466219876688855040.0;\n    tx = _6233;\n    float _6234 = ty;\n    float _6237 = (_6234 > 0.0) ? _6234 : 1000000015047466219876688855040.0;\n    ty = _6237;\n    float _6247 = min(_6233, min(_6237, (_6205 > 0.0) ? _6205 : 1000000015047466219876688855040.0));\n    if (_6247 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6263 = (fa_world_pos + (d * _6247)) - posw.xyz;\n    vec3 _6268;\n    if (dot(_6263, _6263) > 1.0000000133514319600180897396058e-10)\n    {\n        _6268 = normalize(_6263);\n    }\n    else\n    {\n        _6268 = d;\n    }\n    return _6268;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5977;\n    if (lv == 0)\n    {\n        _5977 = 0.0;\n    }\n    else\n    {\n        _5977 = res + 2.0;\n    }\n    float _5987;\n    if (lv == 0)\n    {\n        _5987 = 0.0;\n    }\n    else\n    {\n        _5987 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5977, _5987)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _6033;\n    if (res > 64.5)\n    {\n        _6033 = 5.0;\n    }\n    else\n    {\n        _6033 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6048 = clamp(rough, 0.0, 1.0) * (_6033 - 1.0);\n    int _6055 = int(min(floor(_6048), _6033 - 2.0));\n    float _6060 = _6048 - float(_6055);\n    vec3 param = d;\n    vec2 _6064 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6055;\n    vec2 param_4 = _6064;\n    vec3 _6074 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6060 < 0.00200000009499490261077880859375)\n    {\n        return _6074;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6055 + 1;\n    vec2 param_8 = _6064;\n    return mix(_6074, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_6060));\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6294 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6298 = _6294 > 0.0005000000237487256526947021484375;\n    bool _6304;\n    if (_6298)\n    {\n        _6304 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6304 = _6298;\n    }\n    if (_6304)\n    {\n        float _6310 = rough * rough;\n        float _6339 = 0.60000002384185791015625 * _6310;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6310)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6339, 0.0500000007450580596923828125 + _6339, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6310 * 0.60000002384185791015625)) * _6294;\n    }\n    vec4 _6404;\n    vec4 _6425;\n    vec4 _6439;\n    vec4 _6453;\n    vec4 _6467;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6294;\n        bool _6394;\n        if (_6298)\n        {\n            _6394 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6394 = _6298;\n        }\n        bool run = _6394;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6404 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6404 = fa_mesh_fs_params[47];\n            }\n            origin = _6404.xy;\n            res = _6404.z;\n            wgt = _6404.w;\n            run = _6404.w > 0.0;\n            if (t == 1)\n            {\n                _6425 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6425 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6439 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6439 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6453 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6453 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6467 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6467 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6425;\n                vec4 param_2 = _6439;\n                vec4 param_3 = _6453;\n                vec4 param_4 = _6467;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _7086 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7086, _7086) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_7086), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7114;\n            if (L.aniso >= 0.0)\n            {\n                _7114 = L.b;\n            }\n            else\n            {\n                _7114 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7114, v), _7114), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7145 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7145.x) + (vec3(L.f90) * _7145.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7215 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7215.x) + _7215.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _7276 = clamp(s.metallic, 0.0, 1.0);\n    float _7280 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _7291 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _7291;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _7276;\n    float param_5 = _7280;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_7276));\n    FaLayers _7308 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _7308;\n    vec3 param_8 = _7291;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _7280;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _8019 = fa_light_unshadowed(param, param_1);\n        float _8027 = dot(_8019.color, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));\n        if (_8027 > bestPower)\n        {\n            bestPower = _8027;\n            best = n;\n        }\n    }\n    vec3 lit = (fa_mesh_fs_params[1].xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _8056 = fa_light(param_2, param_3);\n        float _8064;\n        if (dot(s.normal, _8056.direction) > 0.5)\n        {\n            _8064 = 1.0;\n        }\n        else\n        {\n            _8064 = fa_material[0].x;\n        }\n        lit += ((s.albedo * _8056.color) * _8064);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * fa_material[1].x);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _5136 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _5139;\n            if (_5136 == 0)\n            {\n                _5139 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _5147;\n                if (_5136 == 1)\n                {\n                    _5147 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _5155;\n                    if (_5136 == 2)\n                    {\n                        _5155 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _5163;\n                        if (_5136 == 3)\n                        {\n                            _5163 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _5173 = bvec3(_5136 == 4);\n                            _5163 = vec3(_5173.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _5173.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _5173.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _5155 = _5163;\n                    }\n                    _5147 = _5155;\n                }\n                _5139 = _5147;\n            }\n            paint = mix(_5139, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _5195 = int(fa_shadows[25].x + 0.5);\n    float _5205 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _5208 = _5195 > 0;\n    bool _5217;\n    if (_5208)\n    {\n        int param = _5195 - 1;\n        _5217 = _5205 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5217 = _5208;\n    }\n    if (_5217)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5221 = _5195 > 1;\n        bool _5228;\n        if (_5221)\n        {\n            _5228 = _5205 > fa_shadows[24].x;\n        }\n        else\n        {\n            _5228 = _5221;\n        }\n        if (_5228)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5232 = _5195 > 2;\n        bool _5239;\n        if (_5232)\n        {\n            _5239 = _5205 > fa_shadows[24].y;\n        }\n        else\n        {\n            _5239 = _5232;\n        }\n        if (_5239)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5243 = _5195 > 3;\n        bool _5250;\n        if (_5243)\n        {\n            _5250 = _5205 > fa_shadows[24].z;\n        }\n        else\n        {\n            _5250 = _5243;\n        }\n        if (_5250)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _11377 = int(fa_pv_info.x + 0.5);\n    vec3 _11381;\n    if (_11377 == 0)\n    {\n        _11381 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _11388;\n        if (_11377 == 1)\n        {\n            _11388 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _11398 = bvec3(_11377 == 2);\n            _11388 = vec3(_11398.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _11398.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _11398.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _11381 = _11388;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _11381 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nvec4 fa_fog_slice(vec4 g0, vec4 g1, int k, vec2 s)\n{\n    int _584 = int(g0.w);\n    vec2 _598 = clamp((s * g0.xy) - vec2(0.5), vec2(0.0), g0.xy - vec2(1.0));\n    ivec2 _601 = ivec2(_598);\n    ivec2 _612 = min((_601 + ivec2(1)), (ivec2(g0.xy) - ivec2(1)));\n    vec2 _617 = _598 - vec2(_601);\n    ivec2 _643 = ivec2((k - ((k / _584) * _584)) * int(g0.x), ((k / _584) * int(g0.y)) + int(g1.w));\n    vec4 _674 = vec4(_617.x);\n    return mix(mix(texelFetch(fa_screen_tex_fa_shadow_smp, _643 + _601, 0), texelFetch(fa_screen_tex_fa_shadow_smp, _643 + ivec2(_612.x, _601.y), 0), _674), mix(texelFetch(fa_screen_tex_fa_shadow_smp, _643 + ivec2(_601.x, _612.y), 0), texelFetch(fa_screen_tex_fa_shadow_smp, _643 + _612, 0), _674), vec4(_617.y));\n}\n\nvec4 fa_fog_read(vec4 g0, vec4 g1, vec2 s, float r)\n{\n    float _720 = clamp(r, 0.0, g1.y);\n    float _725;\n    if (_720 < g1.x)\n    {\n        _725 = _720 / g1.x;\n    }\n    else\n    {\n        _725 = 1.0 + (((g0.z - 1.0) * log(_720 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _750 = g0.z - 1.0;\n    int _752 = int(clamp(floor(_725), 0.0, _750));\n    float _756;\n    if (_752 == 0)\n    {\n        _756 = 0.0;\n    }\n    else\n    {\n        _756 = g1.x * exp((g1.z * float(_752 - 1)) / _750);\n    }\n    float _794 = clamp((_720 - _756) / max((g1.x * exp((g1.z * float(_752)) / _750)) - _756, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    vec4 lo = vec4(0.0);\n    if (_752 > 0)\n    {\n        vec4 param = g0;\n        vec4 param_1 = g1;\n        int param_2 = _752 - 1;\n        vec2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    vec4 param_4 = g0;\n    vec4 param_5 = g1;\n    int param_6 = _752;\n    vec2 param_7 = s;\n    vec4 _820 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _823 = _820.w;\n    float _827 = max(_823 - lo.w, 0.0);\n    float _831;\n    if (_827 > 9.9999997473787516355514526367188e-05)\n    {\n        float _835 = -_827;\n        _831 = (1.0 - exp(_835 * _794)) / (1.0 - exp(_835));\n    }\n    else\n    {\n        _831 = _794;\n    }\n    return vec4(mix(lo.xyz, _820.xyz, vec3(_831)), exp(-mix(lo.w, _823, _794)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8548 = ivec2(frag) & ivec2(3);\n    int _8551 = _8548.x;\n    int _8554 = _8548.y;\n    int _8555 = _8554 & 1;\n    int _8568 = _8554 >> 1;\n    return (float((4 * ((2 * ((_8551 & 1) ^ _8555)) + _8555)) + ((2 * ((_8551 >> 1) ^ _8568)) + _8568)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8591 = fa_mesh_fs_params[55].z > 0.5;\n    if (_8591)\n    {\n        vec3 param = c;\n        vec3 _8596 = fa_linear_to_srgb(param);\n        c = _8596;\n    }\n    float _8601 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _8606;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _8616;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _8616 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _8616 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8616, 0.0);\n        _8606 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8606 = 0.5;\n    }\n    c = floor((c * _8601) + vec3(_8606)) / vec3(_8601);\n    if (_8591)\n    {\n        vec3 param_2 = c;\n        vec3 _8646 = fa_srgb_to_linear(param_2);\n        c = _8646;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_fog_behind = vec3(0.0);\n    fa_fog_behind_k = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _12638 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12638 = -_12638;\n    }\n    vec2 param = fa_uv;\n    vec2 _12107 = fa_retro_uv(param);\n    bool _12114 = fa_mesh_fs_params[71].x > 0.0;\n    bool _12122;\n    if (_12114)\n    {\n        _12122 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _12122 = _12114;\n    }\n    vec4 _12123;\n    if (_12122)\n    {\n        _12123 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _12123 = fa_mesh_fs_params[0];\n    }\n    vec3 _12135 = normalize(_12123.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _12638, fa_world_tangent, _12107, fa_vertex_color, _12135, gl_FrontFacing);\n    Surface _12143 = fa_standard_surface(param_2);\n    vec3 _12669 = _12143.albedo;\n    float _12670 = _12143.alpha;\n    vec3 _12671 = _12143.normal;\n    float _12672 = _12143.metallic;\n    float _12673 = _12143.roughness;\n    float _12674 = _12143.occlusion;\n    vec3 _12675 = _12143.emission;\n    float _12676 = _12143.clearcoat;\n    float _12677 = _12143.clearcoat_roughness;\n    vec3 _12678 = _12143.sheen_color;\n    float _12679 = _12143.sheen_roughness;\n    float _12680 = _12143.anisotropy;\n    float _12681 = _12143.anisotropy_rotation;\n    float _12682 = _12143.specular;\n    float _12683 = _12143.ior;\n    vec3 _12684 = _12143.specular_color;\n    float _12685 = _12143.transmission;\n    float _12686 = _12143.thickness;\n    vec3 _12687 = _12143.attenuation_color;\n    float _12688 = _12143.attenuation_distance;\n    float _12689 = _12143.hair;\n    float _12690 = _12143.hair_shift;\n    float _12691 = _12143.hair_secondary_shift;\n    vec3 _12692 = _12143.hair_secondary_color;\n    float _12693 = _12143.hair_wrap;\n    vec2 _12694 = _12143.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _12638, fa_world_tangent, _12107, fa_vertex_color, _12135, gl_FrontFacing);\n    Surface param_4 = _12143;\n    surface(param_3, param_4);\n    _12669 = param_4.albedo;\n    _12670 = param_4.alpha;\n    _12671 = param_4.normal;\n    _12672 = param_4.metallic;\n    _12673 = param_4.roughness;\n    _12674 = param_4.occlusion;\n    _12675 = param_4.emission;\n    _12676 = param_4.clearcoat;\n    _12677 = param_4.clearcoat_roughness;\n    _12678 = param_4.sheen_color;\n    _12679 = param_4.sheen_roughness;\n    _12680 = param_4.anisotropy;\n    _12681 = param_4.anisotropy_rotation;\n    _12682 = param_4.specular;\n    _12683 = param_4.ior;\n    _12684 = param_4.specular_color;\n    _12685 = param_4.transmission;\n    _12686 = param_4.thickness;\n    _12687 = param_4.attenuation_color;\n    _12688 = param_4.attenuation_distance;\n    _12689 = param_4.hair;\n    _12690 = param_4.hair_shift;\n    _12691 = param_4.hair_secondary_shift;\n    _12692 = param_4.hair_secondary_color;\n    _12693 = param_4.hair_wrap;\n    _12694 = param_4.hair_flow;\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        vec3 param_5 = fa_world_pos;\n        Surface param_6 = Surface(_12669, _12670, _12671, _12672, _12673, _12674, _12675, _12676, _12677, _12678, _12679, _12680, _12681, _12682, _12683, _12684, _12685, _12686, _12687, _12688, _12689, _12690, _12691, _12692, _12693, _12694);\n        fa_ground_blend(param_5, param_6);\n        _12669 = param_6.albedo;\n        _12670 = param_6.alpha;\n        _12671 = param_6.normal;\n        _12672 = param_6.metallic;\n        _12673 = param_6.roughness;\n        _12674 = param_6.occlusion;\n        _12675 = param_6.emission;\n        _12676 = param_6.clearcoat;\n        _12677 = param_6.clearcoat_roughness;\n        _12678 = param_6.sheen_color;\n        _12679 = param_6.sheen_roughness;\n        _12680 = param_6.anisotropy;\n        _12681 = param_6.anisotropy_rotation;\n        _12682 = param_6.specular;\n        _12683 = param_6.ior;\n        _12684 = param_6.specular_color;\n        _12685 = param_6.transmission;\n        _12686 = param_6.thickness;\n        _12687 = param_6.attenuation_color;\n        _12688 = param_6.attenuation_distance;\n        _12689 = param_6.hair;\n        _12690 = param_6.hair_shift;\n        _12691 = param_6.hair_secondary_shift;\n        _12692 = param_6.hair_secondary_color;\n        _12693 = param_6.hair_wrap;\n        _12694 = param_6.hair_flow;\n    }\n    vec3 param_7 = fa_world_pos;\n    vec3 param_8 = _12638;\n    vec3 param_9 = _12669;\n    vec3 param_10 = _12671;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _12669 = param_9;\n    _12671 = param_10;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_11 = Surface(_12669, _12670, _12671, _12672, _12673, _12674, _12675, _12676, _12677, _12678, _12679, _12680, _12681, _12682, _12683, _12684, _12685, _12686, _12687, _12688, _12689, _12690, _12691, _12692, _12693, _12694);\n        vec3 param_12 = _12638;\n        fa_apply_weather(param_11, param_12);\n        _12669 = param_11.albedo;\n        _12670 = param_11.alpha;\n        _12671 = param_11.normal;\n        _12672 = param_11.metallic;\n        _12673 = param_11.roughness;\n        _12674 = param_11.occlusion;\n        _12675 = param_11.emission;\n        _12676 = param_11.clearcoat;\n        _12677 = param_11.clearcoat_roughness;\n        _12678 = param_11.sheen_color;\n        _12679 = param_11.sheen_roughness;\n        _12680 = param_11.anisotropy;\n        _12681 = param_11.anisotropy_rotation;\n        _12682 = param_11.specular;\n        _12683 = param_11.ior;\n        _12684 = param_11.specular_color;\n        _12685 = param_11.transmission;\n        _12686 = param_11.thickness;\n        _12687 = param_11.attenuation_color;\n        _12688 = param_11.attenuation_distance;\n        _12689 = param_11.hair;\n        _12690 = param_11.hair_shift;\n        _12691 = param_11.hair_secondary_shift;\n        _12692 = param_11.hair_secondary_color;\n        _12693 = param_11.hair_wrap;\n        _12694 = param_11.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _12669;\n    }\n    else\n    {\n        vec3 _12206 = _12671;\n        vec3 _12207 = normalize(_12206);\n        bool _12213 = fa_mesh_fs_params[54].y > 0.5;\n        bool _12219;\n        if (_12213)\n        {\n            _12219 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _12219 = _12213;\n        }\n        if (_12219)\n        {\n            vec3 param_13 = _12207;\n            vec3 param_14 = _12135;\n            fa_pv_apply(param_13, param_14);\n        }\n        _12671 = _12207;\n        SurfaceInput param_15 = SurfaceInput(fa_world_pos, _12638, fa_world_tangent, _12107, fa_vertex_color, _12135, gl_FrontFacing);\n        Surface param_16 = Surface(_12669, _12670, _12207, _12672, _12673, _12674, _12675, _12676, _12677, _12678, _12679, _12680, _12681, _12682, _12683, _12684, _12685, _12686, _12687, _12688, _12689, _12690, _12691, _12692, _12693, _12694);\n        vec3 _12234 = lighting(param_15, param_16);\n        result = _12234;\n    }\n    vec3 _12238 = result;\n    vec3 _12239 = _12238 + _12675;\n    result = _12239;\n    vec3 param_17 = _12239;\n    vec3 param_18 = fa_world_pos;\n    vec3 _12245 = fa_shadow_debug(param_17, param_18);\n    result = _12245;\n    vec3 param_19 = _12245;\n    result = fa_pv_debug(param_19);\n    bool _12251 = fa_mesh_fs_params[7].w > 0.0;\n    bool _12258;\n    if (!_12251)\n    {\n        _12258 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _12258 = _12251;\n    }\n    if (_12258)\n    {\n        bool _12274;\n        if (_12114)\n        {\n            _12274 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _12274 = _12114;\n        }\n        vec4 _12275;\n        if (_12274)\n        {\n            _12275 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _12275 = fa_mesh_fs_params[0];\n        }\n        vec3 _12285 = fa_world_pos - _12275.xyz;\n        float _12291 = dot(_12285, fa_mesh_fs_params[9].xyz);\n        bool _12295 = fa_mesh_fs_params[9].w > 0.5;\n        float _12296;\n        if (_12295)\n        {\n            _12296 = _12291;\n        }\n        else\n        {\n            _12296 = length(_12285);\n        }\n        float _12308 = _12296 - fa_mesh_fs_params[8].x;\n        if (_12308 > 0.0)\n        {\n            float _12317 = fa_mesh_fs_params[7].w * _12308;\n            float tau = _12317 * _12317;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _12333;\n                if (_12295)\n                {\n                    _12333 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _12291);\n                }\n                else\n                {\n                    bool _12353;\n                    if (_12114)\n                    {\n                        _12353 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _12353 = _12114;\n                    }\n                    vec4 _12354;\n                    if (_12353)\n                    {\n                        _12354 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _12354 = fa_mesh_fs_params[0];\n                    }\n                    _12333 = _12354.y;\n                }\n                float _12373 = mix(_12333, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _12296, 0.0, 1.0));\n                float _12377 = fa_world_pos.y - _12373;\n                float _12382 = _12373 - fa_mesh_fs_params[8].z;\n                float _12387 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _12390 = _12382 <= 0.0;\n                bool _12391 = !_12390;\n                bool _12397;\n                if (_12391)\n                {\n                    _12397 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12397 = _12390;\n                }\n                float _12398;\n                if (_12397)\n                {\n                    _12398 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _12398 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _12382, 80.0));\n                }\n                bool _12425;\n                if (_12391)\n                {\n                    _12425 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12425 = _12390;\n                }\n                float _12426;\n                if (_12425)\n                {\n                    _12426 = fa_mesh_fs_params[8].y * _12382;\n                }\n                else\n                {\n                    _12426 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12382, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _12451 = _12387 <= 0.0;\n                bool _12458;\n                if (!_12451)\n                {\n                    _12458 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12458 = _12451;\n                }\n                float _12459;\n                if (_12458)\n                {\n                    _12459 = fa_mesh_fs_params[8].y * _12387;\n                }\n                else\n                {\n                    _12459 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12387, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _12486;\n                if (abs(_12377) < 0.001000000047497451305389404296875)\n                {\n                    _12486 = _12398;\n                }\n                else\n                {\n                    _12486 = (_12459 - _12426) / _12377;\n                }\n                tau += (_12308 * max(_12486, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_12296 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[72].x > 0.0)\n    {\n        bool _12580;\n        if (_12114)\n        {\n            _12580 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _12580 = _12114;\n        }\n        vec4 _12581;\n        if (_12580)\n        {\n            _12581 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _12581 = fa_mesh_fs_params[0];\n        }\n        vec4 param_20 = fa_mesh_fs_params[72];\n        vec4 param_21 = fa_mesh_fs_params[73];\n        vec2 param_22 = (gl_FragCoord.xy - fa_mesh_fs_params[74].xy) * fa_mesh_fs_params[74].zw;\n        float param_23 = length(fa_world_pos - _12581.xyz);\n        vec4 _12601 = fa_fog_read(param_20, param_21, param_22, param_23);\n        result = (((result - fa_fog_behind) * _12601.w) + (_12601.xyz * clamp(1.0 - fa_fog_behind_k, 0.0, 1.0))) + fa_fog_behind;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_24 = result;\n        vec3 _12624 = fa_retro_depth(param_24);\n        result = _12624;\n    }\n    fa_frag_color = vec4(result, _12670);\n}\n\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1062",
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
            "inst_name": "_2853",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_8070",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 10,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _173 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_173 >> 16) & 255), float((_173 >> 8) & 255), float(_173 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _346;\n    if (h <= (-3))\n    {\n        _346 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _346 = h;\n    }\n    return _346;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _369 = fa_morph_header();\n    if (_369 < 0)\n    {\n        return;\n    }\n    int param = _369;\n    vec4 _378 = fa_pal_texel(param);\n    int _384 = min(int(_378.x), 64);\n    int _388 = int(_378.y);\n    int _393 = max(int(_378.z), 1);\n    int _397 = int(_378.w);\n    int _400 = _397 & 1;\n    int _401 = 1 + _400;\n    int _405 = _401 + ((_397 >> 1) & 1);\n    if (gl_VertexID >= _388)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _445;\n    for (int i = 0; i < _384; i++)\n    {\n        int param_1 = (_369 + 1) + (i >> 1);\n        vec4 _440 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _445 = _440.xy;\n        }\n        else\n        {\n            _445 = _440.zw;\n        }\n        int _463 = ((int(_445.x) * _388) + gl_VertexID) * _405;\n        int param_2 = _463;\n        int param_3 = _393;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _445.y);\n        if (shading)\n        {\n            if (_400 != 0)\n            {\n                int param_4 = _463 + 1;\n                int param_5 = _393;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _445.y);\n            }\n            if ((_397 & 2) != 0)\n            {\n                int param_6 = _463 + _401;\n                int param_7 = _393;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _445.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _522 = tangent;\n    vec3 _524 = _522.xyz + dt;\n    tangent.x = _524.x;\n    tangent.y = _524.y;\n    tangent.z = _524.z;\n    bool _538;\n    if (shading)\n    {\n        _538 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _538 = shading;\n    }\n    if (_538)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_397 & 2) != 0)\n        {\n            vec4 _554 = tangent;\n            vec4 _556 = tangent;\n            vec4 _561 = tangent;\n            vec3 _563 = _561.xyz * inversesqrt(max(dot(_554.xyz, _556.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _563.x;\n            tangent.y = _563.y;\n            tangent.z = _563.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _223 = cross(model[1].xyz, model[2].xyz);\n    float _227 = (dot(model[0].xyz, _223) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_223 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _227, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _227), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _101 = fa_mesh_vs_params[11].x > 0.0;\n    bool _108;\n    if (_101)\n    {\n        _108 = p.w > 0.0;\n    }\n    else\n    {\n        _108 = _101;\n    }\n    if (_108)\n    {\n        vec2 _122 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        vec2 _138 = (floor(((_123.xy / vec2(_126)) * _122) + vec2(0.5)) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _150;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _595 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _757 = _595.world_pos;\n    fa_world_pos = _757;\n    fa_world_normal = _595.world_normal;\n    fa_world_tangent = _595.world_tangent;\n    fa_vertex_color = _595.color;\n    vec4 _622 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_757, 1.0);\n    vec4 clip = _622;\n    vec4 param_6 = _622;\n    vec4 _625 = fa_retro_snap(param_6);\n    clip = _625;\n    vec2 param_7 = _595.uv;\n    vec4 param_8 = _625;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_93",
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
            "inst_name": "_360",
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
            "inst_name": "_1062",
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
            "inst_name": "_2853",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_8070",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _158 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_158 >> 16) & 255), float((_158 >> 8) & 255), float(_158 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _312 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _312) & 65535u);\n    return float((weights[i >> 1] >> _312) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _359 = int(fa_skin[1].x);\n    if (_359 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _376 = uintBitsToFloat(weights[i]);\n            int _389 = base + ((int(joints[i]) + ((_376 < 0.0) ? 256 : 0)) * 3);\n            float _392 = abs(_376);\n            int param = _389;\n            r0 += (fa_pal_texel(param) * _392);\n            int param_1 = _389 + 1;\n            r1 += (fa_pal_texel(param_1) * _392);\n            int param_2 = _389 + 2;\n            r2 += (fa_pal_texel(param_2) * _392);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _359)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _443 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_443 == 0.0)\n            {\n                break;\n            }\n            int _454 = base + (param_6 * 3);\n            total += _443;\n            int param_7 = _454;\n            r0 += (fa_pal_texel(param_7) * _443);\n            int param_8 = _454 + 1;\n            r1 += (fa_pal_texel(param_8) * _443);\n            int param_9 = _454 + 2;\n            r2 += (fa_pal_texel(param_9) * _443);\n        }\n        if ((_359 < 8) && (total > 0.0))\n        {\n            vec4 _492 = vec4(total);\n            r0 /= _492;\n            r1 /= _492;\n            r2 /= _492;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _208 = cross(model[1].xyz, model[2].xyz);\n    float _212 = (dot(model[0].xyz, _208) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_208 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _212, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _212), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _86 = fa_mesh_vs_params[11].x > 0.0;\n    bool _93;\n    if (_86)\n    {\n        _93 = p.w > 0.0;\n    }\n    else\n    {\n        _93 = _86;\n    }\n    if (_93)\n    {\n        vec2 _107 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _108 = p;\n        float _111 = p.w;\n        float _122 = p.w;\n        vec2 _123 = (floor(((_108.xy / vec2(_111)) * _107) + vec2(0.5)) / _107) * _122;\n        p.x = _123.x;\n        p.y = _123.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _135;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _135 = uv * p.w;\n    }\n    else\n    {\n        _135 = uv;\n    }\n    return _135;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _566 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _723 = _566.world_pos;\n    fa_world_pos = _723;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_vertex_color = _566.color;\n    vec4 _593 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_723, 1.0);\n    vec4 clip = _593;\n    vec4 param_6 = _593;\n    vec4 _596 = fa_retro_snap(param_6);\n    clip = _596;\n    vec2 param_7 = _566.uv;\n    vec4 param_8 = _596;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _678 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _678;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1062",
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
            "inst_name": "_2853",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_8070",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
      },
      "fsFrom": "mesh"
    },
    "mesh_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _188 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_188 >> 16) & 255), float((_188 >> 8) & 255), float(_188 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _608;\n    if (h <= (-3))\n    {\n        _608 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _608 = h;\n    }\n    return _608;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _628 = fa_morph_header();\n    if (_628 < 0)\n    {\n        return;\n    }\n    int param = _628;\n    vec4 _637 = fa_pal_texel(param);\n    int _643 = min(int(_637.x), 64);\n    int _647 = int(_637.y);\n    int _652 = max(int(_637.z), 1);\n    int _656 = int(_637.w);\n    int _659 = _656 & 1;\n    int _660 = 1 + _659;\n    int _664 = _660 + ((_656 >> 1) & 1);\n    if (gl_VertexID >= _647)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _704;\n    for (int i = 0; i < _643; i++)\n    {\n        int param_1 = (_628 + 1) + (i >> 1);\n        vec4 _699 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _704 = _699.xy;\n        }\n        else\n        {\n            _704 = _699.zw;\n        }\n        int _722 = ((int(_704.x) * _647) + gl_VertexID) * _664;\n        int param_2 = _722;\n        int param_3 = _652;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _704.y);\n        if (shading)\n        {\n            if (_659 != 0)\n            {\n                int param_4 = _722 + 1;\n                int param_5 = _652;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _704.y);\n            }\n            if ((_656 & 2) != 0)\n            {\n                int param_6 = _722 + _660;\n                int param_7 = _652;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _704.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _781 = tangent;\n    vec3 _783 = _781.xyz + dt;\n    tangent.x = _783.x;\n    tangent.y = _783.y;\n    tangent.z = _783.z;\n    bool _797;\n    if (shading)\n    {\n        _797 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _797 = shading;\n    }\n    if (_797)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_656 & 2) != 0)\n        {\n            vec4 _813 = tangent;\n            vec4 _815 = tangent;\n            vec4 _820 = tangent;\n            vec3 _822 = _820.xyz * inversesqrt(max(dot(_813.xyz, _815.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _822.x;\n            tangent.y = _822.y;\n            tangent.z = _822.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _342 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _342) & 65535u);\n    return float((weights[i >> 1] >> _342) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _389 = int(fa_skin[1].x);\n    if (_389 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _406 = uintBitsToFloat(weights[i]);\n            int _419 = base + ((int(joints[i]) + ((_406 < 0.0) ? 256 : 0)) * 3);\n            float _422 = abs(_406);\n            int param = _419;\n            r0 += (fa_pal_texel(param) * _422);\n            int param_1 = _419 + 1;\n            r1 += (fa_pal_texel(param_1) * _422);\n            int param_2 = _419 + 2;\n            r2 += (fa_pal_texel(param_2) * _422);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _389)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _473 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_473 == 0.0)\n            {\n                break;\n            }\n            int _484 = base + (param_6 * 3);\n            total += _473;\n            int param_7 = _484;\n            r0 += (fa_pal_texel(param_7) * _473);\n            int param_8 = _484 + 1;\n            r1 += (fa_pal_texel(param_8) * _473);\n            int param_9 = _484 + 2;\n            r2 += (fa_pal_texel(param_9) * _473);\n        }\n        if ((_389 < 8) && (total > 0.0))\n        {\n            vec4 _522 = vec4(total);\n            r0 /= _522;\n            r1 /= _522;\n            r2 /= _522;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _238 = cross(model[1].xyz, model[2].xyz);\n    float _242 = (dot(model[0].xyz, _238) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_238 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _242, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _242), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _116 = fa_mesh_vs_params[11].x > 0.0;\n    bool _123;\n    if (_116)\n    {\n        _123 = p.w > 0.0;\n    }\n    else\n    {\n        _123 = _116;\n    }\n    if (_123)\n    {\n        vec2 _137 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _138 = p;\n        float _141 = p.w;\n        float _152 = p.w;\n        vec2 _153 = (floor(((_138.xy / vec2(_141)) * _137) + vec2(0.5)) / _137) * _152;\n        p.x = _153.x;\n        p.y = _153.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _165;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _165 = uv * p.w;\n    }\n    else\n    {\n        _165 = uv;\n    }\n    return _165;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _854 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1029 = _854.world_pos;\n    fa_world_pos = _1029;\n    fa_world_normal = _854.world_normal;\n    fa_world_tangent = _854.world_tangent;\n    fa_vertex_color = _854.color;\n    vec4 _881 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1029, 1.0);\n    vec4 clip = _881;\n    vec4 param_6 = _881;\n    vec4 _884 = fa_retro_snap(param_6);\n    clip = _884;\n    vec2 param_7 = _854.uv;\n    vec4 param_8 = _884;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _909 = int(fa_inst_m0.w);\n    fa_anim_header = _909;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = _909;\n    mat4 _989 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _989;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_376",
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
            "inst_name": "_1062",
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
            "inst_name": "_2853",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_8070",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _615 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_615, 1.0);\n    fa_world_pos = _615;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 _392 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 clip = _392;\n    vec4 param_6 = _392;\n    vec4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _462 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_615 + (fa_prev_model() * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[75];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_fog_behind;\nfloat fa_fog_behind_k;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _661;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _661 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _661 = uv;\n    }\n    return _661;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _202;\n    if (info.x < 0.0)\n    {\n        _202 = (-1.0) - info.x;\n    }\n    else\n    {\n        _202 = info.x;\n    }\n    int _214 = int(_202);\n    int param = _214 + (level >> 1);\n    vec4 _221 = fa_vt_texel(param);\n    vec2 _226;\n    if ((level & 1) == 0)\n    {\n        _226 = _221.xy;\n    }\n    else\n    {\n        _226 = _221.zw;\n    }\n    vec2 _245 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _248 = fract(uv);\n    vec2 _263 = min(floor((_248 * _245) * vec2(0.0078125)), ceil(_245 * vec2(0.0078125)) - vec2(1.0));\n    int _279 = (int(_226.x) + (int(_263.y) * int(_226.y))) + int(_263.x);\n    int param_1 = (_214 + 8) + (_279 >> 2);\n    vec4 _288 = fa_vt_texel(param_1);\n    int _292 = _279 & 3;\n    float _296;\n    if (_292 == 0)\n    {\n        _296 = _288.x;\n    }\n    else\n    {\n        float _304;\n        if (_292 == 1)\n        {\n            _304 = _288.y;\n        }\n        else\n        {\n            float _312;\n            if (_292 == 2)\n            {\n                _312 = _288.z;\n            }\n            else\n            {\n                _312 = _288.w;\n            }\n            _304 = _312;\n        }\n        _296 = _304;\n    }\n    float _326 = max(_296 - 1.0, 0.0);\n    float _331 = floor(_326 * 0.000244140625);\n    float _336 = _326 - (_331 * 4096.0);\n    float _341 = floor(_336 * 0.015625);\n    vec2 _357 = max(floor(info.yz * exp2(-_331)), vec2(1.0));\n    return vec4((((vec2(_336 - (_341 * 64.0), _341) * 136.0) + vec2(4.0)) + clamp((_248 * _357) - (min(floor(_263 * exp2(float(level) - _331)), ceil(_357 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _357 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _414 = dx * info.yz;\n    vec2 _419 = dy * info.yz;\n    float _423 = dot(_414, _414);\n    float _427 = dot(_419, _419);\n    float _449 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _460 = clamp((0.5 * log2(max(max(min(_423, _427), max(_423, _427) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _449);\n    float _463 = floor(_460);\n    weight = _460 - _463;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_463);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_463 + 1.0, _449));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _490 = dx * tap.zw;\n    vec2 _495 = dy * tap.zw;\n    float _503 = max(length(_490), length(_495)) * side;\n    float _507;\n    if (_503 > 4.0)\n    {\n        _507 = 4.0 / _503;\n    }\n    else\n    {\n        _507 = 1.0;\n    }\n    return vec4(_490 * _507, _495 * _507);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _549 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _555 = min(_549, vec2(128.0) - _549);\n    vec3 _570 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _580 = bvec3(min(_555.x, _555.y) < 2.0);\n    return vec4(vec3(_580.x ? vec3(0.0).x : _570.x, _580.y ? vec3(0.0).y : _570.y, _580.z ? vec3(0.0).z : _570.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _637 = fa_linear_to_srgb(param);\n        c = _637;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _645 = fa_srgb_to_linear(param_1);\n            c = _645;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _110;\n    if (i.front_facing)\n    {\n        _110 = i.world_normal;\n    }\n    else\n    {\n        _110 = -i.world_normal;\n    }\n    vec3 _134 = normalize(i.world_tangent.xyz - (_110 * dot(_110, i.world_tangent.xyz)));\n    vec3 _162 = normalize(((_134 * m.x) + ((cross(_110, _134) * i.world_tangent.w) * m.y)) + (_110 * m.z));\n    vec3 _165;\n    if (i.front_facing)\n    {\n        _165 = _162;\n    }\n    else\n    {\n        _165 = -_162;\n    }\n    return _165;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _688 = dFdx(i.uv);\n    vec2 _692 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _688;\n        vec2 param_3 = _692;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _688;\n        vec2 param_9 = _692;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _734 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _688;\n        vec2 param_13 = _692;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _745 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _734.xy, _734.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _745.xy, _745.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _804 = fa_tex_fix(param_21, param_22);\n    vec4 _1964 = base_t;\n    _1964.x = _804.x;\n    _1964.y = _804.y;\n    _1964.z = _804.z;\n    base_t = _1964;\n    vec4 _819 = (_1964 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1896 = i.world_normal;\n    vec2 _1919 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _841 = dFdx(i.uv);\n        vec2 _845 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _841;\n            vec2 param_26 = _845;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _841;\n            vec2 param_32 = _845;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _884 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _841;\n            vec2 param_36 = _845;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _895 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _884.xy, _884.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _895.xy, _895.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _954 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_954 * 2.0) - vec3(1.0);\n        bool _961 = fa_mesh_fs_params[58].w > 0.5;\n        bool _968;\n        if (_961)\n        {\n            _968 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _968 = _961;\n        }\n        if (_968)\n        {\n            _1919 = m.xy;\n        }\n        else\n        {\n            vec3 _977 = m;\n            vec2 _979 = _977.xy * fa_mesh_fs_params[6].x;\n            vec3 _1973 = _977;\n            _1973.x = _979.x;\n            _1973.y = _979.y;\n            m = _1973;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1973;\n            _1896 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _993 = dFdx(i.uv);\n    vec2 _997 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _993;\n        vec2 param_51 = _997;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _993;\n        vec2 param_57 = _997;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1036 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _993;\n        vec2 param_61 = _997;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1047 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1036.xy, _1036.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1047.xy, _1047.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1105 = fa_tex_fix(param_69, param_70);\n    vec4 _1977 = mrt;\n    _1977.x = _1105.x;\n    _1977.y = _1105.y;\n    _1977.z = _1105.z;\n    mrt = _1977;\n    vec2 _1131 = dFdx(i.uv);\n    vec2 _1135 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1131;\n        vec2 param_74 = _1135;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1131;\n        vec2 param_80 = _1135;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1174 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1131;\n        vec2 param_84 = _1135;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1185 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1174.xy, _1174.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1185.xy, _1185.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1245 = fa_tex_fix(param_92, param_93);\n    vec2 _1257 = dFdx(i.uv);\n    vec2 _1261 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1257;\n        vec2 param_97 = _1261;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1257;\n        vec2 param_103 = _1261;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1300 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1257;\n        vec2 param_107 = _1261;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1311 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1300.xy, _1300.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1311.xy, _1311.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1381 = fa_tex_fix(param_115, param_116);\n    float _1901 = fa_mesh_fs_params[20].x;\n    float _1902 = fa_mesh_fs_params[20].y;\n    float _1905 = fa_mesh_fs_params[20].z;\n    float _1904 = fa_mesh_fs_params[21].w;\n    float _1907 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1901 *= _1245.y;\n            _1902 *= _1245.z;\n            _1904 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1905 *= mrt.x;\n            _1907 *= mrt.w;\n        }\n    }\n    return Surface(_819.xyz, _819.w, _1896, clamp(fa_mesh_fs_params[5].x * _1105.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1105.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1245.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1381), _1901, _1902, fa_mesh_fs_params[21].xyz, _1904, _1905, fa_mesh_fs_params[20].w, _1907, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1919);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_fog_behind = vec3(0.0);\n    fa_fog_behind_k = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1767 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1767 = -_1767;\n    }\n    vec2 param = fa_uv;\n    vec2 _1549 = fa_retro_uv(param);\n    bool _1557 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1565;\n    if (_1557)\n    {\n        _1565 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1565 = _1557;\n    }\n    vec4 _1566;\n    if (_1565)\n    {\n        _1566 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1566 = fa_mesh_fs_params[0];\n    }\n    vec3 _1579 = normalize(_1566.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1767, fa_world_tangent, _1549, fa_vertex_color, _1579, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1767, fa_world_tangent, _1549, fa_vertex_color, _1579, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1594 = normalize(param_3.normal);\n    vec3 _1609 = normalize(vec3(dot(fa_pre_r0, _1594), dot(fa_pre_r1, _1594), dot(fa_pre_r2, _1594)));\n    float _1621 = _1609.z;\n    vec2 e = _1609.xy / vec2((abs(_1609.x) + abs(_1609.y)) + abs(_1621));\n    if (_1621 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1664 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1671;\n    if (_1664)\n    {\n        _1671 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1671 = _1664;\n    }\n    if (_1671)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _195 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_195 >> 16) & 255), float((_195 >> 8) & 255), float(_195 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _372;\n    if (h <= (-3))\n    {\n        _372 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _372 = h;\n    }\n    return _372;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _395 = fa_morph_header();\n    if (_395 < 0)\n    {\n        return;\n    }\n    int param = _395;\n    vec4 _404 = fa_pal_texel(param);\n    int _410 = min(int(_404.x), 64);\n    int _414 = int(_404.y);\n    int _419 = max(int(_404.z), 1);\n    int _423 = int(_404.w);\n    int _426 = _423 & 1;\n    int _427 = 1 + _426;\n    int _431 = _427 + ((_423 >> 1) & 1);\n    if (gl_VertexID >= _414)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _471;\n    for (int i = 0; i < _410; i++)\n    {\n        int param_1 = (_395 + 1) + (i >> 1);\n        vec4 _466 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _471 = _466.xy;\n        }\n        else\n        {\n            _471 = _466.zw;\n        }\n        int _489 = ((int(_471.x) * _414) + gl_VertexID) * _431;\n        int param_2 = _489;\n        int param_3 = _419;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _471.y);\n        if (shading)\n        {\n            if (_426 != 0)\n            {\n                int param_4 = _489 + 1;\n                int param_5 = _419;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _471.y);\n            }\n            if ((_423 & 2) != 0)\n            {\n                int param_6 = _489 + _427;\n                int param_7 = _419;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _471.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _548 = tangent;\n    vec3 _550 = _548.xyz + dt;\n    tangent.x = _550.x;\n    tangent.y = _550.y;\n    tangent.z = _550.z;\n    bool _564;\n    if (shading)\n    {\n        _564 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _564 = shading;\n    }\n    if (_564)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_423 & 2) != 0)\n        {\n            vec4 _580 = tangent;\n            vec4 _582 = tangent;\n            vec4 _587 = tangent;\n            vec3 _589 = _587.xyz * inversesqrt(max(dot(_580.xyz, _582.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _589.x;\n            tangent.y = _589.y;\n            tangent.z = _589.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _251 = cross(model[1].xyz, model[2].xyz);\n    float _255 = (dot(model[0].xyz, _251) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_251 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _255, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _255), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _123 = fa_mesh_vs_params[11].x > 0.0;\n    bool _130;\n    if (_123)\n    {\n        _130 = p.w > 0.0;\n    }\n    else\n    {\n        _130 = _123;\n    }\n    if (_130)\n    {\n        vec2 _144 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _145 = p;\n        float _148 = p.w;\n        float _159 = p.w;\n        vec2 _160 = (floor(((_145.xy / vec2(_148)) * _144) + vec2(0.5)) / _144) * _159;\n        p.x = _160.x;\n        p.y = _160.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _172;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _172 = uv * p.w;\n    }\n    else\n    {\n        _172 = uv;\n    }\n    return _172;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _616 = fa_pal_texel(param);\n    int _621 = min(int(_616.x), 64);\n    int _625 = int(_616.y);\n    int _630 = max(int(_616.z), 1);\n    int _634 = int(_616.w);\n    int _642 = (1 + (_634 & 1)) + ((_634 >> 1) & 1);\n    if (gl_VertexID >= _625)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _673;\n    for (int i = 0; i < _621; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _668 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _673 = _668.xy;\n        }\n        else\n        {\n            _673 = _668.zw;\n        }\n        int param_2 = ((int(_673.x) * _625) + gl_VertexID) * _642;\n        int param_3 = _630;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _673.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _709 = int(fa_skin[0].z);\n    int hp = _709;\n    int _712;\n    if (_709 == (-2))\n    {\n        _712 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _712 = fa_morph_at(param);\n    }\n    hp = _712;\n    if (_712 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1118 = _843.world_pos;\n    mat4 _847 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _854 = vec4(_1118, 1.0);\n    fa_world_pos = _1118;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    vec4 _873 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _854;\n    vec4 clip = _873;\n    vec4 param_6 = _873;\n    vec4 _879 = fa_retro_snap(param_6);\n    clip = _879;\n    vec2 param_7 = _843.uv;\n    vec4 param_8 = _879;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_847 * _854).z;\n    fa_pre_r0 = vec3(_847[0].x, _847[1].x, _847[2].x);\n    fa_pre_r1 = vec3(_847[0].y, _847[1].y, _847[2].y);\n    fa_pre_r2 = vec3(_847[0].z, _847[1].z, _847[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_828)\n    {\n        vec4 _942 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _854).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1118 + (fa_prev_model() * _942).xyz) - (model * _942).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_824",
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
            "inst_name": "_655",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _183 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_183 >> 16) & 255), float((_183 >> 8) & 255), float(_183 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _341 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _341) & 65535u);\n    return float((weights[i >> 1] >> _341) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _387 = int(fa_skin[1].x);\n    if (_387 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _404 = uintBitsToFloat(weights[i]);\n            int _417 = base + ((int(joints[i]) + ((_404 < 0.0) ? 256 : 0)) * 3);\n            float _420 = abs(_404);\n            int param = _417;\n            r0 += (fa_pal_texel(param) * _420);\n            int param_1 = _417 + 1;\n            r1 += (fa_pal_texel(param_1) * _420);\n            int param_2 = _417 + 2;\n            r2 += (fa_pal_texel(param_2) * _420);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _387)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _471 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_471 == 0.0)\n            {\n                break;\n            }\n            int _482 = base + (param_6 * 3);\n            total += _471;\n            int param_7 = _482;\n            r0 += (fa_pal_texel(param_7) * _471);\n            int param_8 = _482 + 1;\n            r1 += (fa_pal_texel(param_8) * _471);\n            int param_9 = _482 + 2;\n            r2 += (fa_pal_texel(param_9) * _471);\n        }\n        if ((_387 < 8) && (total > 0.0))\n        {\n            vec4 _520 = vec4(total);\n            r0 /= _520;\n            r1 /= _520;\n            r2 /= _520;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _111 = fa_mesh_vs_params[11].x > 0.0;\n    bool _118;\n    if (_111)\n    {\n        _118 = p.w > 0.0;\n    }\n    else\n    {\n        _118 = _111;\n    }\n    if (_118)\n    {\n        vec2 _132 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _133 = p;\n        float _136 = p.w;\n        float _147 = p.w;\n        vec2 _148 = (floor(((_133.xy / vec2(_136)) * _132) + vec2(0.5)) / _132) * _147;\n        p.x = _148.x;\n        p.y = _148.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _160;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _160 = uv * p.w;\n    }\n    else\n    {\n        _160 = uv;\n    }\n    return _160;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _605 = int(fa_skin[1].x);\n    if (_605 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _622 = uintBitsToFloat(weights[i]);\n            int _634 = base + ((int(joints[i]) + ((_622 < 0.0) ? 256 : 0)) * 3);\n            float _637 = abs(_622);\n            int param = _634;\n            r0 += (fa_prev_pal_texel(param) * _637);\n            int param_1 = _634 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _637);\n            int param_2 = _634 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _637);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _605)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _688 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_688 == 0.0)\n            {\n                break;\n            }\n            int _699 = base + (param_6 * 3);\n            total += _688;\n            int param_7 = _699;\n            r0 += (fa_prev_pal_texel(param_7) * _688);\n            int param_8 = _699 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _688);\n            int param_9 = _699 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _688);\n        }\n        if ((_605 < 8) && (total > 0.0))\n        {\n            vec4 _737 = vec4(total);\n            r0 /= _737;\n            r1 /= _737;\n            r2 /= _737;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1045 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1045;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _859;\n    if (has_prev)\n    {\n        _859 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _859 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _874 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1153 = _874.world_pos;\n    mat4 _878 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _885 = vec4(_1153, 1.0);\n    fa_world_pos = _1153;\n    fa_world_normal = _874.world_normal;\n    fa_world_tangent = _874.world_tangent;\n    fa_vertex_color = _874.color;\n    vec4 _904 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _885;\n    vec4 clip = _904;\n    vec4 param_6 = _904;\n    vec4 _910 = fa_retro_snap(param_6);\n    clip = _910;\n    vec2 param_7 = _874.uv;\n    vec4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_878 * _885).z;\n    fa_pre_r0 = vec3(_878[0].x, _878[1].x, _878[2].x);\n    fa_pre_r1 = vec3(_878[0].y, _878[1].y, _878[2].y);\n    fa_pre_r2 = vec3(_878[0].z, _878[1].z, _878[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_859)\n    {\n        vec4 _974 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _885).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1153 + (fa_prev_model() * _974).xyz) - (model * _974).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1105 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1105;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_655",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _218 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_218 >> 16) & 255), float((_218 >> 8) & 255), float(_218 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _858;\n    if (h <= (-3))\n    {\n        _858 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _858 = h;\n    }\n    return _858;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _878 = fa_morph_header();\n    if (_878 < 0)\n    {\n        return;\n    }\n    int param = _878;\n    vec4 _887 = fa_pal_texel(param);\n    int _893 = min(int(_887.x), 64);\n    int _897 = int(_887.y);\n    int _902 = max(int(_887.z), 1);\n    int _906 = int(_887.w);\n    int _909 = _906 & 1;\n    int _910 = 1 + _909;\n    int _914 = _910 + ((_906 >> 1) & 1);\n    if (gl_VertexID >= _897)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _954;\n    for (int i = 0; i < _893; i++)\n    {\n        int param_1 = (_878 + 1) + (i >> 1);\n        vec4 _949 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _954 = _949.xy;\n        }\n        else\n        {\n            _954 = _949.zw;\n        }\n        int _972 = ((int(_954.x) * _897) + gl_VertexID) * _914;\n        int param_2 = _972;\n        int param_3 = _902;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _954.y);\n        if (shading)\n        {\n            if (_909 != 0)\n            {\n                int param_4 = _972 + 1;\n                int param_5 = _902;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _954.y);\n            }\n            if ((_906 & 2) != 0)\n            {\n                int param_6 = _972 + _910;\n                int param_7 = _902;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _954.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1031 = tangent;\n    vec3 _1033 = _1031.xyz + dt;\n    tangent.x = _1033.x;\n    tangent.y = _1033.y;\n    tangent.z = _1033.z;\n    bool _1047;\n    if (shading)\n    {\n        _1047 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1047 = shading;\n    }\n    if (_1047)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_906 & 2) != 0)\n        {\n            vec4 _1063 = tangent;\n            vec4 _1065 = tangent;\n            vec4 _1070 = tangent;\n            vec3 _1072 = _1070.xyz * inversesqrt(max(dot(_1063.xyz, _1065.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1072.x;\n            tangent.y = _1072.y;\n            tangent.z = _1072.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _376 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _376) & 65535u);\n    return float((weights[i >> 1] >> _376) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _422 = int(fa_skin[1].x);\n    if (_422 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _439 = uintBitsToFloat(weights[i]);\n            int _452 = base + ((int(joints[i]) + ((_439 < 0.0) ? 256 : 0)) * 3);\n            float _455 = abs(_439);\n            int param = _452;\n            r0 += (fa_pal_texel(param) * _455);\n            int param_1 = _452 + 1;\n            r1 += (fa_pal_texel(param_1) * _455);\n            int param_2 = _452 + 2;\n            r2 += (fa_pal_texel(param_2) * _455);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _422)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _506 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_506 == 0.0)\n            {\n                break;\n            }\n            int _517 = base + (param_6 * 3);\n            total += _506;\n            int param_7 = _517;\n            r0 += (fa_pal_texel(param_7) * _506);\n            int param_8 = _517 + 1;\n            r1 += (fa_pal_texel(param_8) * _506);\n            int param_9 = _517 + 2;\n            r2 += (fa_pal_texel(param_9) * _506);\n        }\n        if ((_422 < 8) && (total > 0.0))\n        {\n            vec4 _555 = vec4(total);\n            r0 /= _555;\n            r1 /= _555;\n            r2 /= _555;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _274 = cross(model[1].xyz, model[2].xyz);\n    float _278 = (dot(model[0].xyz, _274) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_274 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _278, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _278), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _146 = fa_mesh_vs_params[11].x > 0.0;\n    bool _153;\n    if (_146)\n    {\n        _153 = p.w > 0.0;\n    }\n    else\n    {\n        _153 = _146;\n    }\n    if (_153)\n    {\n        vec2 _167 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _168 = p;\n        float _171 = p.w;\n        float _182 = p.w;\n        vec2 _183 = (floor(((_168.xy / vec2(_171)) * _167) + vec2(0.5)) / _167) * _182;\n        p.x = _183.x;\n        p.y = _183.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _195;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _195 = uv * p.w;\n    }\n    else\n    {\n        _195 = uv;\n    }\n    return _195;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _640 = int(fa_skin[1].x);\n    if (_640 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _657 = uintBitsToFloat(weights[i]);\n            int _669 = base + ((int(joints[i]) + ((_657 < 0.0) ? 256 : 0)) * 3);\n            float _672 = abs(_657);\n            int param = _669;\n            r0 += (fa_prev_pal_texel(param) * _672);\n            int param_1 = _669 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _672);\n            int param_2 = _669 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _672);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _640)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _723 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_723 == 0.0)\n            {\n                break;\n            }\n            int _734 = base + (param_6 * 3);\n            total += _723;\n            int param_7 = _734;\n            r0 += (fa_prev_pal_texel(param_7) * _723);\n            int param_8 = _734 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _723);\n            int param_9 = _734 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _723);\n        }\n        if ((_640 < 8) && (total > 0.0))\n        {\n            vec4 _772 = vec4(total);\n            r0 /= _772;\n            r1 /= _772;\n            r2 /= _772;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1099 = fa_pal_texel(param);\n    int _1104 = min(int(_1099.x), 64);\n    int _1108 = int(_1099.y);\n    int _1113 = max(int(_1099.z), 1);\n    int _1117 = int(_1099.w);\n    int _1125 = (1 + (_1117 & 1)) + ((_1117 >> 1) & 1);\n    if (gl_VertexID >= _1108)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1156;\n    for (int i = 0; i < _1104; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1151 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1156 = _1151.xy;\n        }\n        else\n        {\n            _1156 = _1151.zw;\n        }\n        int param_2 = ((int(_1156.x) * _1108) + gl_VertexID) * _1125;\n        int param_3 = _1113;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1156.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1192 = int(fa_skin[0].z);\n    int hp = _1192;\n    int _1195;\n    if (_1192 == (-2))\n    {\n        _1195 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1195 = fa_morph_at(param);\n    }\n    hp = _1195;\n    if (_1195 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1491 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1491) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1620 = _1321.world_pos;\n    mat4 _1325 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1332 = vec4(_1620, 1.0);\n    fa_world_pos = _1620;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    vec4 _1351 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1332;\n    vec4 clip = _1351;\n    vec4 param_6 = _1351;\n    vec4 _1357 = fa_retro_snap(param_6);\n    clip = _1357;\n    vec2 param_7 = _1321.uv;\n    vec4 param_8 = _1357;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_1325 * _1332).z;\n    fa_pre_r0 = vec3(_1325[0].x, _1325[1].x, _1325[2].x);\n    fa_pre_r1 = vec3(_1325[0].y, _1325[1].y, _1325[2].y);\n    fa_pre_r2 = vec3(_1325[0].z, _1325[1].z, _1325[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1306)\n    {\n        vec4 _1420 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1332).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1620 + (fa_prev_model() * _1420).xyz) - (model * _1420).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1500 = int(fa_inst_m0.w);\n    fa_anim_header = _1500;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = _1500;\n    mat4 _1576 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1576;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_140",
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
            "inst_name": "_410",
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
            "inst_name": "_1302",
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
            "inst_name": "_655",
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
    }
  }
}
