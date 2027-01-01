{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _419 = _278.world_pos;\n    fa_world_pos = _419;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_419, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6943[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[75];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_fog_behind;\nfloat fa_fog_behind_k;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8653;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _8653 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8653 = uv;\n    }\n    return _8653;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _2144 = fa_mesh_fs_params[19].x < 0.0;\n    bool _2151;\n    if (!_2144)\n    {\n        _2151 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _2151 = _2144;\n    }\n    bool _2159;\n    if (!_2151)\n    {\n        _2159 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _2159 = _2151;\n    }\n    bool _2166;\n    if (!_2159)\n    {\n        _2166 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _2166 = _2159;\n    }\n    bool _2173;\n    if (!_2166)\n    {\n        _2173 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _2173 = _2166;\n    }\n    if (_2173)\n    {\n        return vec4(0.0);\n    }\n    vec4 _2182 = vec4(world_pos, 1.0);\n    float _2188 = dot(fa_mesh_fs_params[16], _2182);\n    if (!(_2188 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _2210 = vec2(dot(fa_mesh_fs_params[14], _2182), dot(fa_mesh_fs_params[15], _2182)) / vec2(_2188);\n    int _2214 = int(fa_mesh_fs_params[18].x);\n    int _2218 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _2218) + clamp(int(floor(((_2210.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _2218 - 1)) * _2214)) + clamp(int(floor(((_2210.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _2214 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2294 = fa_cluster_texel(param);\n    return ivec2(int(_2294.x), int(_2294.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7964 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7967 = fwidth(_7964);\n    bool _7970 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7977;\n    if (!_7970)\n    {\n        _7977 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7977 = _7970;\n    }\n    if (_7977)\n    {\n        fa_rt_slope = min(1.5 * _7967, 0.100000001490116119384765625 * _7964);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7992 = fa_cluster_lookup(param);\n    fa_cl_slot = _7992.x;\n    fa_cl_local = _7992.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _8232;\n    if (info.x < 0.0)\n    {\n        _8232 = (-1.0) - info.x;\n    }\n    else\n    {\n        _8232 = info.x;\n    }\n    int _8243 = int(_8232);\n    int param = _8243 + (level >> 1);\n    vec4 _8250 = fa_vt_texel(param);\n    vec2 _8255;\n    if ((level & 1) == 0)\n    {\n        _8255 = _8250.xy;\n    }\n    else\n    {\n        _8255 = _8250.zw;\n    }\n    vec2 _8273 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _8276 = fract(uv);\n    vec2 _8290 = min(floor((_8276 * _8273) * vec2(0.0078125)), ceil(_8273 * vec2(0.0078125)) - vec2(1.0));\n    int _8306 = (int(_8255.x) + (int(_8290.y) * int(_8255.y))) + int(_8290.x);\n    int param_1 = (_8243 + 8) + (_8306 >> 2);\n    vec4 _8314 = fa_vt_texel(param_1);\n    int _8317 = _8306 & 3;\n    float _8321;\n    if (_8317 == 0)\n    {\n        _8321 = _8314.x;\n    }\n    else\n    {\n        float _8329;\n        if (_8317 == 1)\n        {\n            _8329 = _8314.y;\n        }\n        else\n        {\n            float _8337;\n            if (_8317 == 2)\n            {\n                _8337 = _8314.z;\n            }\n            else\n            {\n                _8337 = _8314.w;\n            }\n            _8329 = _8337;\n        }\n        _8321 = _8329;\n    }\n    float _8351 = max(_8321 - 1.0, 0.0);\n    float _8355 = floor(_8351 * 0.000244140625);\n    float _8360 = _8351 - (_8355 * 4096.0);\n    float _8364 = floor(_8360 * 0.015625);\n    vec2 _8380 = max(floor(info.yz * exp2(-_8355)), vec2(1.0));\n    return vec4((((vec2(_8360 - (_8364 * 64.0), _8364) * 136.0) + vec2(4.0)) + clamp((_8276 * _8380) - (min(floor(_8290 * exp2(float(level) - _8355)), ceil(_8380 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _8380 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _8433 = dx * info.yz;\n    vec2 _8438 = dy * info.yz;\n    float _8442 = dot(_8433, _8433);\n    float _8446 = dot(_8438, _8438);\n    float _8467 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _8476 = clamp((0.5 * log2(max(max(min(_8442, _8446), max(_8442, _8446) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _8467);\n    float _8479 = floor(_8476);\n    weight = _8476 - _8479;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_8479);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_8479 + 1.0, _8467));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _8506 = dx * tap.zw;\n    vec2 _8511 = dy * tap.zw;\n    float _8519 = max(length(_8506), length(_8511)) * side;\n    float _8523;\n    if (_8519 > 4.0)\n    {\n        _8523 = 4.0 / _8519;\n    }\n    else\n    {\n        _8523 = 1.0;\n    }\n    return vec4(_8506 * _8523, _8511 * _8523);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _8565 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _8571 = min(_8565, vec2(128.0) - _8565);\n    vec3 _8584 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _8592 = bvec3(min(_8571.x, _8571.y) < 2.0);\n    return vec4(vec3(_8592.x ? vec3(0.0).x : _8584.x, _8592.y ? vec3(0.0).y : _8584.y, _8592.z ? vec3(0.0).z : _8584.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8637 = fa_linear_to_srgb(param);\n        c = _8637;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8645 = fa_srgb_to_linear(param_1);\n            c = _8645;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _903;\n    if (i.front_facing)\n    {\n        _903 = i.world_normal;\n    }\n    else\n    {\n        _903 = -i.world_normal;\n    }\n    vec3 _926 = normalize(i.world_tangent.xyz - (_903 * dot(_903, i.world_tangent.xyz)));\n    vec3 _949 = normalize(((_926 * m.x) + ((cross(_903, _926) * i.world_tangent.w) * m.y)) + (_903 * m.z));\n    vec3 _952;\n    if (i.front_facing)\n    {\n        _952 = _949;\n    }\n    else\n    {\n        _952 = -_949;\n    }\n    return _952;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _8782 = dFdx(i.uv);\n    vec2 _8786 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _8782;\n        vec2 param_3 = _8786;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _8782;\n        vec2 param_9 = _8786;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _8826 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _8782;\n        vec2 param_13 = _8786;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _8837 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _8826.xy, _8826.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _8837.xy, _8837.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _8896 = fa_tex_fix(param_21, param_22);\n    vec4 _14425 = base_t;\n    _14425.x = _8896.x;\n    _14425.y = _8896.y;\n    _14425.z = _8896.z;\n    base_t = _14425;\n    vec4 _8910 = (_14425 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _14098 = i.world_normal;\n    vec2 _14121 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _8930 = dFdx(i.uv);\n        vec2 _8934 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _8930;\n            vec2 param_26 = _8934;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _8930;\n            vec2 param_32 = _8934;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _8973 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _8930;\n            vec2 param_36 = _8934;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _8984 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _8973.xy, _8973.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _8984.xy, _8984.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _9043 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_9043 * 2.0) - vec3(1.0);\n        bool _9050 = fa_mesh_fs_params[58].w > 0.5;\n        bool _9057;\n        if (_9050)\n        {\n            _9057 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _9057 = _9050;\n        }\n        if (_9057)\n        {\n            _14121 = m.xy;\n        }\n        else\n        {\n            vec3 _9066 = m;\n            vec2 _9068 = _9066.xy * fa_mesh_fs_params[6].x;\n            vec3 _14434 = _9066;\n            _14434.x = _9068.x;\n            _14434.y = _9068.y;\n            m = _14434;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _14434;\n            _14098 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _9082 = dFdx(i.uv);\n    vec2 _9086 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _9082;\n        vec2 param_51 = _9086;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _9082;\n        vec2 param_57 = _9086;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _9125 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _9082;\n        vec2 param_61 = _9086;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _9136 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _9125.xy, _9125.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _9136.xy, _9136.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _9194 = fa_tex_fix(param_69, param_70);\n    vec4 _14438 = mrt;\n    _14438.x = _9194.x;\n    _14438.y = _9194.y;\n    _14438.z = _9194.z;\n    mrt = _14438;\n    vec2 _9218 = dFdx(i.uv);\n    vec2 _9222 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _9218;\n        vec2 param_74 = _9222;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _9218;\n        vec2 param_80 = _9222;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _9261 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _9218;\n        vec2 param_84 = _9222;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _9272 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _9261.xy, _9261.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _9272.xy, _9272.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _9331 = fa_tex_fix(param_92, param_93);\n    vec2 _9343 = dFdx(i.uv);\n    vec2 _9347 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _9343;\n        vec2 param_97 = _9347;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _9343;\n        vec2 param_103 = _9347;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _9386 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _9343;\n        vec2 param_107 = _9347;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _9397 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _9386.xy, _9386.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _9397.xy, _9397.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _9467 = fa_tex_fix(param_115, param_116);\n    float _14103 = fa_mesh_fs_params[20].x;\n    float _14104 = fa_mesh_fs_params[20].y;\n    float _14107 = fa_mesh_fs_params[20].z;\n    float _14106 = fa_mesh_fs_params[21].w;\n    float _14109 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _14103 *= _9331.y;\n            _14104 *= _9331.z;\n            _14106 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _14107 *= mrt.x;\n            _14109 *= mrt.w;\n        }\n    }\n    return Surface(_8910.xyz, _8910.w, _14098, clamp(fa_mesh_fs_params[5].x * _9194.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _9194.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_9331.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _9467), _14103, _14104, fa_mesh_fs_params[21].xyz, _14106, _14107, fa_mesh_fs_params[20].w, _14109, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _14121);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    vec4 _12328 = fa_light_texel(param);\n    vec2 _12333;\n    if ((level & 1) == 0)\n    {\n        _12333 = _12328.xy;\n    }\n    else\n    {\n        _12333 = _12328.zw;\n    }\n    vec2 _12351 = max(floor(g0.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _12365 = min(floor((uv * _12351) * vec2(0.0078125)), ceil(_12351 * vec2(0.0078125)) - vec2(1.0));\n    int _12381 = (int(_12333.x) + (int(_12365.y) * int(_12333.y))) + int(_12365.x);\n    int param_1 = (base_levels + 8) + (_12381 >> 2);\n    vec4 _12389 = fa_light_texel(param_1);\n    int _12392 = _12381 & 3;\n    float _12396;\n    if (_12392 == 0)\n    {\n        _12396 = _12389.x;\n    }\n    else\n    {\n        float _12404;\n        if (_12392 == 1)\n        {\n            _12404 = _12389.y;\n        }\n        else\n        {\n            float _12412;\n            if (_12392 == 2)\n            {\n                _12412 = _12389.z;\n            }\n            else\n            {\n                _12412 = _12389.w;\n            }\n            _12404 = _12412;\n        }\n        _12396 = _12404;\n    }\n    float _12426 = max(_12396 - 1.0, 0.0);\n    float _12430 = floor(_12426 * 0.000244140625);\n    float _12435 = _12426 - (_12430 * 4096.0);\n    float _12439 = floor(_12435 * 0.015625);\n    vec2 _12455 = max(floor(g0.yz * exp2(-_12430)), vec2(1.0));\n    return vec4(((vec2(_12435 - (_12439 * 64.0), _12439) * 136.0) + vec2(4.0)) + clamp((uv * _12455) - (min(floor(_12365 * exp2(float(level) - _12430)), ceil(_12455 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.0), vec2(131.0)), _12455);\n}\n\nvoid fa_ground_blend(vec3 world, inout Surface s)\n{\n    int _12502 = int(fa_mesh_fs_params[56].w + 0.5);\n    int param = _12502 - 1;\n    vec4 _12507 = fa_light_texel(param);\n    int param_1 = _12502;\n    vec4 _12512 = fa_light_texel(param_1);\n    int param_2 = _12502 + 1;\n    vec4 _12517 = fa_light_texel(param_2);\n    int param_3 = _12502 + 2;\n    vec4 _12522 = fa_light_texel(param_3);\n    int param_4 = _12502 + 3;\n    vec4 _12527 = fa_light_texel(param_4);\n    int param_5 = _12502 + 4;\n    vec4 _12532 = fa_light_texel(param_5);\n    vec4 _12538 = vec4(world, 1.0);\n    float _12545 = dot(_12512, _12538);\n    vec3 _12552 = dFdx(world);\n    vec3 _12555 = dFdy(world);\n    vec2 _12560 = _12527.xy;\n    vec2 _12563 = (vec3(dot(_12507, _12538), _12545, dot(_12517, _12538)).xz * _12560) + vec2(0.5);\n    bool _12567 = any(lessThan(_12563, vec2(0.0)));\n    bool _12574;\n    if (!_12567)\n    {\n        _12574 = any(greaterThan(_12563, vec2(1.0)));\n    }\n    else\n    {\n        _12574 = _12567;\n    }\n    if (_12574)\n    {\n        return;\n    }\n    vec3 _12580 = _12507.xyz;\n    vec3 _12584 = _12517.xyz;\n    vec2 _12592 = _12522.yz;\n    vec2 _12593 = (vec2(dot(_12580, _12552), dot(_12584, _12552)) * _12560) * _12592;\n    vec2 _12609 = (vec2(dot(_12580, _12555), dot(_12584, _12555)) * _12560) * _12592;\n    float _12613 = dot(_12593, _12593);\n    float _12617 = dot(_12609, _12609);\n    vec4 param_6 = _12522;\n    int param_7 = int(_12522.x + 0.5);\n    vec2 param_8 = _12563;\n    int param_9 = int(clamp((0.5 * log2(max(max(min(_12613, _12617), max(_12613, _12617) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _12527.z - 1.0));\n    vec4 _12650 = fa_ground_page(param_6, param_7, param_8, param_9);\n    vec2 _12655 = _12650.xy - vec2(0.5);\n    vec2 _12658 = floor(_12655);\n    ivec2 _12659 = ivec2(_12658);\n    vec2 _12670 = _12655 - _12658;\n    vec4 _12677 = texelFetch(fa_emissive_tex_fa_smp, _12659, 0);\n    vec4 _12685 = texelFetch(fa_emissive_tex_fa_smp, _12659 + ivec2(1, 0), 0);\n    vec4 _12693 = texelFetch(fa_emissive_tex_fa_smp, _12659 + ivec2(0, 1), 0);\n    vec4 _12701 = texelFetch(fa_emissive_tex_fa_smp, _12659 + ivec2(1), 0);\n    ivec2 _12708 = _12659 + ivec2(int(_12522.w + 0.5), 0);\n    vec4 _12710 = texelFetch(fa_emissive_tex_fa_smp, _12708, 0);\n    vec4 _12720 = texelFetch(fa_emissive_tex_fa_smp, _12708 + ivec2(1, 0), 0);\n    vec4 _12730 = texelFetch(fa_emissive_tex_fa_smp, _12708 + ivec2(0, 1), 0);\n    vec4 _12740 = texelFetch(fa_emissive_tex_fa_smp, _12708 + ivec2(1), 0);\n    float _12751 = ((_12677.w * 65280.0) + (_12710.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _12760 = ((_12685.w * 65280.0) + (_12720.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _12769 = ((_12693.w * 65280.0) + (_12730.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _12778 = ((_12701.w * 65280.0) + (_12740.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _12785 = _12670.x;\n    float _12793 = _12670.y;\n    float _12796 = _12532.y;\n    float _12811 = 1.0 - smoothstep(0.0, fa_mesh_fs_params[60].w, (_12545 - (_12532.x + (mix(mix(_12751, _12760, _12785), mix(_12769, _12778, _12785), _12793) * _12796))) * _12532.z);\n    if (_12811 <= 0.0)\n    {\n        return;\n    }\n    vec4 _12822 = vec4(_12785);\n    vec4 _12832 = vec4(_12793);\n    vec4 _12833 = mix(mix(_12677, _12685, _12822), mix(_12693, _12701, _12822), _12832);\n    vec4 _12850 = mix(mix(_12710, _12720, _12822), mix(_12730, _12740, _12822), _12832);\n    vec2 _12860 = vec2(1.0) / max(_12560 * _12650.zw, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _12898 = (_12850.xy * 2.0) - vec2(1.0);\n    vec3 _12918 = (normalize(vec3(-((mix(_12760 - _12751, _12778 - _12769, _12793) * _12796) / _12860.x), 1.0, -((mix(_12769 - _12751, _12778 - _12760, _12785) * _12796) / _12860.y))) * sqrt(max(1.0 - dot(_12898, _12898), 0.0))) + vec3(_12898.x, 0.0, _12898.y);\n    vec3 _12943;\n    if (_12527.w > 0.5)\n    {\n        vec3 param_10 = _12833.xyz;\n        float param_11 = 1.0;\n        vec3 _12950 = fa_tex_fix(param_10, param_11);\n        _12943 = _12950;\n    }\n    else\n    {\n        _12943 = _12833.xyz;\n    }\n    vec3 _12956 = vec3(_12811);\n    s.albedo = mix(s.albedo, _12943, _12956);\n    s.normal = normalize(mix(s.normal, normalize(((_12580 * _12918.x) + (_12512.xyz * _12918.y)) + (_12584 * _12918.z)), _12956));\n    s.roughness = mix(s.roughness, _12850.z, _12811);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2374 = rect.zw - rect.xy;\n    vec2 _2378 = _2374 * atlas;\n    vec2 _2382 = ddx * _2378;\n    vec2 _2386 = ddy * _2378;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2374), clamp(0.5 * log2(max(max(dot(_2382, _2382), dot(_2386, _2386)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2419 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2426;\n    if (!_2419)\n    {\n        _2426 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2426 = _2419;\n    }\n    if (_2426)\n    {\n        return;\n    }\n    vec3 _2432 = dFdx(world_pos);\n    vec3 _2435 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2439 = fa_cluster_texel(param);\n    int _2443 = int(_2439.w);\n    if (_2443 < 1)\n    {\n        return;\n    }\n    int _2453 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2453;\n    vec4 _2457 = fa_light_texel(param_1);\n    vec2 _2460 = _2457.yz;\n    int _2464 = int(_2457.w);\n    int param_2 = _2453 + 1;\n    vec4 _2469 = fa_light_texel(param_2);\n    float _2470 = _2469.x;\n    int _2476 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2480 = int(_2439.z);\n    vec3 _2745;\n    for (int k = 0; k < _2443; k++)\n    {\n        int _2493 = _2480 + k;\n        int param_3 = _2464 + (_2493 >> 2);\n        int _2510 = (_2453 + 2) + (int(fa_light_texel(param_3)[_2493 & 3]) * 7);\n        int param_4 = _2510 + 6;\n        vec4 _2515 = fa_light_texel(param_4);\n        if (((int(_2515.w + 0.5) >> _2476) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2510;\n        vec4 _2530 = fa_light_texel(param_5);\n        int param_6 = _2510 + 1;\n        vec4 _2535 = fa_light_texel(param_6);\n        int param_7 = _2510 + 2;\n        vec4 _2540 = fa_light_texel(param_7);\n        vec3 _2543 = _2530.xyz;\n        float _2548 = dot(_2543, world_pos) + _2530.w;\n        vec3 _2550 = _2535.xyz;\n        float _2555 = dot(_2550, world_pos) + _2535.w;\n        vec3 _2557 = _2540.xyz;\n        float _2562 = dot(_2557, world_pos) + _2540.w;\n        bool _2567 = abs(_2548) > 0.5;\n        bool _2575;\n        if (!_2567)\n        {\n            _2575 = abs(_2555) > 0.5;\n        }\n        else\n        {\n            _2575 = _2567;\n        }\n        bool _2583;\n        if (!_2575)\n        {\n            _2583 = abs(_2562) > 0.5;\n        }\n        else\n        {\n            _2583 = _2575;\n        }\n        if (_2583)\n        {\n            continue;\n        }\n        float _2598 = clamp(dot(geo_normal, normalize(_2557)) * _2515.z, 0.0, 1.0);\n        if (_2598 <= 0.0)\n        {\n            continue;\n        }\n        float _2618 = (clamp((0.5 - abs(_2562)) * 10.0, 0.0, 1.0) * _2598) * _2515.x;\n        vec2 _2626 = vec2(_2548 + 0.5, 0.5 - _2555);\n        vec2 _2636 = vec2(dot(_2543, _2432), dot(_2550, _2432));\n        vec2 _2646 = vec2(dot(_2543, _2435), dot(_2550, _2435));\n        int param_8 = _2510 + 5;\n        vec4 _2651 = fa_light_texel(param_8);\n        int param_9 = _2510 + 3;\n        vec4 _2656 = fa_light_texel(param_9);\n        int param_10 = _2510 + 4;\n        vec4 _2661 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2651.xyz;\n        bool _2671 = _2656.z > _2656.x;\n        if (_2671)\n        {\n            vec4 param_11 = _2656;\n            vec2 param_12 = _2626;\n            vec2 param_13 = _2460;\n            vec2 param_14 = _2636;\n            vec2 param_15 = _2646;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2470 > 0.5) && (_2470 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2697 = fa_dc_to_linear(param_16);\n                vec4 _14217 = tx;\n                _14217.x = _2697.x;\n                _14217.y = _2697.y;\n                _14217.z = _2697.z;\n                tx = _14217;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2618 * tex_a) * _2651.w, 0.0, 1.0)));\n        if (_2661.z > _2661.x)\n        {\n            vec4 param_17 = _2661;\n            vec2 param_18 = _2626;\n            vec2 param_19 = _2460;\n            vec2 param_20 = _2636;\n            vec2 param_21 = _2646;\n            vec4 _2741 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2470 > 1.5)\n            {\n                vec3 param_22 = _2741.xyz;\n                vec3 _2751 = fa_dc_to_srgb(param_22);\n                _2745 = _2751;\n            }\n            else\n            {\n                _2745 = _2741.xyz;\n            }\n            vec3 _2760 = (_2745 * 2.0) - vec3(1.0);\n            vec2 _2765 = _2760.xy * _2515.y;\n            vec3 _2787 = (normalize(_2543) * _2765.x) + (normalize(_2550) * _2765.y);\n            vec3 _2790 = normalize(normal);\n            normal = normalize(mix(_2790, normalize((_2790 * max(_2760.z, 0.0500000007450580596923828125)) + (_2787 - (_2790 * dot(_2790, _2787)))), vec3(clamp(_2618 * (_2671 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _9798 = ix < org.x;\n    bool _9807;\n    if (!_9798)\n    {\n        _9807 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9807 = _9798;\n    }\n    bool _9815;\n    if (!_9807)\n    {\n        _9815 = iz < org.y;\n    }\n    else\n    {\n        _9815 = _9807;\n    }\n    bool _9824;\n    if (!_9815)\n    {\n        _9824 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9824 = _9815;\n    }\n    if (_9824)\n    {\n        return 0.0;\n    }\n    int _9834 = ((ix & 31) * 32) + (iz & 31);\n    int _9839 = base + (_9834 >> 2);\n    vec4 _9850 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9839 & 1023, _9839 >> 10), 0);\n    int _9853 = _9834 & 3;\n    float _9857;\n    if (_9853 == 0)\n    {\n        _9857 = _9850.x;\n    }\n    else\n    {\n        float _9865;\n        if (_9853 == 1)\n        {\n            _9865 = _9850.y;\n        }\n        else\n        {\n            float _9873;\n            if (_9853 == 2)\n            {\n                _9873 = _9850.z;\n            }\n            else\n            {\n                _9873 = _9850.w;\n            }\n            _9865 = _9873;\n        }\n        _9857 = _9865;\n    }\n    return float(y < (_9857 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9903 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9908 = _9903.xz - vec2(0.5);\n    vec2 _9911 = floor(_9908);\n    vec2 _9915 = _9908 - _9911;\n    int _9919 = int(_9911.x);\n    int _9923 = int(_9911.y);\n    int _9927 = int(fa_mesh_fs_params[68].x);\n    ivec2 _9935 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _9919;\n    int param_1 = _9923;\n    float _9943 = _9903.y;\n    float param_2 = _9943;\n    int param_3 = _9927;\n    ivec2 param_4 = _9935;\n    int _9951 = _9919 + 1;\n    int param_5 = _9951;\n    int param_6 = _9923;\n    float param_7 = _9943;\n    int param_8 = _9927;\n    ivec2 param_9 = _9935;\n    int _9965 = _9923 + 1;\n    int param_10 = _9919;\n    int param_11 = _9965;\n    float param_12 = _9943;\n    int param_13 = _9927;\n    ivec2 param_14 = _9935;\n    int param_15 = _9951;\n    int param_16 = _9965;\n    float param_17 = _9943;\n    int param_18 = _9927;\n    ivec2 param_19 = _9935;\n    float _9995 = _9915.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9995), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9995), _9915.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _9585 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _9595 = _9585 + vec3(dot(_9585, _9585.yzx + vec3(33.3300018310546875)));\n    return fract((_9595.x + _9595.y) * _9595.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _9609 = floor(p);\n    vec2 _9612 = fract(p);\n    vec2 _9620 = (_9612 * _9612) * (vec2(3.0) - (_9612 * 2.0));\n    vec2 _9625 = mod(_9609, vec2(period));\n    vec2 _9632 = mod(_9609 + vec2(1.0), vec2(period));\n    vec2 param = _9625;\n    vec2 param_1 = vec2(_9632.x, _9625.y);\n    float _9644 = _9620.x;\n    vec2 param_2 = vec2(_9625.x, _9632.y);\n    vec2 param_3 = _9632;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9644), mix(fa_hash21(param_2), fa_hash21(param_3), _9644), _9620.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _9687 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9687 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _9695 = xz * 3.0;\n    vec2 _9701 = mod(floor(_9695), vec2(3840.0));\n    vec2 param = _9701 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _9719 = fract(_9695) - vec2(0.5);\n    vec2 param_1 = _9701 + vec2(3.0);\n    vec2 param_2 = _9701 + vec2(29.0);\n    vec2 _9737 = _9719 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _9701 + vec2(17.0);\n    float _9749 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _9752 = length(_9737);\n    float _9757 = _9752 - (_9749 * 0.3499999940395355224609375);\n    return (_9737 / vec2(max(_9752, 9.9999997473787516355514526367188e-05))) * ((sin(_9757 * 70.0) * (((1.0 - _9749) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9757)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_9719.x), abs(_9719.y))))) * _9687);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _10011 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _10011;\n    float _10015 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _10015;\n    float _10019 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _10019;\n    if (((_10011 <= 0.0) && (_10015 <= 0.0)) && (_10019 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _10037 = 1.0 - fa_shelter(param);\n    float _10039 = wet;\n    float _10040 = _10039 * _10037;\n    wet = _10040;\n    float _10042 = snow;\n    float _10043 = _10042 * _10037;\n    snow = _10043;\n    float _10045 = pud;\n    float _10046 = _10045 * _10037;\n    pud = _10046;\n    if (((_10040 <= 0.0) && (_10043 <= 0.0)) && (_10046 <= 0.0))\n    {\n        return;\n    }\n    vec3 _10061 = s.normal;\n    float _10065 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_10061).y);\n    float _10068 = s.metallic;\n    float _10070 = 1.0 - clamp(_10068, 0.0, 1.0);\n    float _10074 = 1.0 - _10065;\n    float _10075 = wet * _10074;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _10075) * _10070));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _10075);\n    float _10098 = (0.300000011920928955078125 * _10075) * _10070;\n    if (_10098 > s.clearcoat)\n    {\n        s.clearcoat = _10098;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _10111;\n    if (pud > 0.0)\n    {\n        _10111 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _10111 = 0.0;\n    }\n    if (_10111 > 0.0)\n    {\n        vec2 _10129 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _10129 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_10129 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10162 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _10111) * _10074;\n        if (_10162 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_10162));\n            float _10177 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_10177 > 0.0)\n            {\n                vec2 param_5 = _10129;\n                float param_6 = _10177;\n                float param_7 = fa_footprint;\n                vec2 _10189 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_10189.x, 0.0, _10189.y) * _10162);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10162));\n            s.metallic *= (1.0 - _10162);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10162);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10162);\n            s.clearcoat = max(s.clearcoat, _10162);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_10065 * 0.949999988079071044921875));\n    s.metallic *= _10074;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _10065);\n    s.clearcoat *= _10074;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _10893 = float(3 << rootLevel);\n    float span = _10893;\n    vec3 _10899 = floor(rel / vec3(_10893));\n    bool _10902 = any(lessThan(_10899, vec3(0.0)));\n    bool _10910;\n    if (!_10902)\n    {\n        _10910 = any(greaterThanEqual(_10899, dims));\n    }\n    else\n    {\n        _10910 = _10902;\n    }\n    if (_10910)\n    {\n        return 0;\n    }\n    int _10930 = int((_10899.x + (dims.x * (_10899.y + (dims.y * _10899.z)))) + 0.5);\n    int param = base + (_10930 / 4);\n    int code = int(fa_light_texel(param)[_10930 & 3]);\n    vec3 org = _10899 * span;\n    int _10948 = rootLevel + 2;\n    for (int k = 0; (k < _10948) && (code > 0); k++)\n    {\n        float _10961 = span;\n        float _10962 = _10961 * 0.5;\n        span = _10962;\n        vec3 _10964 = org;\n        vec3 _10969 = step(_10964 + vec3(_10962), rel);\n        org = _10964 + (_10969 * _10962);\n        int _10987 = int(((_10969.x + (2.0 * _10969.y)) + (4.0 * _10969.z)) + 0.5);\n        int param_1 = (base + code) + (_10987 / 4);\n        code = int(fa_light_texel(param_1)[_10987 & 3]);\n    }\n    int _11004;\n    if (code < 0)\n    {\n        _11004 = -code;\n    }\n    else\n    {\n        _11004 = 0;\n    }\n    return _11004;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _6048 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6051 = _6048.x;\n    float _6053 = _6048.z;\n    vec2 e = vec2(_6051, _6053);\n    if (_6048.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_6053)) * ((_6051 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6051)) * ((_6053 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _11019 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _11027 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _11035 = fa_light_texel(param_2);\n    float _11039 = max(_11019.w, 9.9999997473787516355514526367188e-05);\n    vec3 _11047 = (fa_world_pos - _11019.xyz) / vec3(_11039);\n    int _11054 = region + int(_11035.x + 0.5);\n    int param_3 = _11054;\n    vec3 param_4 = _11047;\n    vec3 param_5 = _11027.xyz;\n    int param_6 = int(_11027.w + 0.5);\n    int _11068 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_11068 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _11082 = _11047 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _11086 = _11054 + _11068;\n    int param_7 = _11086;\n    vec4 _11088 = fa_light_texel(param_7);\n    bool _11092 = _11088.x < 0.0;\n    int _11095;\n    if (_11092)\n    {\n        _11095 = min(int(_11088.y + 0.5), 8);\n    }\n    else\n    {\n        _11095 = 1;\n    }\n    float _11109 = 0.3257350027561187744140625 * n.y;\n    float _11113 = 0.3257350027561187744140625 * n.z;\n    float _11117 = 0.3257350027561187744140625 * n.x;\n    float _11124 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11131 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11140 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11147 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11160 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _11170 = 8 + int(_11035.w);\n    int _11182;\n    float _11338;\n    float _11351;\n    float _11365;\n    for (int i = 0; i < _11095; i++)\n    {\n        if (_11092)\n        {\n            int param_8 = (_11086 + 1) + (i / 4);\n            _11182 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _11182 = _11068;\n        }\n        vec4 brick = _11088;\n        if (_11092)\n        {\n            int param_9 = _11054 + _11182;\n            brick = fa_light_texel(param_9);\n        }\n        int _11215 = int(brick.x + 0.5);\n        int _11218 = _11215 & 15;\n        float _11222 = float(1 << _11218);\n        bool _11225 = !_11092;\n        bool _11231;\n        if (_11225)\n        {\n            _11231 = (_11215 & 16) != 0;\n        }\n        else\n        {\n            _11231 = _11225;\n        }\n        bool _11235 = (_11215 & 32) != 0;\n        vec3 spot = _11047;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_11092)\n        {\n            vec3 _11244 = spot;\n            vec3 _11253 = clamp(_11244, brick.yzw, brick.yzw + vec3(3.0 * _11222));\n            float _11260 = 1.0 - (length(_11244 - _11253) / _11222);\n            within = _11260;\n            spot = _11253;\n            if (!(_11260 > 0.0))\n            {\n                continue;\n            }\n            float _11270 = 1.0 - within;\n            pull = within / max(_11270 * _11270, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _11039 * _11222;\n            info.x = float(_11218);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _11297 = (spot - brick.yzw) / vec3(_11222);\n        vec3 _11300 = floor(_11297);\n        vec3 _11301 = clamp(_11300, vec3(0.0), vec3(2.0));\n        vec3 _11306 = clamp(_11297 - _11301, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _11170; k++)\n        {\n            float _11324 = float(k & 1);\n            float _11328 = float((k >> 1) & 1);\n            float _11332 = float((k >> 2) & 1);\n            if (_11324 > 0.5)\n            {\n                _11338 = _11306.x;\n            }\n            else\n            {\n                _11338 = 1.0 - _11306.x;\n            }\n            if (_11328 > 0.5)\n            {\n                _11351 = _11306.y;\n            }\n            else\n            {\n                _11351 = 1.0 - _11306.y;\n            }\n            if (_11332 > 0.5)\n            {\n                _11365 = _11306.z;\n            }\n            else\n            {\n                _11365 = 1.0 - _11306.z;\n            }\n            float w = (_11338 * _11351) * _11365;\n            vec3 _11379 = _11301 + vec3(_11324, _11328, _11332);\n            int _11392 = int(((_11379.x + (4.0 * _11379.y)) + (16.0 * _11379.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_11054 + _11182) + 1) + (_11392 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _11412 = int(blocks[_11392 & 3]);\n            if (_11412 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_11412 < 0))\n            {\n                continue;\n            }\n            vec2 _11439 = vec2(float(_11412 % 102) * 10.0, 1024.0 + (float(_11412 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_11235)\n            {\n                vec2 param_11 = _11439 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _11462 = ((_11082 - (brick.yzw + (_11379 * _11222))) * _11039) - moved;\n            float _11465 = length(_11462);\n            if (_11465 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _11474 = _11462 / vec3(_11465);\n                float _11481 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_11474, n)) * 0.5);\n                w *= (_11481 * _11481);\n                if (!_11231)\n                {\n                    vec3 param_12 = _11474;\n                    vec2 param_13 = (_11439 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _11502 = fa_gi_fetch(param_13);\n                    float _11509 = min(_11465 / _11035.y, 1.0);\n                    float _11512 = _11502.x;\n                    if (_11509 > _11512)\n                    {\n                        float _11525 = max(_11502.y - (_11512 * _11512), 0.0);\n                        float _11530 = _11509 - _11512;\n                        float _11539 = _11525 / max(_11525 + (_11530 * _11530), 9.9999999600419720025001879548654e-13);\n                        w *= ((_11539 * _11539) * _11539);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _11439 + vec2(0.5, 10.5);\n            vec4 _11559 = fa_gi_fetch(param_14);\n            vec2 param_15 = _11439 + vec2(1.5, 10.5);\n            vec4 _11564 = fa_gi_fetch(param_15);\n            vec2 param_16 = _11439 + vec2(2.5, 10.5);\n            vec4 _11569 = fa_gi_fetch(param_16);\n            vec2 param_17 = _11439 + vec2(3.5, 10.5);\n            vec4 _11574 = fa_gi_fetch(param_17);\n            vec2 param_18 = _11439 + vec2(4.5, 10.5);\n            vec4 _11579 = fa_gi_fetch(param_18);\n            vec2 param_19 = _11439 + vec2(5.5, 10.5);\n            vec4 _11584 = fa_gi_fetch(param_19);\n            vec2 param_20 = _11439 + vec2(6.5, 10.5);\n            here += ((((((((((_11559.xyz * 0.2820948064327239990234375) + (vec3(_11559.w, _11564.xy) * _11109)) + (vec3(_11564.zw, _11569.x) * _11113)) + (_11569.yzw * _11117)) + (_11574.xyz * _11124)) + (vec3(_11574.w, _11579.xy) * _11131)) + (vec3(_11579.zw, _11584.x) * _11140)) + (_11584.yzw * _11147)) + (fa_gi_fetch(param_20).xyz * _11160)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _11675 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_11675 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_11675 / total));\n        weights += _11675;\n        if (_11225 || (_11675 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_11300, vec3(1.0)), 2.0);\n        }\n        if (_11092 && (_11675 > strongest))\n        {\n            strongest = _11675;\n            spacing = _11039 * _11222;\n            info.x = float(_11218);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _11035.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _11749 = !moving;\n    bool _11756;\n    if (_11749)\n    {\n        _11756 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _11756 = _11749;\n    }\n    if (_11756)\n    {\n        return;\n    }\n    vec4 _11761 = slot;\n    float _11763 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _11761;\n    spacing = _11763;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _11772 = left * layer.w;\n    bool _11775 = !(left > 0.001000000047497451305389404296875);\n    bool _11782;\n    if (!_11775)\n    {\n        _11782 = !(_11772 > 0.0);\n    }\n    else\n    {\n        _11782 = _11775;\n    }\n    if (_11782)\n    {\n        return;\n    }\n    acc += (layer.xyz * _11772);\n    left -= _11772;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _11800 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _11805 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _11805) && (i < 8); i++)\n    {\n        int param = _11800;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _11847 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _11847;\n        if (!(_11847.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_11805 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _6028 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _6028;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6680 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6685 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6680 > 0.0005000000237487256526947021484375)\n    {\n        if (_6685)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6680;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6680;\n        }\n    }\n    bool _6735 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6735)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6766 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6766)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6685 || _6735) || _6766)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _10278 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _10283 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _10288 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _10293 = fa_light_texel(param_3);\n    bool _10296 = _10293.z < 0.5;\n    bool _10304;\n    if (!_10296)\n    {\n        _10304 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _10304 = _10296;\n    }\n    if (_10304)\n    {\n        return vec3(0.0);\n    }\n    float _10311 = max(_10278.w, 9.9999997473787516355514526367188e-05);\n    vec3 _10314 = _10283.xyz;\n    vec3 _10318 = _10278.xyz;\n    vec3 _10322 = (fa_world_pos - _10318) / vec3(_10311);\n    vec3 _10331 = min(_10322 + vec3(0.5), (_10314 - vec3(0.5)) - _10322);\n    float _10340 = min(_10331.x, min(_10331.y, _10331.z));\n    if (!(_10340 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _10355 = _10314 - vec3(1.0);\n    vec3 _10356 = clamp(_10322, vec3(0.0), _10355);\n    vec3 _10364 = min(floor(_10356), max(_10314 - vec3(2.0), vec3(0.0)));\n    vec3 _10368 = _10356 - _10364;\n    vec3 _10379 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10311));\n    int _10384 = int(_10288.y + 0.5);\n    float _10389 = 0.3257350027561187744140625 * n.y;\n    float _10393 = 0.3257350027561187744140625 * n.z;\n    float _10397 = 0.3257350027561187744140625 * n.x;\n    float _10404 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _10411 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10420 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10427 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10440 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _10447 = 8 + int(_10293.w);\n    float _10474;\n    float _10487;\n    float _10501;\n    for (int k = 0; k < _10447; k++)\n    {\n        float _10460 = float(k & 1);\n        float _10464 = float((k >> 1) & 1);\n        float _10468 = float((k >> 2) & 1);\n        if (_10460 > 0.5)\n        {\n            _10474 = _10368.x;\n        }\n        else\n        {\n            _10474 = 1.0 - _10368.x;\n        }\n        if (_10464 > 0.5)\n        {\n            _10487 = _10368.y;\n        }\n        else\n        {\n            _10487 = 1.0 - _10368.y;\n        }\n        if (_10468 > 0.5)\n        {\n            _10501 = _10368.z;\n        }\n        else\n        {\n            _10501 = 1.0 - _10368.z;\n        }\n        float _10511 = (_10474 * _10487) * _10501;\n        if (!(_10511 > 0.0))\n        {\n            continue;\n        }\n        vec3 _10524 = min(_10364 + vec3(_10460, _10464, _10468), _10355);\n        int _10544 = int(((_10288.x + _10524.x) + (_10283.x * (_10524.y + (_10283.y * _10524.z)))) + 0.5);\n        vec2 _10558 = vec2(float(_10544 % _10384) * 10.0, 1024.0 + (float(_10544 / _10384) * 11.0));\n        vec2 param_4 = _10558 + vec2(9.5, 10.5);\n        vec4 _10566 = fa_gi_fetch(param_4);\n        bool _10569 = _10566.y < 0.5;\n        bool _10578;\n        if (!_10569)\n        {\n            _10578 = _10566.x > _10293.y;\n        }\n        else\n        {\n            _10578 = _10569;\n        }\n        if (_10578)\n        {\n            continue;\n        }\n        vec3 _10590 = _10379 - (_10318 + (_10524 * _10311));\n        float _10593 = length(_10590);\n        vec3 _10599 = _10590 / vec3(max(_10593, 9.9999997473787516355514526367188e-05));\n        float _10609 = max(9.9999997473787516355514526367188e-05, (dot(-_10599, n) + 1.0) * 0.5);\n        float w = _10511 * (_10609 * _10609);\n        vec3 param_5 = _10599;\n        vec2 param_6 = (_10558 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _10628 = fa_gi_fetch(param_6);\n        float _10635 = _10593 / max(_10288.z, 9.9999997473787516355514526367188e-05);\n        float _10638 = _10628.x;\n        if (_10635 > _10638)\n        {\n            float _10651 = max(_10628.y - (_10638 * _10638), 0.0);\n            float _10656 = _10635 - _10638;\n            float _10665 = _10651 / max(_10651 + (_10656 * _10656), 9.9999999600419720025001879548654e-13);\n            w *= ((_10665 * _10665) * _10665);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _10558 + vec2(0.5, 10.5);\n        vec2 param_8 = _10558 + vec2(1.5, 10.5);\n        vec2 param_9 = _10558 + vec2(2.5, 10.5);\n        vec2 param_10 = _10558 + vec2(3.5, 10.5);\n        vec2 param_11 = _10558 + vec2(4.5, 10.5);\n        vec2 param_12 = _10558 + vec2(5.5, 10.5);\n        vec2 param_13 = _10558 + vec2(6.5, 10.5);\n        vec2 param_14 = _10558 + vec2(7.5, 10.5);\n        vec2 param_15 = _10558 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _10389)) + (fa_gi_fetch(param_9).xyz * _10393)) + (fa_gi_fetch(param_10).xyz * _10397)) + (fa_gi_fetch(param_11).xyz * _10404)) + (fa_gi_fetch(param_12).xyz * _10411)) + (fa_gi_fetch(param_13).xyz * _10420)) + (fa_gi_fetch(param_14).xyz * _10427)) + (fa_gi_fetch(param_15).xyz * _10440)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_10340 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _10790;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _10790 = _10293.x;\n    }\n    else\n    {\n        _10790 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_10288.w * _10790);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _10810 = fa_mesh_fs_params[71].x > 0.0;\n    bool _10818;\n    if (_10810)\n    {\n        _10818 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _10818 = _10810;\n    }\n    vec4 _10819;\n    if (_10818)\n    {\n        _10819 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _10819 = fa_mesh_fs_params[0];\n    }\n    vec3 _10831 = normalize(_10819.xyz - fa_world_pos);\n    int _10836 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _10841 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10841) && (k < 8); k++)\n    {\n        int param = _10836 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _10831;\n        vec3 _10866 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10871 = param_3 * left;\n        acc += (_10866 * _10871);\n        left -= _10871;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _12147 = 1.0 - fa_pv_cover;\n    float left = _12147;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_12147 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _12162 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _12162;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _12203 = vec4(fa_world_pos, 1.0);\n        vec2 _12222 = vec2(dot(fa_mesh_fs_params[26], _12203), dot(fa_mesh_fs_params[27], _12203)) / vec2(max(dot(fa_mesh_fs_params[28], _12203), 9.9999997473787516355514526367188e-05));\n        float _12231;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _12231 = (_12222.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _12231 = 0.5 - (_12222.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_12222.x * 0.5) + 0.5, _12231) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6868 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6876 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6879 = int(_6868);\n    int _6882 = int(_6876);\n    float _6892 = _6876 - float(_6882);\n    int _6947 = (_6879 * 9) + _6882;\n    int _6967 = ((_6879 + 1) * 9) + _6882;\n    return mix(mix(_6943[_6947], _6943[_6947 + 1], _6892), mix(_6943[_6967], _6943[_6967 + 1], _6892), _6868 - float(_6879));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _13922 = false;\n    float _13923 = 1.0;\n    float _13924 = 1.0;\n    float _13925 = 1.0;\n    float _13926 = 0.0;\n    float _13927 = 0.0;\n    float _13928 = 0.0;\n    float _13929 = 0.0;\n    float _13931 = 1.0;\n    bool _13932 = false;\n    vec3 _13933 = vec3(0.0);\n    float _13934 = 1.0;\n    float _13935 = 1.0;\n    float _13936 = 1.0;\n    float _13937 = 0.0;\n    float _13938 = 0.0;\n    vec3 _13939 = vec3(1.0, 0.0, 0.0);\n    vec3 _13940 = vec3(0.0, 0.0, 1.0);\n    float _13941 = 1.0;\n    float _13942 = 1.0;\n    bool _13943 = false;\n    float _13944 = 0.0;\n    vec3 _13945 = vec3(1.0, 0.0, 0.0);\n    float _13946 = 0.0;\n    float _13947 = 0.0;\n    vec3 _13948 = vec3(1.0);\n    float _13949 = 0.0;\n    float _7026 = clamp(s.specular, 0.0, 1.0);\n    float _7030 = clamp(s.ior, 1.0, 3.0);\n    bool _7035 = (_7026 != 1.0) || (_7030 != 1.5);\n    bool _7043;\n    if (!_7035)\n    {\n        _7043 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _7043 = _7035;\n    }\n    if (_7043)\n    {\n        float _7051 = (_7030 - 1.0) / (_7030 + 1.0);\n        f0 = mix(min(vec3(_7051 * _7051) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _7026, s.albedo, vec3(metallic));\n        _13923 = mix(_7026, 1.0, metallic);\n        _13922 = true;\n    }\n    float _7078 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_7078 > 0.0)\n    {\n        float _7086 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13926 = _7078;\n        _13927 = _7086;\n        float _7093 = _7086 * _7086;\n        _13928 = _7093;\n        _13929 = _7093 * _7093;\n        float _7105 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13931 = _7105;\n        _13924 = 1.0 - (_7078 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _7105, 0.0, 1.0), 5.0))));\n        _13922 = true;\n    }\n    vec3 _7124 = max(s.sheen_color, vec3(0.0));\n    float _7133 = max(_7124.x, max(_7124.y, _7124.z));\n    if (_7133 > 0.0)\n    {\n        float _7141 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13932 = true;\n        _13933 = _7124;\n        _13934 = _7141;\n        _13935 = _7141 * _7141;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7141;\n        float _7158 = fa_sheen_albedo(param, param_1);\n        _13937 = _7158;\n        _13936 = 1.0 - min(_7133 * _7158, 1.0);\n        _13922 = true;\n    }\n    _13925 = _13924 * _13936;\n    float _7177 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_7177 != 0.0)\n    {\n        vec3 _7192 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _7192;\n        if (dot(_7192, _7192) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7204 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_7204.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7204.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7204.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7208 = t;\n        vec3 _7209 = normalize(_7208);\n        t = _7209;\n        vec3 _7234 = normalize((_7209 * cos(s.anisotropy_rotation)) + ((cross(n, _7209) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _13939 = _7234;\n        _13940 = cross(n, _7234);\n        float _7244 = roughness * roughness;\n        float _7250 = mix(_7244, 1.0, _7177 * _7177);\n        bool _7252 = _7177 > 0.0;\n        _13941 = _7252 ? _7250 : _7244;\n        _13942 = _7252 ? _7244 : _7250;\n        _13938 = _7177;\n        _13922 = true;\n    }\n    float _7269 = clamp(s.hair, 0.0, 1.0);\n    if (_7269 > 0.0)\n    {\n        vec3 _7284 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _7284;\n        if (dot(_7284, _7284) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7295 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_7295.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7295.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7295.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7299 = t_1;\n        vec3 _7300 = normalize(_7299);\n        t_1 = _7300;\n        vec3 _7309 = cross(n, _7300) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13945 = normalize((t_1 * s.hair_flow.x) + (_7309 * s.hair_flow.y));\n        }\n        else\n        {\n            _13945 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7309 * sin(s.anisotropy_rotation)));\n        }\n        _13943 = true;\n        _13944 = _7269;\n        _13946 = clamp(s.hair_shift, -1.0, 1.0);\n        _13947 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13948 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _13949 = clamp(s.hair_wrap, 0.0, 1.0) * _7269;\n        _13922 = true;\n    }\n    return FaLayers(_13922, _13923, _13924, _13925, _13926, _13927, _13928, _13929, i.world_normal, _13931, _13932, _13933, _13934, _13935, _13936, _13937, _13938, _13939, _13940, _13941, _13942, _13943, _13944, _13945, _13946, _13947, _13948, _13949);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6832 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6835 = _6832.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6835 * _6835, exp2((-9.27999973297119140625) * ndv)) * _6835) + _6832.y)) + _6832.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6267 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6274 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6281 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6287 = dot(bx.xyz, d);\n    float _6291 = dot(by.xyz, d);\n    float _6295 = dot(bz.xyz, d);\n    float _6301;\n    if (_6287 > 9.9999999747524270787835121154785e-07)\n    {\n        _6301 = (1.0 - _6267) / _6287;\n    }\n    else\n    {\n        float _6315;\n        if (_6287 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6315 = ((-1.0) - _6267) / _6287;\n        }\n        else\n        {\n            _6315 = 1000000015047466219876688855040.0;\n        }\n        _6301 = _6315;\n    }\n    float tx = _6301;\n    float _6332;\n    if (_6291 > 9.9999999747524270787835121154785e-07)\n    {\n        _6332 = (1.0 - _6274) / _6291;\n    }\n    else\n    {\n        float _6345;\n        if (_6291 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6345 = ((-1.0) - _6274) / _6291;\n        }\n        else\n        {\n            _6345 = 1000000015047466219876688855040.0;\n        }\n        _6332 = _6345;\n    }\n    float ty = _6332;\n    float _6361;\n    if (_6295 > 9.9999999747524270787835121154785e-07)\n    {\n        _6361 = (1.0 - _6281) / _6295;\n    }\n    else\n    {\n        float _6374;\n        if (_6295 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6374 = ((-1.0) - _6281) / _6295;\n        }\n        else\n        {\n            _6374 = 1000000015047466219876688855040.0;\n        }\n        _6361 = _6374;\n    }\n    float _6386 = tx;\n    float _6389 = (_6386 > 0.0) ? _6386 : 1000000015047466219876688855040.0;\n    tx = _6389;\n    float _6390 = ty;\n    float _6393 = (_6390 > 0.0) ? _6390 : 1000000015047466219876688855040.0;\n    ty = _6393;\n    float _6403 = min(_6389, min(_6393, (_6361 > 0.0) ? _6361 : 1000000015047466219876688855040.0));\n    if (_6403 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6419 = (fa_world_pos + (d * _6403)) - posw.xyz;\n    vec3 _6424;\n    if (dot(_6419, _6419) > 1.0000000133514319600180897396058e-10)\n    {\n        _6424 = normalize(_6419);\n    }\n    else\n    {\n        _6424 = d;\n    }\n    return _6424;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _6100;\n    if (lv == 0)\n    {\n        _6100 = 0.0;\n    }\n    else\n    {\n        _6100 = res + 2.0;\n    }\n    float _6110;\n    if (lv == 0)\n    {\n        _6110 = 0.0;\n    }\n    else\n    {\n        _6110 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_6100, _6110)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _6156;\n    if (res > 64.5)\n    {\n        _6156 = 5.0;\n    }\n    else\n    {\n        _6156 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6171 = clamp(rough, 0.0, 1.0) * (_6156 - 1.0);\n    int _6178 = int(min(floor(_6171), _6156 - 2.0));\n    float _6183 = _6171 - float(_6178);\n    vec3 param = d;\n    vec2 _6187 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6178;\n    vec2 param_4 = _6187;\n    vec3 _6197 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6183 < 0.00200000009499490261077880859375)\n    {\n        return _6197;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6178 + 1;\n    vec2 param_8 = _6187;\n    return mix(_6197, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_6183));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6450 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6454 = _6450 > 0.0005000000237487256526947021484375;\n    bool _6460;\n    if (_6454)\n    {\n        _6460 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6460 = _6454;\n    }\n    if (_6460)\n    {\n        float _6466 = rough * rough;\n        float _6495 = 0.60000002384185791015625 * _6466;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6466)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6495, 0.0500000007450580596923828125 + _6495, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6466 * 0.60000002384185791015625)) * _6450;\n    }\n    vec4 _6559;\n    vec4 _6580;\n    vec4 _6594;\n    vec4 _6608;\n    vec4 _6622;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6450;\n        bool _6549;\n        if (_6454)\n        {\n            _6549 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6549 = _6454;\n        }\n        bool run = _6549;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6559 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6559 = fa_mesh_fs_params[47];\n            }\n            origin = _6559.xy;\n            res = _6559.z;\n            wgt = _6559.w;\n            run = _6559.w > 0.0;\n            if (t == 1)\n            {\n                _6580 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6580 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6594 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6594 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6608 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6608 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6622 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6622 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6580;\n                vec4 param_2 = _6594;\n                vec4 param_3 = _6608;\n                vec4 param_4 = _6622;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _7388 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7388, _7388) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_7388), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7416;\n            if (L.aniso >= 0.0)\n            {\n                _7416 = L.b;\n            }\n            else\n            {\n                _7416 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7416, v), _7416), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7447 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7447.x) + (vec3(L.f90) * _7447.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7517 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7517.x) + _7517.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _7568 = clamp(s.metallic, 0.0, 1.0);\n    float _7572 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _7583 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _7583;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _7568;\n    float param_5 = _7572;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_7568));\n    FaLayers _7600 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _7600;\n    vec3 param_8 = _7583;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _7572;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7894;\n    if (fa_lm.z > 0.5)\n    {\n        _7894 = 0.0;\n    }\n    else\n    {\n        _7894 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _7910 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_7894 >= 1.0) && (!_7910))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _7925 = fa_light_texel(param_1);\n    bool _7940;\n    if (_7910)\n    {\n        _7940 = (int(_7925.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _7940 = _7910;\n    }\n    if (_7940)\n    {\n        return 0.0;\n    }\n    bool _7945 = _7894 < 1.0;\n    bool _7951;\n    if (_7945)\n    {\n        _7951 = _7925.w > 0.5;\n    }\n    else\n    {\n        _7951 = _7945;\n    }\n    return _7951 ? _7894 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1338 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1351 = (c - (ru * hx)) - p;\n        vec3 _1357 = ru * (2.0 * hx);\n        float _1363 = max(dot(_1357, _1357), 9.9999999392252902907785028219223e-09);\n        float _1367 = dot(_1351, _1357);\n        float t = clamp((-_1367) / _1363, 0.0, 1.0);\n        if (_1338)\n        {\n            float _1382 = dot(r, _1357);\n            float _1388 = _1363 - (_1382 * _1382);\n            if (abs(_1388) > (9.9999997473787516355514526367188e-06 * _1363))\n            {\n                t = clamp(((dot(r, _1351) * _1382) - _1367) / _1388, 0.0, 1.0);\n            }\n        }\n        return (p + _1351) + (_1357 * t);\n    }\n    vec3 q = p;\n    float _1420 = dot(r, axis);\n    bool _1427;\n    if (_1338)\n    {\n        _1427 = abs(_1420) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1427 = _1338;\n    }\n    if (_1427)\n    {\n        float _1437 = dot(c - p, axis) / _1420;\n        if (_1437 > 0.0)\n        {\n            q = p + (r * _1437);\n        }\n    }\n    vec3 _1450 = q - c;\n    vec2 xy = vec2(dot(_1450, ru), dot(_1450, uu));\n    if (shape > 0.5)\n    {\n        float _1465 = length(xy);\n        if (_1465 > hx)\n        {\n            xy *= (hx / _1465);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1258 = dot(d, right);\n    float _1262 = dot(d, up);\n    float _1273;\n    if (((_1258 * _1258) + (_1262 * _1262)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1273 = atan(_1262, _1258) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1273 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1273 - floor(_1273)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _964 = abs(d);\n    float _966 = _964.x;\n    float _968 = _964.y;\n    bool _969 = _966 >= _968;\n    bool _977;\n    if (_969)\n    {\n        _977 = _966 >= _964.z;\n    }\n    else\n    {\n        _977 = _969;\n    }\n    int _978;\n    if (_977)\n    {\n        _978 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _991;\n        if (_968 >= _964.z)\n        {\n            _991 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _991 = (d.z > 0.0) ? 4 : 5;\n        }\n        _978 = _991;\n    }\n    return _978;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nvec3 fa_cloud_shadow(vec4 e, vec2 centre, vec3 p, vec3 l)\n{\n    vec2 _1184 = ((p.xz - ((l.xz / vec2(max(l.y, 0.07999999821186065673828125))) * p.y)) * vec2(e.w, -e.w)) + vec2(0.5);\n    vec2 _1197 = abs(_1184 - ((centre * vec2(e.w, -e.w)) + vec2(0.5)));\n    float _1203 = floor(e.z * 0.000244140625);\n    vec2 param = vec2(e.z - (_1203 * 4096.0), _1203);\n    vec2 param_1 = fract(_1184);\n    return mix(mix(fa_cookie_sample(param, param_1), vec3(e.x), vec3(clamp((max(_1197.x, _1197.y) - 0.4199999868869781494140625) * 12.5, 0.0, 1.0))), vec3(1.0), vec3(clamp((p.y - e.y) * 0.0024999999441206455230712890625, 0.0, 1.0)));\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1503 = fa_light_base(param);\n    bool _1507 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1503;\n    vec4 _1511 = fa_light_texel(param_1);\n    int param_2 = _1503 + 1;\n    vec4 _1516 = fa_light_texel(param_2);\n    float _1519 = _1516.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1529 = _1507 && (_1519 > 2.5);\n    fa_light_is_area = _1529;\n    bool _1531 = _1519 < 0.5;\n    vec3 l;\n    if (_1531)\n    {\n        l = normalize(_1511.xyz);\n        if (_1507)\n        {\n            int param_3 = _1503 + 6;\n            vec4 _1545 = fa_light_texel(param_3);\n            float _1547 = _1545.z;\n            if (_1547 > 0.5)\n            {\n                int param_4 = _1503 + 4;\n                vec4 _1555 = fa_light_texel(param_4);\n                int param_5 = _1503 + 5;\n                vec4 _1560 = fa_light_texel(param_5);\n                bool _1581 = _1547 < 1.5;\n                bool _1588;\n                if (!_1581)\n                {\n                    _1588 = _1547 > 2.5;\n                }\n                else\n                {\n                    _1588 = _1581;\n                }\n                if (_1588)\n                {\n                    vec2 param_6 = _1545.xy;\n                    vec2 param_7 = fract(vec2(dot(world_pos, _1555.xyz) * _1555.w, (-dot(world_pos, _1560.xyz)) * _1560.w) + vec2(0.5));\n                    fa_light_tint = fa_cookie_sample(param_6, param_7);\n                }\n                if (_1547 > 1.5)\n                {\n                    int param_8 = _1503 + 7;\n                    int param_9 = _1503 + 2;\n                    vec4 param_10 = fa_light_texel(param_8);\n                    vec2 param_11 = vec2(_1545.w, fa_light_texel(param_9).w);\n                    vec3 param_12 = world_pos;\n                    vec3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13);\n                }\n            }\n        }\n    }\n    else\n    {\n        vec3 _1628 = _1511.xyz;\n        vec3 _1630 = _1628 - world_pos;\n        vec3 to_light = _1630;\n        float _1633 = length(_1630);\n        float reach = _1633;\n        bool front = true;\n        if (_1529)\n        {\n            int param_14 = _1503 + 7;\n            reach = max(_1633 - fa_light_texel(param_14).w, 0.0);\n            int param_15 = _1503 + 4;\n            vec4 _1656 = fa_light_texel(param_15);\n            int param_16 = _1503 + 5;\n            vec4 _1661 = fa_light_texel(param_16);\n            int param_17 = _1503 + 6;\n            vec4 _1666 = fa_light_texel(param_17);\n            float _1667 = _1666.w;\n            int param_18 = _1503 + 2;\n            vec3 _1674 = normalize(fa_light_texel(param_18).xyz);\n            bool _1676 = _1667 > 1.5;\n            bool _1684;\n            if (!_1676)\n            {\n                _1684 = dot(_1674, to_light) < 0.0;\n            }\n            else\n            {\n                _1684 = _1676;\n            }\n            front = _1684;\n            vec3 r = vec3(0.0);\n            bool _1690 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1701;\n            if (_1690)\n            {\n                _1701 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1701 = _1690;\n            }\n            vec4 _1702;\n            if (_1701)\n            {\n                _1702 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1702 = fa_mesh_fs_params[0];\n            }\n            vec3 _1715 = _1702.xyz - world_pos;\n            bool _1719 = dot(n, n) > 0.5;\n            bool _1727;\n            if (_1719)\n            {\n                _1727 = dot(_1715, _1715) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1727 = _1719;\n            }\n            if (_1727)\n            {\n                r = reflect(-normalize(_1715), normalize(n));\n            }\n            vec3 param_19 = _1628;\n            vec3 param_20 = _1674;\n            vec3 param_21 = _1656.xyz;\n            vec3 param_22 = _1661.xyz;\n            float param_23 = _1656.w;\n            float param_24 = _1661.w;\n            float param_25 = _1667;\n            vec3 param_26 = world_pos;\n            vec3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1763 = length(to_light);\n        dist = _1763;\n        l = to_light / vec3(max(_1763, 9.9999997473787516355514526367188e-05));\n        float _1777 = reach / max(_1511.w, 0.001000000047497451305389404296875);\n        float _1783 = clamp(1.0 - (_1777 * _1777), 0.0, 1.0);\n        float _1785;\n        if (front)\n        {\n            _1785 = _1783 * _1783;\n        }\n        else\n        {\n            _1785 = 0.0;\n        }\n        atten = _1785;\n        bool _1796 = _1519 < 2.5;\n        if ((_1519 > 1.5) && _1796)\n        {\n            int param_28 = _1503 + 2;\n            vec4 _1804 = fa_light_texel(param_28);\n            float _1814 = _1804.w;\n            int param_29 = _1503 + 3;\n            vec4 _1819 = fa_light_texel(param_29);\n            float _1820 = _1819.x;\n            float cos_inner = _1820;\n            if (_1820 > 1.5)\n            {\n                cos_inner = mix(_1814, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1814, cos_inner, dot(-l, normalize(_1804.xyz)));\n        }\n        if (_1507 && (_1519 < 1.5))\n        {\n            int param_30 = _1503 + 6;\n            vec4 _1844 = fa_light_texel(param_30);\n            if (_1844.z > 0.5)\n            {\n                vec3 _1852 = -to_light;\n                int param_31 = _1503 + 4;\n                int param_32 = _1503 + 5;\n                vec3 _1866 = fa_light_texel(param_31).xyz;\n                vec3 _1870 = fa_light_texel(param_32).xyz;\n                vec3 _1879 = vec3(dot(_1852, _1866), dot(_1852, _1870), dot(_1852, cross(_1866, _1870)));\n                vec3 param_33 = _1879;\n                int _1883 = fa_cube_face(param_33);\n                int param_34 = _1883;\n                vec3 param_35;\n                vec3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                vec2 _1910 = vec2(dot(_1879, cross(param_35, param_36)), dot(_1879, param_36)) / vec2(max(dot(_1879, param_35), 9.9999997473787516355514526367188e-05));\n                int _1914 = _1883 / 3;\n                vec2 param_37 = _1844.xy + (vec2(float(_1883 - (_1914 * 3)), float(_1914)) * 256.0);\n                vec2 param_38 = vec2(0.5 + (0.5 * _1910.x), 0.5 - (0.5 * _1910.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38);\n            }\n            int param_39 = _1503 + 7;\n            vec4 _1944 = fa_light_texel(param_39);\n            if (_1944.z > 0.5)\n            {\n                int param_40 = _1503 + 2;\n                int param_41 = _1503 + 4;\n                int param_42 = _1503 + 5;\n                vec2 param_43 = _1944.xy;\n                vec3 param_44 = -l;\n                vec3 param_45 = normalize(fa_light_texel(param_40).xyz);\n                vec3 param_46 = fa_light_texel(param_41).xyz;\n                vec3 param_47 = fa_light_texel(param_42).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47);\n            }\n        }\n        else\n        {\n            if (_1507 && _1796)\n            {\n                int param_48 = _1503 + 6;\n                vec4 _1991 = fa_light_texel(param_48);\n                int param_49 = _1503 + 7;\n                vec4 _1996 = fa_light_texel(param_49);\n                bool _1999 = _1991.z > 0.5;\n                bool _2006;\n                if (!_1999)\n                {\n                    _2006 = _1996.z > 0.5;\n                }\n                else\n                {\n                    _2006 = _1999;\n                }\n                if (_2006)\n                {\n                    int param_50 = _1503 + 2;\n                    vec4 _2013 = fa_light_texel(param_50);\n                    vec3 _2017 = normalize(_2013.xyz);\n                    int param_51 = _1503 + 4;\n                    vec4 _2022 = fa_light_texel(param_51);\n                    int param_52 = _1503 + 5;\n                    vec4 _2027 = fa_light_texel(param_52);\n                    if (_1999)\n                    {\n                        vec3 _2035 = -to_light;\n                        float _2042 = _2013.w;\n                        float _2058 = 0.5 / max(dot(_2035, _2017) * (sqrt(max(1.0 - (_2042 * _2042), 0.0)) / max(_2042, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_53 = _1991.xy;\n                        vec2 param_54 = vec2(0.5 + (dot(_2035, _2022.xyz) * _2058), 0.5 - (dot(_2035, _2027.xyz) * _2058));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54);\n                    }\n                    if (_1996.z > 0.5)\n                    {\n                        vec2 param_55 = _1996.xy;\n                        vec3 param_56 = -l;\n                        vec3 param_57 = _2017;\n                        vec3 param_58 = _2022.xyz;\n                        vec3 param_59 = _2027.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _13910 = _1516.xyz * atten;\n    if (_1507)\n    {\n        _13910 *= fa_light_tint;\n    }\n    int _2126;\n    if (_1531)\n    {\n        _2126 = 0;\n    }\n    else\n    {\n        _2126 = ((_1519 > 1.5) && (_1519 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _13910, atten, 1.0, dist, _2126);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5518 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5525 = texelFetch(fa_screen_tex_fa_shadow_smp, _5518, 0);\n    bool _5528 = _5525.w > 0.5;\n    bool _5538;\n    if (_5528)\n    {\n        _5538 = abs(d - _5525.x) <= tol;\n    }\n    else\n    {\n        _5538 = _5528;\n    }\n    if (_5538)\n    {\n        best = min(best, mod(floor(_5525.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5518;\n    }\n    return best;\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3715 = int(face.y + 0.5);\n    int _3726 = 32 >> _3715;\n    int _3729 = 32 >> ((want < _3715) ? _3715 : want);\n    int n = _3729;\n    vec2 _3741 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3753 = ivec2(clamp(floor(_3741 * float(_3729)), vec2(0.0), vec2(float(_3729 - 1))));\n    ivec2 page = _3753;\n    int _3771 = (((((_3726 * _3726) - (_3729 * _3729)) * 4) / 3) + (_3753.y * _3729)) + _3753.x;\n    int param = int(face.x + 0.5) + (_3771 >> 2);\n    vec4 _3781 = fa_light_texel(param);\n    int _3784 = _3771 & 3;\n    float _3788;\n    if (_3784 == 0)\n    {\n        _3788 = _3781.x;\n    }\n    else\n    {\n        float _3796;\n        if (_3784 == 1)\n        {\n            _3796 = _3781.y;\n        }\n        else\n        {\n            float _3804;\n            if (_3784 == 2)\n            {\n                _3804 = _3781.z;\n            }\n            else\n            {\n                _3804 = _3781.w;\n            }\n            _3796 = _3804;\n        }\n        _3788 = _3796;\n    }\n    if (_3788 < 0.5)\n    {\n        return -1;\n    }\n    int _3823 = int(_3788 + 0.5);\n    int _3827 = (_3823 >> 14) & 15;\n    int _3829 = 32 >> _3827;\n    n = _3829;\n    float _3832 = float(_3829);\n    page = ivec2(clamp(floor(_3741 * _3832), vec2(0.0), vec2(float(_3829 - 1))));\n    int _3844 = (_3823 & 16383) - 1;\n    int _3849 = int(fa_shadows[44].w + 0.5);\n    float _3860 = ((2.0 * face.z) * q.z) / (_3832 * 128.0);\n    float _3865;\n    if (biases.y > 0.0)\n    {\n        _3865 = biases.y;\n    }\n    else\n    {\n        _3865 = 1.5 * _3860;\n    }\n    vec3 _3879 = q + (dq * _3865);\n    float _3887 = _3879.z;\n    int _3907 = _3844 / _3849;\n    vec2 _3917 = vec2(float(_3844 - (_3907 * _3849)), float(_3907)) * 136.0;\n    uv = ((_3917 + vec2(4.0)) + clamp(((((_3879.xy / vec2((2.0 * face.z) * max(_3887, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3917 + vec2(0.5)) / fa_shadows[46].xy, (_3917 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3947;\n    if (biases.x > 0.0)\n    {\n        _3947 = biases.x;\n    }\n    else\n    {\n        _3947 = 1.5 * _3860;\n    }\n    z = vec4(_3887 - (_3947 * (1.0 + (0.5 * biases.z))), _3860, (_3860 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3823 >> 18);\n    return _3827;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2928 = fa_shadow_depth(param, param_1);\n    float _2932;\n    if (conv.x < 0.5)\n    {\n        _2932 = _2928;\n    }\n    else\n    {\n        _2932 = (conv.y * conv.z) / (conv.z - (_2928 * (conv.z - conv.y)));\n    }\n    return _2932;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2830;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2830 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2830 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2830, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2978 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2984 = vec2(cos(_2978), sin(_2978));\n    vec2 dir = _2984;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2993;\n        if (k < 0.0)\n        {\n            _2993 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2993 = k;\n        }\n        float _3016 = clamp((_2993 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _3034 = sqrt((float(i) + 0.5) * 0.0625) * _3016;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _3034));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _3048 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_3048 < (zr - (_3034 * plane)))\n            {\n                sum += _3048;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _3076 = sum / cnt;\n        float _3086;\n        if (k < 0.0)\n        {\n            _3086 = (-k) / max(_3076, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _3086 = k;\n        }\n        fa_shadow_want = ((max(zr - _3076, 0.0) * unit) * _3086) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2984;\n    }\n    float lit = 0.0;\n    int _3120 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3120; i_1++)\n    {\n        float _3139 = sqrt((float(i_1) + 0.5) / float(_3120)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _3139));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_3139 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3120);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3981 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3988;\n    if (!_3981)\n    {\n        _3988 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3988 = _3981;\n    }\n    if (_3988)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _4001 = fa_light_texel(param);\n    float _4002 = _4001.x;\n    if (_4002 < 0.0)\n    {\n        return 1.0;\n    }\n    int _4011 = int(_4002 + 0.5);\n    int param_1 = _4011;\n    vec4 _4015 = fa_light_texel(param_1);\n    int param_2 = _4011 + 1;\n    vec4 _4020 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _4023 = _4015.y;\n    if (_4023 > 0.0)\n    {\n        float _4040 = 1.0 - smoothstep(0.75 * _4023, _4023, length(world - fa_shadows[27].xyz));\n        fade = _4040;\n        if (_4040 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _4048 = _4015.x;\n    bool _4049 = _4048 > 2.5;\n    int face = 0;\n    bool _4053 = _4048 > 3.5;\n    bool _4065;\n    if (!_4053)\n    {\n        bool _4058 = !_4049;\n        bool _4064;\n        if (_4058)\n        {\n            _4064 = _4048 > 1.5;\n        }\n        else\n        {\n            _4064 = _4058;\n        }\n        _4065 = _4064;\n    }\n    else\n    {\n        _4065 = _4053;\n    }\n    if (_4065)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4079 = clamp(dot(n, l), 0.0, 1.0);\n    float _4085 = sqrt(1.0 - (_4079 * _4079));\n    int _4090 = int(_4015.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_4049)\n    {\n        int param_4 = _4011 + 2;\n        vec4 _4109 = fa_light_texel(param_4);\n        int param_5 = (_4011 + 3) + face;\n        vec4 _4116 = fa_light_texel(param_5);\n        if (_4116.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _4127 = world - lpos;\n        vec3 axis;\n        if (_4053)\n        {\n            int param_6 = face;\n            vec3 param_7 = _4127;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4085;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _4011 + 4;\n            vec3 _4157 = fa_light_texel(param_12).xyz;\n            int param_13 = _4011 + 5;\n            vec3 _4163 = fa_light_texel(param_13).xyz;\n            int param_14 = _4011 + 6;\n            vec3 _4169 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_4127, _4157), dot(_4127, _4163), dot(_4127, _4169));\n            vec3 _4189 = vec3(dot(n, _4157), dot(n, _4163), dot(n, _4169));\n            axis = _4189;\n            dq = _4189 * _4085;\n        }\n        planes = _4109.xy;\n        bool _4199 = q.z < _4109.x;\n        bool _4208;\n        if (!_4199)\n        {\n            _4208 = q.z > planes.y;\n        }\n        else\n        {\n            _4208 = _4199;\n        }\n        bool _4221;\n        if (!_4208)\n        {\n            _4221 = abs(q.x) > (_4109.w * q.z);\n        }\n        else\n        {\n            _4221 = _4208;\n        }\n        bool _4234;\n        if (!_4221)\n        {\n            _4234 = abs(q.y) > (_4109.w * q.z);\n        }\n        else\n        {\n            _4234 = _4221;\n        }\n        if (_4234)\n        {\n            return 1.0;\n        }\n        float _4241 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_4020.xy, min(sqrt(1.0 - (_4241 * _4241)) / max(abs(dot(n, _4127)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_4116.xy, _4109.w, 0.0);\n        int _4314 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_4109.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _4020.z)), int(_4116.z + 0.5), 5);\n        own = _4314;\n        bool _4319 = (_4090 == 2) && (_4314 < 5);\n        wide = _4319;\n        tries = _4319 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4328 = (_4011 + 2) + (face * 6);\n        int param_15 = _4328;\n        int param_16 = _4328 + 1;\n        int param_17 = _4328 + 3;\n        vec4 _4342 = fa_light_texel(param_17);\n        int param_18 = _4328 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4328 + 5;\n        vec4 _4351 = fa_light_texel(param_19);\n        float _4363 = _4351.x * max(dot(_4342, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4380 = clamp(dot(n, _4342.xyz), -1.0, 1.0);\n        float _4399 = min(sqrt(1.0 - (_4380 * _4380)) / max(abs(dot(n, world - lpos)) / max(dot(_4342, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4402 = _4020.y;\n        float _4404;\n        if (_4402 > 0.0)\n        {\n            _4404 = _4402;\n        }\n        else\n        {\n            _4404 = 1.5 * _4363;\n        }\n        vec4 _4424 = vec4(world + (n * (_4404 * _4085)), 1.0);\n        float _4428 = dot(_4342, _4424);\n        if (_4428 < _4351.y)\n        {\n            return 1.0;\n        }\n        vec2 _4445 = vec2(dot(fa_light_texel(param_15), _4424), dot(fa_light_texel(param_16), _4424)) / vec2(_4428);\n        uv = _4445;\n        bool _4450 = _4445.x < rect.x;\n        bool _4459;\n        if (!_4450)\n        {\n            _4459 = uv.x > rect.z;\n        }\n        else\n        {\n            _4459 = _4450;\n        }\n        bool _4468;\n        if (!_4459)\n        {\n            _4468 = uv.y < rect.y;\n        }\n        else\n        {\n            _4468 = _4459;\n        }\n        bool _4477;\n        if (!_4468)\n        {\n            _4477 = uv.y > rect.w;\n        }\n        else\n        {\n            _4477 = _4468;\n        }\n        if (_4477)\n        {\n            return 1.0;\n        }\n        float _4483 = _4020.x;\n        float _4485;\n        if (_4483 > 0.0)\n        {\n            _4485 = _4483;\n        }\n        else\n        {\n            _4485 = 1.5 * _4363;\n        }\n        z = vec4(_4428 - (_4485 * (1.0 + (0.5 * _4399))), _4363, (_4363 * min(_4399, 3.0)) * 0.5, 0.0);\n        planes = _4351.yz;\n    }\n    float s = -1.0;\n    int _4525;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4557;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_4049)\n        {\n            if (wide)\n            {\n                _4525 = min((own + 2), 5);\n            }\n            else\n            {\n                _4525 = own;\n            }\n            int param_20 = _4525;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4546 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4546;\n            if (_4546 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4557 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4557 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _4090;\n        float param_37 = _4015.w;\n        float param_38 = _4557;\n        float _4600 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4600 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4600;\n        if (_4049)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4620;\n    if (s < 0.0)\n    {\n        _4620 = 1.0;\n    }\n    else\n    {\n        _4620 = mix(1.0, s, fade);\n    }\n    return _4620;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5558 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5564;\n    if (_5558)\n    {\n        _5564 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5564 = _5558;\n    }\n    bool _5570;\n    if (_5564)\n    {\n        _5570 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5570 = _5564;\n    }\n    if (_5570)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5582 = fa_light_texel(param);\n        float _5583 = _5582.z;\n        if (_5583 > 0.5)\n        {\n            traced = true;\n            float _5596 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5601 = fa_rt_slope;\n            float _5602 = ((0.00200000009499490261077880859375 * _5596) + 0.00999999977648258209228515625) + _5601;\n            vec4 _5608 = vec4(world, 1.0);\n            float _5613 = dot(fa_mesh_fs_params[28], _5608);\n            if (_5613 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5630 = vec2(dot(fa_mesh_fs_params[26], _5608), dot(fa_mesh_fs_params[27], _5608)) / vec2(_5613);\n                float _5635 = (_5630.x * 0.5) + 0.5;\n                float _5639;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5639 = (_5630.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5639 = 0.5 - (_5630.y * 0.5);\n                }\n                bool _5655 = _5635 >= 0.0;\n                bool _5661;\n                if (_5655)\n                {\n                    _5661 = _5635 < 1.0;\n                }\n                else\n                {\n                    _5661 = _5655;\n                }\n                bool _5667;\n                if (_5661)\n                {\n                    _5667 = _5639 >= 0.0;\n                }\n                else\n                {\n                    _5667 = _5661;\n                }\n                bool _5673;\n                if (_5667)\n                {\n                    _5673 = _5639 < 1.0;\n                }\n                else\n                {\n                    _5673 = _5667;\n                }\n                if (_5673)\n                {\n                    ivec2 _5680 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5691 = clamp(ivec2(vec2(_5635, _5639) * fa_mesh_fs_params[24].zw), ivec2(0), _5680 - ivec2(1));\n                    bool _5694 = _5583 < 1.5;\n                    float _5695;\n                    if (_5694)\n                    {\n                        _5695 = 1.0;\n                    }\n                    else\n                    {\n                        _5695 = (_5583 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5709 = texelFetch(fa_screen_tex_fa_shadow_smp, _5691, 0);\n                    bool _5712 = _5709.w > 0.5;\n                    bool _5722;\n                    if (_5712)\n                    {\n                        _5722 = abs(_5596 - _5709.x) <= _5602;\n                    }\n                    else\n                    {\n                        _5722 = _5712;\n                    }\n                    if (_5722)\n                    {\n                        best = mod(floor(_5709.z / _5695), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5691;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5691 + ivec2(-1);\n                        ivec2 param_2 = _5680;\n                        float param_3 = _5596;\n                        float param_4 = _5602;\n                        float param_5 = _5695;\n                        float param_6 = best;\n                        float _5747 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5747;\n                        ivec2 param_7 = _5691 + ivec2(0, -1);\n                        ivec2 param_8 = _5680;\n                        float param_9 = _5596;\n                        float param_10 = _5602;\n                        float param_11 = _5695;\n                        float param_12 = _5747;\n                        float _5762 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5762;\n                        ivec2 param_13 = _5691 + ivec2(1, -1);\n                        ivec2 param_14 = _5680;\n                        float param_15 = _5596;\n                        float param_16 = _5602;\n                        float param_17 = _5695;\n                        float param_18 = _5762;\n                        float _5777 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5777;\n                        ivec2 param_19 = _5691 + ivec2(-1, 0);\n                        ivec2 param_20 = _5680;\n                        float param_21 = _5596;\n                        float param_22 = _5602;\n                        float param_23 = _5695;\n                        float param_24 = _5777;\n                        float _5792 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5792;\n                        ivec2 param_25 = _5691 + ivec2(1, 0);\n                        ivec2 param_26 = _5680;\n                        float param_27 = _5596;\n                        float param_28 = _5602;\n                        float param_29 = _5695;\n                        float param_30 = _5792;\n                        float _5807 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5807;\n                        ivec2 param_31 = _5691 + ivec2(-1, 1);\n                        ivec2 param_32 = _5680;\n                        float param_33 = _5596;\n                        float param_34 = _5602;\n                        float param_35 = _5695;\n                        float param_36 = _5807;\n                        float _5822 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5822;\n                        ivec2 param_37 = _5691 + ivec2(0, 1);\n                        ivec2 param_38 = _5680;\n                        float param_39 = _5596;\n                        float param_40 = _5602;\n                        float param_41 = _5695;\n                        float param_42 = _5822;\n                        float _5837 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5837;\n                        ivec2 param_43 = _5691 + ivec2(1);\n                        ivec2 param_44 = _5680;\n                        float param_45 = _5596;\n                        float param_46 = _5602;\n                        float param_47 = _5695;\n                        float param_48 = _5837;\n                        float _5852 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5852;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5871 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5680.x, 0), 0);\n                        float _5875;\n                        if (_5694)\n                        {\n                            _5875 = _5871.y;\n                        }\n                        else\n                        {\n                            float _5883;\n                            if (_5583 < 2.5)\n                            {\n                                _5883 = _5871.z;\n                            }\n                            else\n                            {\n                                _5883 = _5871.w;\n                            }\n                            _5875 = _5883;\n                        }\n                        if (_5875 < 16777214.0)\n                        {\n                            float param_49 = _5875;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5902 = !traced;\n    bool _5909;\n    if (!_5902)\n    {\n        _5909 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5909 = _5902;\n    }\n    if (_5909)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5922 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5922;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2869;\n    if (i == 0)\n    {\n        _2869 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2887;\n        if (i == 1)\n        {\n            _2887 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2895;\n            if (i == 2)\n            {\n                _2895 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2895 = fa_shadows[24].w;\n            }\n            _2887 = _2895;\n        }\n        _2869 = _2887;\n    }\n    return _2869;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _3185 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _3190 = clamp(dot(n, l), 0.0, 1.0);\n    float _3196 = sqrt(1.0 - (_3190 * _3190));\n    float _3204 = min(_3196 / max(_3190, 0.20000000298023223876953125), 4.0);\n    float _3209;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3209 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3209 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _3234 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_3209 * _3196)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _3234.xy;\n    z = vec4(0.0);\n    float _3242 = _3234.x;\n    bool _3245 = _3242 < rect.x;\n    bool _3254;\n    if (!_3245)\n    {\n        _3254 = _3242 > rect.z;\n    }\n    else\n    {\n        _3254 = _3245;\n    }\n    bool _3263;\n    if (!_3254)\n    {\n        _3263 = _3234.y < rect.y;\n    }\n    else\n    {\n        _3263 = _3254;\n    }\n    bool _3272;\n    if (!_3263)\n    {\n        _3272 = _3234.y > rect.w;\n    }\n    else\n    {\n        _3272 = _3263;\n    }\n    bool _3279;\n    if (!_3272)\n    {\n        _3279 = _3234.z > 1.0;\n    }\n    else\n    {\n        _3279 = _3272;\n    }\n    if (_3279)\n    {\n        return false;\n    }\n    float _3288;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3288 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3288 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_3234.z - ((_3288 * (1.0 + (0.5 * _3204))) / _3185), fa_shadows[ci * 1 + 20].x, _3185, ((fa_shadows[ci * 1 + 20].x * min(_3204, 3.0)) * 0.5) / _3185);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3338 = fa_vsm_texel(param);\n    int _3341 = entry & 3;\n    float _3344;\n    if (_3341 == 0)\n    {\n        _3344 = _3338.x;\n    }\n    else\n    {\n        float _3352;\n        if (_3341 == 1)\n        {\n            _3352 = _3338.y;\n        }\n        else\n        {\n            float _3360;\n            if (_3341 == 2)\n            {\n                _3360 = _3338.z;\n            }\n            else\n            {\n                _3360 = _3338.w;\n            }\n            _3352 = _3360;\n        }\n        _3344 = _3352;\n    }\n    return _3344;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3387 = 0.125 * exp2(float(level));\n    float _3393 = exp2(float(got - level));\n    float _3416 = _3387 * _3393;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3387)) + vec2(0.5))) / vec2(_3393)) * _3416), _3416, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3435 = 0.125 * exp2(float(level));\n    vec2 _3444 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3435));\n    float _3446 = _3444.x;\n    bool _3447 = _3446 < 0.0;\n    bool _3454;\n    if (!_3447)\n    {\n        _3454 = _3444.y < 0.0;\n    }\n    else\n    {\n        _3454 = _3447;\n    }\n    bool _3461;\n    if (!_3454)\n    {\n        _3461 = _3446 >= 64.0;\n    }\n    else\n    {\n        _3461 = _3454;\n    }\n    bool _3468;\n    if (!_3461)\n    {\n        _3468 = _3444.y >= 64.0;\n    }\n    else\n    {\n        _3468 = _3461;\n    }\n    if (_3468)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3484 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3444)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3484.y * 64) + _3484.x;\n    float _3496 = fa_vsm_entry(param, param_1);\n    if (_3496 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3508 = (int(_3496 + 0.5) >> 14) & 15;\n    if (_3508 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3508;\n        vec2 param_4 = _3444;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3496);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3444 * _3435), _3435, _3496);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3545 = int(found.w + 0.5);\n    int _3553 = (_3545 & 16383) - 1;\n    int _3559 = int(fa_shadows[44].w + 0.5);\n    float _3563 = found.z * 0.0078125;\n    float _3568;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3568 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3568 = found.z * 0.01171875;\n    }\n    float _3581 = _3568 * b.z;\n    int _3607 = _3553 / _3559;\n    vec2 _3618 = vec2(float(_3553 - (_3607 * _3559)), float(_3607)) * 136.0;\n    uv = ((_3618 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3581)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3618 + vec2(0.5)) / fa_shadows[46].xy, (_3618 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3652 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3657;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3657 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3657 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3581)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3657 * (1.0 + (0.5 * b.w))) / _3652), _3563, _3652, ((_3563 * min(b.w, 3.0)) * 0.5) / _3652);\n    fa_vsm_fresh = float(_3545 >> 18);\n    return (_3545 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4640 = int(fa_shadows[25].x + 0.5);\n    if (_4640 < 1)\n    {\n        return 1.0;\n    }\n    bool _4649 = fa_shadows[29].y > 0.5;\n    float _4659 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4662;\n    if (_4649)\n    {\n        _4662 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4640 - 1;\n        _4662 = fa_shadow_split_at(param);\n    }\n    if (_4659 > _4662)\n    {\n        return 1.0;\n    }\n    int _4684 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4649)\n    {\n        int _4701 = int(fa_shadows[45].w + 0.5);\n        float _4716 = log2(max(((fa_shadows[45].x * _4659) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4721 = clamp(int(floor(_4716)), 0, _4701);\n        own = _4721;\n        if (((fa_shadows[25].y > 0.0) && (_4716 > 0.0)) && (_4721 < _4701))\n        {\n            t = clamp((fract(_4716) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4746 = (_4684 == 2) && (own < _4701);\n        wide = _4746;\n        int _4748;\n        if (_4746)\n        {\n            _4748 = min((own + 2), _4701);\n        }\n        else\n        {\n            _4748 = own;\n        }\n        m = _4748;\n        end = _4701 + 1;\n        tries = _4701 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4764 = _4640 > 1;\n        bool _4771;\n        if (_4764)\n        {\n            _4771 = _4659 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4771 = _4764;\n        }\n        if (_4771)\n        {\n            m = 1;\n        }\n        bool _4775 = _4640 > 2;\n        bool _4782;\n        if (_4775)\n        {\n            _4782 = _4659 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4782 = _4775;\n        }\n        if (_4782)\n        {\n            m = 2;\n        }\n        bool _4786 = _4640 > 3;\n        bool _4793;\n        if (_4786)\n        {\n            _4793 = _4659 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4793 = _4786;\n        }\n        if (_4793)\n        {\n            m = 3;\n        }\n        int _4797 = min(_4640, 4);\n        end = _4797;\n        tries = _4797;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4649)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4833 = clamp(dot(n, l), 0.0, 1.0);\n        float _4839 = sqrt(1.0 - (_4833 * _4833));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4839, min(_4839 / max(_4833, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4932;\n    int _5003;\n    float _5031;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4649)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4886 = fa_vsm_page_at(param_1, param_2);\n            float _4888 = _4886.w;\n            bool _4889 = _4888 >= 0.0;\n            has = _4889;\n            none = (_4888 > (-1.5)) && (!_4889);\n            if (_4889)\n            {\n                vec4 param_3 = _4886;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4909 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4909;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4925 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4925;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4932 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4932 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4684;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4932;\n            float _4974 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4974;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _5003 = end;\n            }\n            else\n            {\n                _5003 = m + 1;\n            }\n            m = _5003;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4649)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _5031 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _5031 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _5050 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _5031, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4659 - (fa_shadow_split_at(param_29) - _5050)) / _5050, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4649)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4649)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _5099 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4659 - (fa_shadows[24].x - _5099)) / _5099, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _5120;\n        if ((found + 1) < _4640)\n        {\n            _5120 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _5120 = 1.0;\n        }\n        s = mix(s, _5120, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5310 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5316;\n    if (_5310)\n    {\n        _5316 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5316 = _5310;\n    }\n    if (_5316)\n    {\n        float _5330 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5338 = vec4(fa_world_pos, 1.0);\n        float _5344 = dot(fa_mesh_fs_params[28], _5338);\n        if (_5344 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5363 = vec2(dot(fa_mesh_fs_params[26], _5338), dot(fa_mesh_fs_params[27], _5338)) / vec2(_5344);\n            float _5368 = (_5363.x * 0.5) + 0.5;\n            float _5372;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5372 = (_5363.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5372 = 0.5 - (_5363.y * 0.5);\n            }\n            bool _5388 = _5368 >= 0.0;\n            bool _5394;\n            if (_5388)\n            {\n                _5394 = _5368 < 1.0;\n            }\n            else\n            {\n                _5394 = _5388;\n            }\n            bool _5400;\n            if (_5394)\n            {\n                _5400 = _5372 >= 0.0;\n            }\n            else\n            {\n                _5400 = _5394;\n            }\n            bool _5406;\n            if (_5400)\n            {\n                _5406 = _5372 < 1.0;\n            }\n            else\n            {\n                _5406 = _5400;\n            }\n            if (_5406)\n            {\n                ivec2 _5422 = clamp(ivec2(vec2(_5368, _5372) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _5429 = texelFetch(fa_screen_tex_fa_shadow_smp, _5422, 0);\n                bool _5432 = _5429.w > 0.5;\n                bool _5448;\n                if (_5432)\n                {\n                    _5448 = abs(_5330 - _5429.x) <= (((0.00200000009499490261077880859375 * _5330) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5448 = _5432;\n                }\n                if (_5448)\n                {\n                    rt_hit = true;\n                    rt_vis = _5429.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5468 = texelFetch(fa_screen_tex_fa_shadow_smp, _5422 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5469 = _5468.x;\n                        if (_5469 < 16777214.0)\n                        {\n                            float param = _5469;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5482 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5482)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5495 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5495;\n    }\n    if (rt_hit)\n    {\n        float _5500;\n        if (_5482)\n        {\n            _5500 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5500 = rt_vis;\n        }\n        return _5500;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7621 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7628;\n    if (!_7621)\n    {\n        _7628 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7628 = _7621;\n    }\n    if (_7628)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7641 = fa_light_texel(param);\n    float _7642 = _7641.y;\n    float len = _7642;\n    if (_7642 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7652 = fa_mesh_fs_params[71].x > 0.0;\n    bool _7660;\n    if (_7652)\n    {\n        _7660 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _7660 = _7652;\n    }\n    vec4 _7661;\n    if (_7660)\n    {\n        _7661 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _7661 = fa_mesh_fs_params[0];\n    }\n    float _7672 = length(world - _7661.xyz);\n    float _7681 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7672);\n    if (_7681 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7687 = len;\n    float _7690 = min(_7687, 0.89999997615814208984375 * dist);\n    len = _7690;\n    float _7695 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7672);\n    float _7700 = _7695 + (0.5 * _7690);\n    vec3 _7706 = world + (gn * _7695);\n    float _7708 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7769;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7723 = (float(k) + _7708) * 0.083333335816860198974609375;\n        vec3 _7731 = _7706 + (l * (_7723 * len));\n        vec4 _7737 = vec4(_7731, 1.0);\n        float _7742 = dot(fa_mesh_fs_params[28], _7737);\n        if (_7742 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7760 = vec2(dot(fa_mesh_fs_params[26], _7737), dot(fa_mesh_fs_params[27], _7737)) / vec2(_7742);\n        float _7764 = _7760.x * 0.5;\n        float _7765 = _7764 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7769 = (_7760.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7769 = 0.5 - (_7760.y * 0.5);\n        }\n        bool _7785 = _7765 < 0.0;\n        bool _7792;\n        if (!_7785)\n        {\n            _7792 = _7765 >= 1.0;\n        }\n        else\n        {\n            _7792 = _7785;\n        }\n        bool _7799;\n        if (!_7792)\n        {\n            _7799 = _7769 < 0.0;\n        }\n        else\n        {\n            _7799 = _7792;\n        }\n        bool _7806;\n        if (!_7799)\n        {\n            _7806 = _7769 >= 1.0;\n        }\n        else\n        {\n            _7806 = _7799;\n        }\n        if (_7806)\n        {\n            break;\n        }\n        vec4 _7830 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7765, _7769) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7830.w < 0.5)\n        {\n            continue;\n        }\n        float _7848 = (dot(fa_mesh_fs_params[29].xyz, _7731) + fa_mesh_fs_params[29].w) - _7830.x;\n        if ((_7848 > _7695) && (_7848 < _7700))\n        {\n            occ = max(occ, (1.0 - (_7723 * _7723)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7765, 0.5 - _7764), min(_7769, 1.0 - _7769))));\n        }\n    }\n    return 1.0 - (occ * _7681);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8018 = fa_baked_keep(param);\n    if (_8018 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _8044 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _14078 = _8044.color;\n    float _14079 = _8044.attenuation;\n    float _14080 = _8044.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _8048 = shadow_always || fa_light_is_area;\n    bool _8055;\n    if (!_8048)\n    {\n        _8055 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _8055 = _8048;\n    }\n    bool _8064;\n    if (!_8055)\n    {\n        _8064 = dot(seen, _8044.direction) > 0.0;\n    }\n    else\n    {\n        _8064 = _8055;\n    }\n    bool _8073;\n    if (!_8064)\n    {\n        _8073 = dot(coat, _8044.direction) > 0.0;\n    }\n    else\n    {\n        _8073 = _8064;\n    }\n    bool _8080;\n    if (_8073)\n    {\n        _8080 = _8044.type == 0;\n    }\n    else\n    {\n        _8080 = _8073;\n    }\n    if (_8080 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _8044.direction;\n        float _8091 = fa_shadow_factor(param_5, param_6);\n        _14080 = _8091;\n        _14078 = (_14078 * _8091) * fa_rt_tint;\n    }\n    else\n    {\n        bool _8108;\n        if (_8073)\n        {\n            _8108 = _8044.type != 0;\n        }\n        else\n        {\n            _8108 = _8073;\n        }\n        bool _8114;\n        if (_8108)\n        {\n            _8114 = _14079 > 0.0;\n        }\n        else\n        {\n            _8114 = _8108;\n        }\n        if (_8114)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _8044.direction;\n            float _8133 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _14080 = _8133;\n            _14078 = (_14078 * _8133) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _8152;\n    if (_8073)\n    {\n        _8152 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _8152 = _8073;\n    }\n    bool _8158;\n    if (_8152)\n    {\n        _8158 = _14079 > 0.0;\n    }\n    else\n    {\n        _8158 = _8152;\n    }\n    if (_8158)\n    {\n        float _8165;\n        if (_8044.type == 0)\n        {\n            _8165 = 1000000000.0;\n        }\n        else\n        {\n            _8165 = _8044._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _8044.direction;\n        float param_18 = _8165;\n        float _8183 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _14080 *= _8183;\n        _14078 *= _8183;\n    }\n    float _8196 = _14079;\n    float _8197 = _8196 * _8018;\n    _14079 = _8197;\n    vec3 _8201 = _14078;\n    vec3 _8202 = _8201 * _8018;\n    _14078 = _8202;\n    return LightSample(_8044.direction, _8202, _8197, _14080, _8044._distance, _8044.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _5164 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _5167;\n            if (_5164 == 0)\n            {\n                _5167 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _5175;\n                if (_5164 == 1)\n                {\n                    _5175 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _5183;\n                    if (_5164 == 2)\n                    {\n                        _5183 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _5191;\n                        if (_5164 == 3)\n                        {\n                            _5191 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _5201 = bvec3(_5164 == 4);\n                            _5191 = vec3(_5201.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _5201.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _5201.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _5183 = _5191;\n                    }\n                    _5175 = _5183;\n                }\n                _5167 = _5175;\n            }\n            paint = mix(_5167, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _5223 = int(fa_shadows[25].x + 0.5);\n    float _5233 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _5236 = _5223 > 0;\n    bool _5245;\n    if (_5236)\n    {\n        int param = _5223 - 1;\n        _5245 = _5233 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5245 = _5236;\n    }\n    if (_5245)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5249 = _5223 > 1;\n        bool _5256;\n        if (_5249)\n        {\n            _5256 = _5233 > fa_shadows[24].x;\n        }\n        else\n        {\n            _5256 = _5249;\n        }\n        if (_5256)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5260 = _5223 > 2;\n        bool _5267;\n        if (_5260)\n        {\n            _5267 = _5233 > fa_shadows[24].y;\n        }\n        else\n        {\n            _5267 = _5260;\n        }\n        if (_5267)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5271 = _5223 > 3;\n        bool _5278;\n        if (_5271)\n        {\n            _5278 = _5233 > fa_shadows[24].z;\n        }\n        else\n        {\n            _5278 = _5271;\n        }\n        if (_5278)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _12096 = int(fa_pv_info.x + 0.5);\n    vec3 _12100;\n    if (_12096 == 0)\n    {\n        _12100 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _12107;\n        if (_12096 == 1)\n        {\n            _12107 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _12117 = bvec3(_12096 == 2);\n            _12107 = vec3(_12117.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _12117.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _12117.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _12100 = _12107;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _12100 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nvec4 fa_fog_slice(vec4 g0, vec4 g1, int k, vec2 s)\n{\n    int _614 = int(g0.w);\n    vec2 _628 = clamp((s * g0.xy) - vec2(0.5), vec2(0.0), g0.xy - vec2(1.0));\n    ivec2 _631 = ivec2(_628);\n    ivec2 _642 = min((_631 + ivec2(1)), (ivec2(g0.xy) - ivec2(1)));\n    vec2 _647 = _628 - vec2(_631);\n    ivec2 _673 = ivec2((k - ((k / _614) * _614)) * int(g0.x), ((k / _614) * int(g0.y)) + int(g1.w));\n    vec4 _704 = vec4(_647.x);\n    return mix(mix(texelFetch(fa_screen_tex_fa_shadow_smp, _673 + _631, 0), texelFetch(fa_screen_tex_fa_shadow_smp, _673 + ivec2(_642.x, _631.y), 0), _704), mix(texelFetch(fa_screen_tex_fa_shadow_smp, _673 + ivec2(_631.x, _642.y), 0), texelFetch(fa_screen_tex_fa_shadow_smp, _673 + _642, 0), _704), vec4(_647.y));\n}\n\nvec4 fa_fog_read(vec4 g0, vec4 g1, vec2 s, float r)\n{\n    float _750 = clamp(r, 0.0, g1.y);\n    float _755;\n    if (_750 < g1.x)\n    {\n        _755 = _750 / g1.x;\n    }\n    else\n    {\n        _755 = 1.0 + (((g0.z - 1.0) * log(_750 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _780 = g0.z - 1.0;\n    int _782 = int(clamp(floor(_755), 0.0, _780));\n    float _786;\n    if (_782 == 0)\n    {\n        _786 = 0.0;\n    }\n    else\n    {\n        _786 = g1.x * exp((g1.z * float(_782 - 1)) / _780);\n    }\n    float _824 = clamp((_750 - _786) / max((g1.x * exp((g1.z * float(_782)) / _780)) - _786, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    vec4 lo = vec4(0.0);\n    if (_782 > 0)\n    {\n        vec4 param = g0;\n        vec4 param_1 = g1;\n        int param_2 = _782 - 1;\n        vec2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    vec4 param_4 = g0;\n    vec4 param_5 = g1;\n    int param_6 = _782;\n    vec2 param_7 = s;\n    vec4 _850 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _853 = _850.w;\n    float _857 = max(_853 - lo.w, 0.0);\n    float _861;\n    if (_857 > 9.9999997473787516355514526367188e-05)\n    {\n        float _865 = -_857;\n        _861 = (1.0 - exp(_865 * _824)) / (1.0 - exp(_865));\n    }\n    else\n    {\n        _861 = _824;\n    }\n    return vec4(mix(lo.xyz, _850.xyz, vec3(_861)), exp(-mix(lo.w, _853, _824)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8669 = ivec2(frag) & ivec2(3);\n    int _8672 = _8669.x;\n    int _8675 = _8669.y;\n    int _8676 = _8675 & 1;\n    int _8689 = _8675 >> 1;\n    return (float((4 * ((2 * ((_8672 & 1) ^ _8676)) + _8676)) + ((2 * ((_8672 >> 1) ^ _8689)) + _8689)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8712 = fa_mesh_fs_params[55].z > 0.5;\n    if (_8712)\n    {\n        vec3 param = c;\n        vec3 _8717 = fa_linear_to_srgb(param);\n        c = _8717;\n    }\n    float _8722 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _8727;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _8737;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _8737 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _8737 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8737, 0.0);\n        _8727 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8727 = 0.5;\n    }\n    c = floor((c * _8722) + vec3(_8727)) / vec3(_8722);\n    if (_8712)\n    {\n        vec3 param_2 = c;\n        vec3 _8767 = fa_srgb_to_linear(param_2);\n        c = _8767;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_fog_behind = vec3(0.0);\n    fa_fog_behind_k = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _13586 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13586 = -_13586;\n    }\n    vec2 param = fa_uv;\n    vec2 _13003 = fa_retro_uv(param);\n    bool _13010 = fa_mesh_fs_params[71].x > 0.0;\n    bool _13018;\n    if (_13010)\n    {\n        _13018 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _13018 = _13010;\n    }\n    vec4 _13019;\n    if (_13018)\n    {\n        _13019 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _13019 = fa_mesh_fs_params[0];\n    }\n    vec3 _13031 = normalize(_13019.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _13586, fa_world_tangent, _13003, fa_vertex_color, _13031, gl_FrontFacing);\n    Surface _13039 = fa_standard_surface(param_2);\n    vec3 _13625 = _13039.albedo;\n    float _13626 = _13039.alpha;\n    vec3 _13627 = _13039.normal;\n    float _13628 = _13039.metallic;\n    float _13629 = _13039.roughness;\n    float _13630 = _13039.occlusion;\n    vec3 _13631 = _13039.emission;\n    float _13632 = _13039.clearcoat;\n    float _13633 = _13039.clearcoat_roughness;\n    vec3 _13634 = _13039.sheen_color;\n    float _13635 = _13039.sheen_roughness;\n    float _13636 = _13039.anisotropy;\n    float _13637 = _13039.anisotropy_rotation;\n    float _13638 = _13039.specular;\n    float _13639 = _13039.ior;\n    vec3 _13640 = _13039.specular_color;\n    float _13641 = _13039.transmission;\n    float _13642 = _13039.thickness;\n    vec3 _13643 = _13039.attenuation_color;\n    float _13644 = _13039.attenuation_distance;\n    float _13645 = _13039.hair;\n    float _13646 = _13039.hair_shift;\n    float _13647 = _13039.hair_secondary_shift;\n    vec3 _13648 = _13039.hair_secondary_color;\n    float _13649 = _13039.hair_wrap;\n    vec2 _13650 = _13039.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _13586, fa_world_tangent, _13003, fa_vertex_color, _13031, gl_FrontFacing);\n    Surface param_4 = _13039;\n    surface(param_3, param_4);\n    _13625 = param_4.albedo;\n    _13626 = param_4.alpha;\n    _13627 = param_4.normal;\n    _13628 = param_4.metallic;\n    _13629 = param_4.roughness;\n    _13630 = param_4.occlusion;\n    _13631 = param_4.emission;\n    _13632 = param_4.clearcoat;\n    _13633 = param_4.clearcoat_roughness;\n    _13634 = param_4.sheen_color;\n    _13635 = param_4.sheen_roughness;\n    _13636 = param_4.anisotropy;\n    _13637 = param_4.anisotropy_rotation;\n    _13638 = param_4.specular;\n    _13639 = param_4.ior;\n    _13640 = param_4.specular_color;\n    _13641 = param_4.transmission;\n    _13642 = param_4.thickness;\n    _13643 = param_4.attenuation_color;\n    _13644 = param_4.attenuation_distance;\n    _13645 = param_4.hair;\n    _13646 = param_4.hair_shift;\n    _13647 = param_4.hair_secondary_shift;\n    _13648 = param_4.hair_secondary_color;\n    _13649 = param_4.hair_wrap;\n    _13650 = param_4.hair_flow;\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        vec3 param_5 = fa_world_pos;\n        Surface param_6 = Surface(_13625, _13626, _13627, _13628, _13629, _13630, _13631, _13632, _13633, _13634, _13635, _13636, _13637, _13638, _13639, _13640, _13641, _13642, _13643, _13644, _13645, _13646, _13647, _13648, _13649, _13650);\n        fa_ground_blend(param_5, param_6);\n        _13625 = param_6.albedo;\n        _13626 = param_6.alpha;\n        _13627 = param_6.normal;\n        _13628 = param_6.metallic;\n        _13629 = param_6.roughness;\n        _13630 = param_6.occlusion;\n        _13631 = param_6.emission;\n        _13632 = param_6.clearcoat;\n        _13633 = param_6.clearcoat_roughness;\n        _13634 = param_6.sheen_color;\n        _13635 = param_6.sheen_roughness;\n        _13636 = param_6.anisotropy;\n        _13637 = param_6.anisotropy_rotation;\n        _13638 = param_6.specular;\n        _13639 = param_6.ior;\n        _13640 = param_6.specular_color;\n        _13641 = param_6.transmission;\n        _13642 = param_6.thickness;\n        _13643 = param_6.attenuation_color;\n        _13644 = param_6.attenuation_distance;\n        _13645 = param_6.hair;\n        _13646 = param_6.hair_shift;\n        _13647 = param_6.hair_secondary_shift;\n        _13648 = param_6.hair_secondary_color;\n        _13649 = param_6.hair_wrap;\n        _13650 = param_6.hair_flow;\n    }\n    vec3 param_7 = fa_world_pos;\n    vec3 param_8 = _13586;\n    vec3 param_9 = _13625;\n    vec3 param_10 = _13627;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _13625 = param_9;\n    _13627 = param_10;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_11 = Surface(_13625, _13626, _13627, _13628, _13629, _13630, _13631, _13632, _13633, _13634, _13635, _13636, _13637, _13638, _13639, _13640, _13641, _13642, _13643, _13644, _13645, _13646, _13647, _13648, _13649, _13650);\n        vec3 param_12 = _13586;\n        fa_apply_weather(param_11, param_12);\n        _13625 = param_11.albedo;\n        _13626 = param_11.alpha;\n        _13627 = param_11.normal;\n        _13628 = param_11.metallic;\n        _13629 = param_11.roughness;\n        _13630 = param_11.occlusion;\n        _13631 = param_11.emission;\n        _13632 = param_11.clearcoat;\n        _13633 = param_11.clearcoat_roughness;\n        _13634 = param_11.sheen_color;\n        _13635 = param_11.sheen_roughness;\n        _13636 = param_11.anisotropy;\n        _13637 = param_11.anisotropy_rotation;\n        _13638 = param_11.specular;\n        _13639 = param_11.ior;\n        _13640 = param_11.specular_color;\n        _13641 = param_11.transmission;\n        _13642 = param_11.thickness;\n        _13643 = param_11.attenuation_color;\n        _13644 = param_11.attenuation_distance;\n        _13645 = param_11.hair;\n        _13646 = param_11.hair_shift;\n        _13647 = param_11.hair_secondary_shift;\n        _13648 = param_11.hair_secondary_color;\n        _13649 = param_11.hair_wrap;\n        _13650 = param_11.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _13625;\n    }\n    else\n    {\n        vec3 _13102 = _13627;\n        vec3 _13103 = normalize(_13102);\n        bool _13109 = fa_mesh_fs_params[54].y > 0.5;\n        bool _13115;\n        if (_13109)\n        {\n            _13115 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _13115 = _13109;\n        }\n        if (_13115)\n        {\n            vec3 param_13 = _13103;\n            vec3 param_14 = _13031;\n            fa_pv_apply(param_13, param_14);\n        }\n        _13627 = _13103;\n        vec3 param_15 = _13103;\n        SurfaceInput param_16 = SurfaceInput(fa_world_pos, _13586, fa_world_tangent, _13003, fa_vertex_color, _13031, gl_FrontFacing);\n        Surface param_17 = Surface(_13625, _13626, _13627, _13628, _13629, _13630, _13631, _13632, _13633, _13634, _13635, _13636, _13637, _13638, _13639, _13640, _13641, _13642, _13643, _13644, _13645, _13646, _13647, _13648, _13649, _13650);\n        vec3 param_18 = fa_indirect_diffuse(param_15);\n        vec3 lit = ambient(param_16, param_17, param_18);\n        int _13138 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _13138; ln++)\n        {\n            int param_19 = ln;\n            int _13151 = fa_cl_light(param_19);\n            int param_20 = _13151;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            int param_21 = _13151;\n            vec3 param_22 = fa_world_pos;\n            vec3 param_23 = _13586;\n            vec3 param_24 = _13586;\n            vec3 param_25 = _13586;\n            bool param_26 = true;\n            LightSample _13172 = fa_light_shadowed(param_21, param_22, param_23, param_24, param_25, param_26);\n            SurfaceInput param_27 = SurfaceInput(fa_world_pos, _13586, fa_world_tangent, _13003, fa_vertex_color, _13031, gl_FrontFacing);\n            Surface param_28 = Surface(_13625, _13626, _13627, _13628, _13629, _13630, _13631, _13632, _13633, _13634, _13635, _13636, _13637, _13638, _13639, _13640, _13641, _13642, _13643, _13644, _13645, _13646, _13647, _13648, _13649, _13650);\n            LightSample param_29 = _13172;\n            lit += light(param_27, param_28, param_29);\n        }\n        result = lit;\n    }\n    vec3 _13187 = result;\n    vec3 _13188 = _13187 + _13631;\n    result = _13188;\n    vec3 param_30 = _13188;\n    vec3 param_31 = fa_world_pos;\n    vec3 _13194 = fa_shadow_debug(param_30, param_31);\n    result = _13194;\n    vec3 param_32 = _13194;\n    result = fa_pv_debug(param_32);\n    bool _13200 = fa_mesh_fs_params[7].w > 0.0;\n    bool _13207;\n    if (!_13200)\n    {\n        _13207 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _13207 = _13200;\n    }\n    if (_13207)\n    {\n        bool _13223;\n        if (_13010)\n        {\n            _13223 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _13223 = _13010;\n        }\n        vec4 _13224;\n        if (_13223)\n        {\n            _13224 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _13224 = fa_mesh_fs_params[0];\n        }\n        vec3 _13234 = fa_world_pos - _13224.xyz;\n        float _13240 = dot(_13234, fa_mesh_fs_params[9].xyz);\n        bool _13244 = fa_mesh_fs_params[9].w > 0.5;\n        float _13245;\n        if (_13244)\n        {\n            _13245 = _13240;\n        }\n        else\n        {\n            _13245 = length(_13234);\n        }\n        float _13257 = _13245 - fa_mesh_fs_params[8].x;\n        if (_13257 > 0.0)\n        {\n            float _13266 = fa_mesh_fs_params[7].w * _13257;\n            float tau = _13266 * _13266;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _13282;\n                if (_13244)\n                {\n                    _13282 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _13240);\n                }\n                else\n                {\n                    bool _13302;\n                    if (_13010)\n                    {\n                        _13302 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _13302 = _13010;\n                    }\n                    vec4 _13303;\n                    if (_13302)\n                    {\n                        _13303 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _13303 = fa_mesh_fs_params[0];\n                    }\n                    _13282 = _13303.y;\n                }\n                float _13322 = mix(_13282, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _13245, 0.0, 1.0));\n                float _13326 = fa_world_pos.y - _13322;\n                float _13331 = _13322 - fa_mesh_fs_params[8].z;\n                float _13336 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _13339 = _13331 <= 0.0;\n                bool _13340 = !_13339;\n                bool _13346;\n                if (_13340)\n                {\n                    _13346 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13346 = _13339;\n                }\n                float _13347;\n                if (_13346)\n                {\n                    _13347 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _13347 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _13331, 80.0));\n                }\n                bool _13374;\n                if (_13340)\n                {\n                    _13374 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13374 = _13339;\n                }\n                float _13375;\n                if (_13374)\n                {\n                    _13375 = fa_mesh_fs_params[8].y * _13331;\n                }\n                else\n                {\n                    _13375 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _13331, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _13400 = _13336 <= 0.0;\n                bool _13407;\n                if (!_13400)\n                {\n                    _13407 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13407 = _13400;\n                }\n                float _13408;\n                if (_13407)\n                {\n                    _13408 = fa_mesh_fs_params[8].y * _13336;\n                }\n                else\n                {\n                    _13408 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _13336, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _13435;\n                if (abs(_13326) < 0.001000000047497451305389404296875)\n                {\n                    _13435 = _13347;\n                }\n                else\n                {\n                    _13435 = (_13408 - _13375) / _13326;\n                }\n                tau += (_13257 * max(_13435, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_13245 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[72].x > 0.0)\n    {\n        bool _13529;\n        if (_13010)\n        {\n            _13529 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _13529 = _13010;\n        }\n        vec4 _13530;\n        if (_13529)\n        {\n            _13530 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _13530 = fa_mesh_fs_params[0];\n        }\n        vec4 param_33 = fa_mesh_fs_params[72];\n        vec4 param_34 = fa_mesh_fs_params[73];\n        vec2 param_35 = (gl_FragCoord.xy - fa_mesh_fs_params[74].xy) * fa_mesh_fs_params[74].zw;\n        float param_36 = length(fa_world_pos - _13530.xyz);\n        vec4 _13550 = fa_fog_read(param_33, param_34, param_35, param_36);\n        result = (((result - fa_fog_behind) * _13550.w) + (_13550.xyz * clamp(1.0 - fa_fog_behind_k, 0.0, 1.0))) + fa_fog_behind;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_37 = result;\n        vec3 _13573 = fa_retro_depth(param_37);\n        result = _13573;\n    }\n    fa_frag_color = vec4(result, _13626);\n}\n\n",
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
            "inst_name": "_1091",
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
            "inst_name": "_2881",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _173 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_173 >> 16) & 255), float((_173 >> 8) & 255), float(_173 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _346;\n    if (h <= (-3))\n    {\n        _346 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _346 = h;\n    }\n    return _346;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _369 = fa_morph_header();\n    if (_369 < 0)\n    {\n        return;\n    }\n    int param = _369;\n    vec4 _378 = fa_pal_texel(param);\n    int _384 = min(int(_378.x), 64);\n    int _388 = int(_378.y);\n    int _393 = max(int(_378.z), 1);\n    int _397 = int(_378.w);\n    int _400 = _397 & 1;\n    int _401 = 1 + _400;\n    int _405 = _401 + ((_397 >> 1) & 1);\n    if (gl_VertexID >= _388)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _445;\n    for (int i = 0; i < _384; i++)\n    {\n        int param_1 = (_369 + 1) + (i >> 1);\n        vec4 _440 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _445 = _440.xy;\n        }\n        else\n        {\n            _445 = _440.zw;\n        }\n        int _463 = ((int(_445.x) * _388) + gl_VertexID) * _405;\n        int param_2 = _463;\n        int param_3 = _393;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _445.y);\n        if (shading)\n        {\n            if (_400 != 0)\n            {\n                int param_4 = _463 + 1;\n                int param_5 = _393;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _445.y);\n            }\n            if ((_397 & 2) != 0)\n            {\n                int param_6 = _463 + _401;\n                int param_7 = _393;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _445.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _522 = tangent;\n    vec3 _524 = _522.xyz + dt;\n    tangent.x = _524.x;\n    tangent.y = _524.y;\n    tangent.z = _524.z;\n    bool _538;\n    if (shading)\n    {\n        _538 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _538 = shading;\n    }\n    if (_538)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_397 & 2) != 0)\n        {\n            vec4 _554 = tangent;\n            vec4 _556 = tangent;\n            vec4 _561 = tangent;\n            vec3 _563 = _561.xyz * inversesqrt(max(dot(_554.xyz, _556.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _563.x;\n            tangent.y = _563.y;\n            tangent.z = _563.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _223 = cross(model[1].xyz, model[2].xyz);\n    float _227 = (dot(model[0].xyz, _223) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_223 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _227, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _227), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _101 = fa_mesh_vs_params[11].x > 0.0;\n    bool _108;\n    if (_101)\n    {\n        _108 = p.w > 0.0;\n    }\n    else\n    {\n        _108 = _101;\n    }\n    if (_108)\n    {\n        vec2 _122 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        vec2 _138 = (floor(((_123.xy / vec2(_126)) * _122) + vec2(0.5)) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _150;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _595 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _754 = _595.world_pos;\n    fa_world_pos = _754;\n    fa_world_normal = _595.world_normal;\n    fa_world_tangent = _595.world_tangent;\n    fa_vertex_color = _595.color;\n    vec4 _622 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_754, 1.0);\n    vec4 clip = _622;\n    vec4 param_6 = _622;\n    vec4 _625 = fa_retro_snap(param_6);\n    clip = _625;\n    vec2 param_7 = _595.uv;\n    vec4 param_8 = _625;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_1091",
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
            "inst_name": "_2881",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1091",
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
            "inst_name": "_2881",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _188 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_188 >> 16) & 255), float((_188 >> 8) & 255), float(_188 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _608;\n    if (h <= (-3))\n    {\n        _608 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _608 = h;\n    }\n    return _608;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _628 = fa_morph_header();\n    if (_628 < 0)\n    {\n        return;\n    }\n    int param = _628;\n    vec4 _637 = fa_pal_texel(param);\n    int _643 = min(int(_637.x), 64);\n    int _647 = int(_637.y);\n    int _652 = max(int(_637.z), 1);\n    int _656 = int(_637.w);\n    int _659 = _656 & 1;\n    int _660 = 1 + _659;\n    int _664 = _660 + ((_656 >> 1) & 1);\n    if (gl_VertexID >= _647)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _704;\n    for (int i = 0; i < _643; i++)\n    {\n        int param_1 = (_628 + 1) + (i >> 1);\n        vec4 _699 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _704 = _699.xy;\n        }\n        else\n        {\n            _704 = _699.zw;\n        }\n        int _722 = ((int(_704.x) * _647) + gl_VertexID) * _664;\n        int param_2 = _722;\n        int param_3 = _652;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _704.y);\n        if (shading)\n        {\n            if (_659 != 0)\n            {\n                int param_4 = _722 + 1;\n                int param_5 = _652;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _704.y);\n            }\n            if ((_656 & 2) != 0)\n            {\n                int param_6 = _722 + _660;\n                int param_7 = _652;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _704.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _781 = tangent;\n    vec3 _783 = _781.xyz + dt;\n    tangent.x = _783.x;\n    tangent.y = _783.y;\n    tangent.z = _783.z;\n    bool _797;\n    if (shading)\n    {\n        _797 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _797 = shading;\n    }\n    if (_797)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_656 & 2) != 0)\n        {\n            vec4 _813 = tangent;\n            vec4 _815 = tangent;\n            vec4 _820 = tangent;\n            vec3 _822 = _820.xyz * inversesqrt(max(dot(_813.xyz, _815.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _822.x;\n            tangent.y = _822.y;\n            tangent.z = _822.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _342 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _342) & 65535u);\n    return float((weights[i >> 1] >> _342) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _389 = int(fa_skin[1].x);\n    if (_389 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _406 = uintBitsToFloat(weights[i]);\n            int _419 = base + ((int(joints[i]) + ((_406 < 0.0) ? 256 : 0)) * 3);\n            float _422 = abs(_406);\n            int param = _419;\n            r0 += (fa_pal_texel(param) * _422);\n            int param_1 = _419 + 1;\n            r1 += (fa_pal_texel(param_1) * _422);\n            int param_2 = _419 + 2;\n            r2 += (fa_pal_texel(param_2) * _422);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _389)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _473 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_473 == 0.0)\n            {\n                break;\n            }\n            int _484 = base + (param_6 * 3);\n            total += _473;\n            int param_7 = _484;\n            r0 += (fa_pal_texel(param_7) * _473);\n            int param_8 = _484 + 1;\n            r1 += (fa_pal_texel(param_8) * _473);\n            int param_9 = _484 + 2;\n            r2 += (fa_pal_texel(param_9) * _473);\n        }\n        if ((_389 < 8) && (total > 0.0))\n        {\n            vec4 _522 = vec4(total);\n            r0 /= _522;\n            r1 /= _522;\n            r2 /= _522;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _238 = cross(model[1].xyz, model[2].xyz);\n    float _242 = (dot(model[0].xyz, _238) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_238 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _242, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _242), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _116 = fa_mesh_vs_params[11].x > 0.0;\n    bool _123;\n    if (_116)\n    {\n        _123 = p.w > 0.0;\n    }\n    else\n    {\n        _123 = _116;\n    }\n    if (_123)\n    {\n        vec2 _137 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _138 = p;\n        float _141 = p.w;\n        float _152 = p.w;\n        vec2 _153 = (floor(((_138.xy / vec2(_141)) * _137) + vec2(0.5)) / _137) * _152;\n        p.x = _153.x;\n        p.y = _153.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _165;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _165 = uv * p.w;\n    }\n    else\n    {\n        _165 = uv;\n    }\n    return _165;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _854 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1026 = _854.world_pos;\n    fa_world_pos = _1026;\n    fa_world_normal = _854.world_normal;\n    fa_world_tangent = _854.world_tangent;\n    fa_vertex_color = _854.color;\n    vec4 _881 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1026, 1.0);\n    vec4 clip = _881;\n    vec4 param_6 = _881;\n    vec4 _884 = fa_retro_snap(param_6);\n    clip = _884;\n    vec2 param_7 = _854.uv;\n    vec4 param_8 = _884;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _909 = int(fa_inst_m0.w);\n    fa_anim_header = _909;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = _909;\n    mat4 _989 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _989;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_1091",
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
            "inst_name": "_2881",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[75];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_fog_behind;\nfloat fa_fog_behind_k;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _661;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _661 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _661 = uv;\n    }\n    return _661;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _202;\n    if (info.x < 0.0)\n    {\n        _202 = (-1.0) - info.x;\n    }\n    else\n    {\n        _202 = info.x;\n    }\n    int _214 = int(_202);\n    int param = _214 + (level >> 1);\n    vec4 _221 = fa_vt_texel(param);\n    vec2 _226;\n    if ((level & 1) == 0)\n    {\n        _226 = _221.xy;\n    }\n    else\n    {\n        _226 = _221.zw;\n    }\n    vec2 _245 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _248 = fract(uv);\n    vec2 _263 = min(floor((_248 * _245) * vec2(0.0078125)), ceil(_245 * vec2(0.0078125)) - vec2(1.0));\n    int _279 = (int(_226.x) + (int(_263.y) * int(_226.y))) + int(_263.x);\n    int param_1 = (_214 + 8) + (_279 >> 2);\n    vec4 _288 = fa_vt_texel(param_1);\n    int _292 = _279 & 3;\n    float _296;\n    if (_292 == 0)\n    {\n        _296 = _288.x;\n    }\n    else\n    {\n        float _304;\n        if (_292 == 1)\n        {\n            _304 = _288.y;\n        }\n        else\n        {\n            float _312;\n            if (_292 == 2)\n            {\n                _312 = _288.z;\n            }\n            else\n            {\n                _312 = _288.w;\n            }\n            _304 = _312;\n        }\n        _296 = _304;\n    }\n    float _326 = max(_296 - 1.0, 0.0);\n    float _331 = floor(_326 * 0.000244140625);\n    float _336 = _326 - (_331 * 4096.0);\n    float _341 = floor(_336 * 0.015625);\n    vec2 _357 = max(floor(info.yz * exp2(-_331)), vec2(1.0));\n    return vec4((((vec2(_336 - (_341 * 64.0), _341) * 136.0) + vec2(4.0)) + clamp((_248 * _357) - (min(floor(_263 * exp2(float(level) - _331)), ceil(_357 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _357 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _414 = dx * info.yz;\n    vec2 _419 = dy * info.yz;\n    float _423 = dot(_414, _414);\n    float _427 = dot(_419, _419);\n    float _449 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _460 = clamp((0.5 * log2(max(max(min(_423, _427), max(_423, _427) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _449);\n    float _463 = floor(_460);\n    weight = _460 - _463;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_463);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_463 + 1.0, _449));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _490 = dx * tap.zw;\n    vec2 _495 = dy * tap.zw;\n    float _503 = max(length(_490), length(_495)) * side;\n    float _507;\n    if (_503 > 4.0)\n    {\n        _507 = 4.0 / _503;\n    }\n    else\n    {\n        _507 = 1.0;\n    }\n    return vec4(_490 * _507, _495 * _507);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _549 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _555 = min(_549, vec2(128.0) - _549);\n    vec3 _570 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _580 = bvec3(min(_555.x, _555.y) < 2.0);\n    return vec4(vec3(_580.x ? vec3(0.0).x : _570.x, _580.y ? vec3(0.0).y : _570.y, _580.z ? vec3(0.0).z : _570.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _637 = fa_linear_to_srgb(param);\n        c = _637;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _645 = fa_srgb_to_linear(param_1);\n            c = _645;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _110;\n    if (i.front_facing)\n    {\n        _110 = i.world_normal;\n    }\n    else\n    {\n        _110 = -i.world_normal;\n    }\n    vec3 _134 = normalize(i.world_tangent.xyz - (_110 * dot(_110, i.world_tangent.xyz)));\n    vec3 _162 = normalize(((_134 * m.x) + ((cross(_110, _134) * i.world_tangent.w) * m.y)) + (_110 * m.z));\n    vec3 _165;\n    if (i.front_facing)\n    {\n        _165 = _162;\n    }\n    else\n    {\n        _165 = -_162;\n    }\n    return _165;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _688 = dFdx(i.uv);\n    vec2 _692 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _688;\n        vec2 param_3 = _692;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _688;\n        vec2 param_9 = _692;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _734 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _688;\n        vec2 param_13 = _692;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _745 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _734.xy, _734.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _745.xy, _745.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _804 = fa_tex_fix(param_21, param_22);\n    vec4 _1961 = base_t;\n    _1961.x = _804.x;\n    _1961.y = _804.y;\n    _1961.z = _804.z;\n    base_t = _1961;\n    vec4 _819 = (_1961 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1893 = i.world_normal;\n    vec2 _1916 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _841 = dFdx(i.uv);\n        vec2 _845 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _841;\n            vec2 param_26 = _845;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _841;\n            vec2 param_32 = _845;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _884 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _841;\n            vec2 param_36 = _845;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _895 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _884.xy, _884.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _895.xy, _895.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _954 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_954 * 2.0) - vec3(1.0);\n        bool _961 = fa_mesh_fs_params[58].w > 0.5;\n        bool _968;\n        if (_961)\n        {\n            _968 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _968 = _961;\n        }\n        if (_968)\n        {\n            _1916 = m.xy;\n        }\n        else\n        {\n            vec3 _977 = m;\n            vec2 _979 = _977.xy * fa_mesh_fs_params[6].x;\n            vec3 _1970 = _977;\n            _1970.x = _979.x;\n            _1970.y = _979.y;\n            m = _1970;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1970;\n            _1893 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _993 = dFdx(i.uv);\n    vec2 _997 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _993;\n        vec2 param_51 = _997;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _993;\n        vec2 param_57 = _997;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1036 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _993;\n        vec2 param_61 = _997;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1047 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1036.xy, _1036.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1047.xy, _1047.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1105 = fa_tex_fix(param_69, param_70);\n    vec4 _1974 = mrt;\n    _1974.x = _1105.x;\n    _1974.y = _1105.y;\n    _1974.z = _1105.z;\n    mrt = _1974;\n    vec2 _1131 = dFdx(i.uv);\n    vec2 _1135 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1131;\n        vec2 param_74 = _1135;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1131;\n        vec2 param_80 = _1135;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1174 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1131;\n        vec2 param_84 = _1135;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1185 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1174.xy, _1174.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1185.xy, _1185.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1245 = fa_tex_fix(param_92, param_93);\n    vec2 _1257 = dFdx(i.uv);\n    vec2 _1261 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1257;\n        vec2 param_97 = _1261;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1257;\n        vec2 param_103 = _1261;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1300 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1257;\n        vec2 param_107 = _1261;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1311 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1300.xy, _1300.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1311.xy, _1311.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1381 = fa_tex_fix(param_115, param_116);\n    float _1898 = fa_mesh_fs_params[20].x;\n    float _1899 = fa_mesh_fs_params[20].y;\n    float _1902 = fa_mesh_fs_params[20].z;\n    float _1901 = fa_mesh_fs_params[21].w;\n    float _1904 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1898 *= _1245.y;\n            _1899 *= _1245.z;\n            _1901 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1902 *= mrt.x;\n            _1904 *= mrt.w;\n        }\n    }\n    return Surface(_819.xyz, _819.w, _1893, clamp(fa_mesh_fs_params[5].x * _1105.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1105.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1245.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1381), _1898, _1899, fa_mesh_fs_params[21].xyz, _1901, _1902, fa_mesh_fs_params[20].w, _1904, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1916);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_fog_behind = vec3(0.0);\n    fa_fog_behind_k = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1764 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1764 = -_1764;\n    }\n    vec2 param = fa_uv;\n    vec2 _1549 = fa_retro_uv(param);\n    bool _1557 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1565;\n    if (_1557)\n    {\n        _1565 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1565 = _1557;\n    }\n    vec4 _1566;\n    if (_1565)\n    {\n        _1566 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1566 = fa_mesh_fs_params[0];\n    }\n    vec3 _1579 = normalize(_1566.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1764, fa_world_tangent, _1549, fa_vertex_color, _1579, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1764, fa_world_tangent, _1549, fa_vertex_color, _1579, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1594 = normalize(param_3.normal);\n    vec3 _1609 = normalize(vec3(dot(fa_pre_r0, _1594), dot(fa_pre_r1, _1594), dot(fa_pre_r2, _1594)));\n    float _1621 = _1609.z;\n    vec2 e = _1609.xy / vec2((abs(_1609.x) + abs(_1609.y)) + abs(_1621));\n    if (_1621 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1664 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1671;\n    if (_1664)\n    {\n        _1671 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1671 = _1664;\n    }\n    if (_1671)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _195 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_195 >> 16) & 255), float((_195 >> 8) & 255), float(_195 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _372;\n    if (h <= (-3))\n    {\n        _372 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _372 = h;\n    }\n    return _372;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _395 = fa_morph_header();\n    if (_395 < 0)\n    {\n        return;\n    }\n    int param = _395;\n    vec4 _404 = fa_pal_texel(param);\n    int _410 = min(int(_404.x), 64);\n    int _414 = int(_404.y);\n    int _419 = max(int(_404.z), 1);\n    int _423 = int(_404.w);\n    int _426 = _423 & 1;\n    int _427 = 1 + _426;\n    int _431 = _427 + ((_423 >> 1) & 1);\n    if (gl_VertexID >= _414)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _471;\n    for (int i = 0; i < _410; i++)\n    {\n        int param_1 = (_395 + 1) + (i >> 1);\n        vec4 _466 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _471 = _466.xy;\n        }\n        else\n        {\n            _471 = _466.zw;\n        }\n        int _489 = ((int(_471.x) * _414) + gl_VertexID) * _431;\n        int param_2 = _489;\n        int param_3 = _419;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _471.y);\n        if (shading)\n        {\n            if (_426 != 0)\n            {\n                int param_4 = _489 + 1;\n                int param_5 = _419;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _471.y);\n            }\n            if ((_423 & 2) != 0)\n            {\n                int param_6 = _489 + _427;\n                int param_7 = _419;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _471.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _548 = tangent;\n    vec3 _550 = _548.xyz + dt;\n    tangent.x = _550.x;\n    tangent.y = _550.y;\n    tangent.z = _550.z;\n    bool _564;\n    if (shading)\n    {\n        _564 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _564 = shading;\n    }\n    if (_564)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_423 & 2) != 0)\n        {\n            vec4 _580 = tangent;\n            vec4 _582 = tangent;\n            vec4 _587 = tangent;\n            vec3 _589 = _587.xyz * inversesqrt(max(dot(_580.xyz, _582.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _589.x;\n            tangent.y = _589.y;\n            tangent.z = _589.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _251 = cross(model[1].xyz, model[2].xyz);\n    float _255 = (dot(model[0].xyz, _251) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_251 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _255, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _255), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _123 = fa_mesh_vs_params[11].x > 0.0;\n    bool _130;\n    if (_123)\n    {\n        _130 = p.w > 0.0;\n    }\n    else\n    {\n        _130 = _123;\n    }\n    if (_130)\n    {\n        vec2 _144 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _145 = p;\n        float _148 = p.w;\n        float _159 = p.w;\n        vec2 _160 = (floor(((_145.xy / vec2(_148)) * _144) + vec2(0.5)) / _144) * _159;\n        p.x = _160.x;\n        p.y = _160.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _172;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _172 = uv * p.w;\n    }\n    else\n    {\n        _172 = uv;\n    }\n    return _172;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _616 = fa_pal_texel(param);\n    int _621 = min(int(_616.x), 64);\n    int _625 = int(_616.y);\n    int _630 = max(int(_616.z), 1);\n    int _634 = int(_616.w);\n    int _642 = (1 + (_634 & 1)) + ((_634 >> 1) & 1);\n    if (gl_VertexID >= _625)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _673;\n    for (int i = 0; i < _621; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _668 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _673 = _668.xy;\n        }\n        else\n        {\n            _673 = _668.zw;\n        }\n        int param_2 = ((int(_673.x) * _625) + gl_VertexID) * _642;\n        int param_3 = _630;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _673.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _709 = int(fa_skin[0].z);\n    int hp = _709;\n    int _712;\n    if (_709 == (-2))\n    {\n        _712 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _712 = fa_morph_at(param);\n    }\n    hp = _712;\n    if (_712 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1115 = _843.world_pos;\n    mat4 _847 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _854 = vec4(_1115, 1.0);\n    fa_world_pos = _1115;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    vec4 _873 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _854;\n    vec4 clip = _873;\n    vec4 param_6 = _873;\n    vec4 _879 = fa_retro_snap(param_6);\n    clip = _879;\n    vec2 param_7 = _843.uv;\n    vec4 param_8 = _879;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_847 * _854).z;\n    fa_pre_r0 = vec3(_847[0].x, _847[1].x, _847[2].x);\n    fa_pre_r1 = vec3(_847[0].y, _847[1].y, _847[2].y);\n    fa_pre_r2 = vec3(_847[0].z, _847[1].z, _847[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_828)\n    {\n        vec4 _942 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _854).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1115 + (fa_prev_model() * _942).xyz) - (model * _942).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _218 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_218 >> 16) & 255), float((_218 >> 8) & 255), float(_218 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _858;\n    if (h <= (-3))\n    {\n        _858 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _858 = h;\n    }\n    return _858;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _878 = fa_morph_header();\n    if (_878 < 0)\n    {\n        return;\n    }\n    int param = _878;\n    vec4 _887 = fa_pal_texel(param);\n    int _893 = min(int(_887.x), 64);\n    int _897 = int(_887.y);\n    int _902 = max(int(_887.z), 1);\n    int _906 = int(_887.w);\n    int _909 = _906 & 1;\n    int _910 = 1 + _909;\n    int _914 = _910 + ((_906 >> 1) & 1);\n    if (gl_VertexID >= _897)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _954;\n    for (int i = 0; i < _893; i++)\n    {\n        int param_1 = (_878 + 1) + (i >> 1);\n        vec4 _949 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _954 = _949.xy;\n        }\n        else\n        {\n            _954 = _949.zw;\n        }\n        int _972 = ((int(_954.x) * _897) + gl_VertexID) * _914;\n        int param_2 = _972;\n        int param_3 = _902;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _954.y);\n        if (shading)\n        {\n            if (_909 != 0)\n            {\n                int param_4 = _972 + 1;\n                int param_5 = _902;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _954.y);\n            }\n            if ((_906 & 2) != 0)\n            {\n                int param_6 = _972 + _910;\n                int param_7 = _902;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _954.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1031 = tangent;\n    vec3 _1033 = _1031.xyz + dt;\n    tangent.x = _1033.x;\n    tangent.y = _1033.y;\n    tangent.z = _1033.z;\n    bool _1047;\n    if (shading)\n    {\n        _1047 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1047 = shading;\n    }\n    if (_1047)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_906 & 2) != 0)\n        {\n            vec4 _1063 = tangent;\n            vec4 _1065 = tangent;\n            vec4 _1070 = tangent;\n            vec3 _1072 = _1070.xyz * inversesqrt(max(dot(_1063.xyz, _1065.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1072.x;\n            tangent.y = _1072.y;\n            tangent.z = _1072.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _376 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _376) & 65535u);\n    return float((weights[i >> 1] >> _376) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _422 = int(fa_skin[1].x);\n    if (_422 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _439 = uintBitsToFloat(weights[i]);\n            int _452 = base + ((int(joints[i]) + ((_439 < 0.0) ? 256 : 0)) * 3);\n            float _455 = abs(_439);\n            int param = _452;\n            r0 += (fa_pal_texel(param) * _455);\n            int param_1 = _452 + 1;\n            r1 += (fa_pal_texel(param_1) * _455);\n            int param_2 = _452 + 2;\n            r2 += (fa_pal_texel(param_2) * _455);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _422)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _506 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_506 == 0.0)\n            {\n                break;\n            }\n            int _517 = base + (param_6 * 3);\n            total += _506;\n            int param_7 = _517;\n            r0 += (fa_pal_texel(param_7) * _506);\n            int param_8 = _517 + 1;\n            r1 += (fa_pal_texel(param_8) * _506);\n            int param_9 = _517 + 2;\n            r2 += (fa_pal_texel(param_9) * _506);\n        }\n        if ((_422 < 8) && (total > 0.0))\n        {\n            vec4 _555 = vec4(total);\n            r0 /= _555;\n            r1 /= _555;\n            r2 /= _555;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _274 = cross(model[1].xyz, model[2].xyz);\n    float _278 = (dot(model[0].xyz, _274) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_274 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _278, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _278), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _146 = fa_mesh_vs_params[11].x > 0.0;\n    bool _153;\n    if (_146)\n    {\n        _153 = p.w > 0.0;\n    }\n    else\n    {\n        _153 = _146;\n    }\n    if (_153)\n    {\n        vec2 _167 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _168 = p;\n        float _171 = p.w;\n        float _182 = p.w;\n        vec2 _183 = (floor(((_168.xy / vec2(_171)) * _167) + vec2(0.5)) / _167) * _182;\n        p.x = _183.x;\n        p.y = _183.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _195;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _195 = uv * p.w;\n    }\n    else\n    {\n        _195 = uv;\n    }\n    return _195;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _640 = int(fa_skin[1].x);\n    if (_640 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _657 = uintBitsToFloat(weights[i]);\n            int _669 = base + ((int(joints[i]) + ((_657 < 0.0) ? 256 : 0)) * 3);\n            float _672 = abs(_657);\n            int param = _669;\n            r0 += (fa_prev_pal_texel(param) * _672);\n            int param_1 = _669 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _672);\n            int param_2 = _669 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _672);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _640)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _723 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_723 == 0.0)\n            {\n                break;\n            }\n            int _734 = base + (param_6 * 3);\n            total += _723;\n            int param_7 = _734;\n            r0 += (fa_prev_pal_texel(param_7) * _723);\n            int param_8 = _734 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _723);\n            int param_9 = _734 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _723);\n        }\n        if ((_640 < 8) && (total > 0.0))\n        {\n            vec4 _772 = vec4(total);\n            r0 /= _772;\n            r1 /= _772;\n            r2 /= _772;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1099 = fa_pal_texel(param);\n    int _1104 = min(int(_1099.x), 64);\n    int _1108 = int(_1099.y);\n    int _1113 = max(int(_1099.z), 1);\n    int _1117 = int(_1099.w);\n    int _1125 = (1 + (_1117 & 1)) + ((_1117 >> 1) & 1);\n    if (gl_VertexID >= _1108)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1156;\n    for (int i = 0; i < _1104; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1151 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1156 = _1151.xy;\n        }\n        else\n        {\n            _1156 = _1151.zw;\n        }\n        int param_2 = ((int(_1156.x) * _1108) + gl_VertexID) * _1125;\n        int param_3 = _1113;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1156.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1192 = int(fa_skin[0].z);\n    int hp = _1192;\n    int _1195;\n    if (_1192 == (-2))\n    {\n        _1195 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1195 = fa_morph_at(param);\n    }\n    hp = _1195;\n    if (_1195 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1491 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1491) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1617 = _1321.world_pos;\n    mat4 _1325 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1332 = vec4(_1617, 1.0);\n    fa_world_pos = _1617;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    vec4 _1351 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1332;\n    vec4 clip = _1351;\n    vec4 param_6 = _1351;\n    vec4 _1357 = fa_retro_snap(param_6);\n    clip = _1357;\n    vec2 param_7 = _1321.uv;\n    vec4 param_8 = _1357;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_1325 * _1332).z;\n    fa_pre_r0 = vec3(_1325[0].x, _1325[1].x, _1325[2].x);\n    fa_pre_r1 = vec3(_1325[0].y, _1325[1].y, _1325[2].y);\n    fa_pre_r2 = vec3(_1325[0].z, _1325[1].z, _1325[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1306)\n    {\n        vec4 _1420 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1332).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1617 + (fa_prev_model() * _1420).xyz) - (model * _1420).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1500 = int(fa_inst_m0.w);\n    fa_anim_header = _1500;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = _1500;\n    mat4 _1576 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1576;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
