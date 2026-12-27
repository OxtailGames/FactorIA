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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6511[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8222;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _8222 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8222 = uv;\n    }\n    return _8222;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1709 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1716;\n    if (!_1709)\n    {\n        _1716 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1716 = _1709;\n    }\n    bool _1724;\n    if (!_1716)\n    {\n        _1724 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1724 = _1716;\n    }\n    bool _1731;\n    if (!_1724)\n    {\n        _1731 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1731 = _1724;\n    }\n    bool _1738;\n    if (!_1731)\n    {\n        _1738 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1738 = _1731;\n    }\n    if (_1738)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1748 = vec4(world_pos, 1.0);\n    float _1754 = dot(fa_mesh_fs_params[16], _1748);\n    if (!(_1754 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1776 = vec2(dot(fa_mesh_fs_params[14], _1748), dot(fa_mesh_fs_params[15], _1748)) / vec2(_1754);\n    int _1780 = int(fa_mesh_fs_params[18].x);\n    int _1784 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1784) + clamp(int(floor(((_1776.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1784 - 1)) * _1780)) + clamp(int(floor(((_1776.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1780 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1860 = fa_cluster_texel(param);\n    return ivec2(int(_1860.x), int(_1860.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7532 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7535 = fwidth(_7532);\n    bool _7538 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7545;\n    if (!_7538)\n    {\n        _7545 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7545 = _7538;\n    }\n    if (_7545)\n    {\n        fa_rt_slope = min(1.5 * _7535, 0.100000001490116119384765625 * _7532);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7560 = fa_cluster_lookup(param);\n    fa_cl_slot = _7560.x;\n    fa_cl_local = _7560.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _7800;\n    if (info.x < 0.0)\n    {\n        _7800 = (-1.0) - info.x;\n    }\n    else\n    {\n        _7800 = info.x;\n    }\n    int _7811 = int(_7800);\n    int param = _7811 + (level >> 1);\n    vec4 _7818 = fa_vt_texel(param);\n    vec2 _7823;\n    if ((level & 1) == 0)\n    {\n        _7823 = _7818.xy;\n    }\n    else\n    {\n        _7823 = _7818.zw;\n    }\n    vec2 _7841 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _7844 = fract(uv);\n    vec2 _7858 = min(floor((_7844 * _7841) * vec2(0.0078125)), ceil(_7841 * vec2(0.0078125)) - vec2(1.0));\n    int _7874 = (int(_7823.x) + (int(_7858.y) * int(_7823.y))) + int(_7858.x);\n    int param_1 = (_7811 + 8) + (_7874 >> 2);\n    vec4 _7882 = fa_vt_texel(param_1);\n    int _7885 = _7874 & 3;\n    float _7889;\n    if (_7885 == 0)\n    {\n        _7889 = _7882.x;\n    }\n    else\n    {\n        float _7897;\n        if (_7885 == 1)\n        {\n            _7897 = _7882.y;\n        }\n        else\n        {\n            float _7905;\n            if (_7885 == 2)\n            {\n                _7905 = _7882.z;\n            }\n            else\n            {\n                _7905 = _7882.w;\n            }\n            _7897 = _7905;\n        }\n        _7889 = _7897;\n    }\n    float _7919 = max(_7889 - 1.0, 0.0);\n    float _7924 = floor(_7919 * 0.000244140625);\n    float _7929 = _7919 - (_7924 * 4096.0);\n    float _7933 = floor(_7929 * 0.015625);\n    vec2 _7949 = max(floor(info.yz * exp2(-_7924)), vec2(1.0));\n    return vec4((((vec2(_7929 - (_7933 * 64.0), _7933) * 136.0) + vec2(4.0)) + clamp((_7844 * _7949) - (min(floor(_7858 * exp2(float(level) - _7924)), ceil(_7949 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _7949 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _8002 = dx * info.yz;\n    vec2 _8007 = dy * info.yz;\n    float _8011 = dot(_8002, _8002);\n    float _8015 = dot(_8007, _8007);\n    float _8036 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _8045 = clamp((0.5 * log2(max(max(min(_8011, _8015), max(_8011, _8015) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _8036);\n    float _8048 = floor(_8045);\n    weight = _8045 - _8048;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_8048);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_8048 + 1.0, _8036));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _8075 = dx * tap.zw;\n    vec2 _8080 = dy * tap.zw;\n    float _8088 = max(length(_8075), length(_8080)) * side;\n    float _8092;\n    if (_8088 > 4.0)\n    {\n        _8092 = 4.0 / _8088;\n    }\n    else\n    {\n        _8092 = 1.0;\n    }\n    return vec4(_8075 * _8092, _8080 * _8092);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _8134 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _8140 = min(_8134, vec2(128.0) - _8134);\n    vec3 _8153 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _8161 = bvec3(min(_8140.x, _8140.y) < 2.0);\n    return vec4(vec3(_8161.x ? vec3(0.0).x : _8153.x, _8161.y ? vec3(0.0).y : _8153.y, _8161.z ? vec3(0.0).z : _8153.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8206 = fa_linear_to_srgb(param);\n        c = _8206;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8214 = fa_srgb_to_linear(param_1);\n            c = _8214;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _579;\n    if (i.front_facing)\n    {\n        _579 = i.world_normal;\n    }\n    else\n    {\n        _579 = -i.world_normal;\n    }\n    vec3 _603 = normalize(i.world_tangent.xyz - (_579 * dot(_579, i.world_tangent.xyz)));\n    vec3 _630 = normalize(((_603 * m.x) + ((cross(_579, _603) * i.world_tangent.w) * m.y)) + (_579 * m.z));\n    vec3 _633;\n    if (i.front_facing)\n    {\n        _633 = _630;\n    }\n    else\n    {\n        _633 = -_630;\n    }\n    return _633;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _8351 = dFdx(i.uv);\n    vec2 _8355 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _8351;\n        vec2 param_3 = _8355;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _8351;\n        vec2 param_9 = _8355;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _8395 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _8351;\n        vec2 param_13 = _8355;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _8406 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _8395.xy, _8395.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _8406.xy, _8406.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _8465 = fa_tex_fix(param_21, param_22);\n    vec4 _13184 = base_t;\n    _13184.x = _8465.x;\n    _13184.y = _8465.y;\n    _13184.z = _8465.z;\n    base_t = _13184;\n    vec4 _8479 = (_13184 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _12875 = i.world_normal;\n    vec2 _12898 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _8499 = dFdx(i.uv);\n        vec2 _8503 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _8499;\n            vec2 param_26 = _8503;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _8499;\n            vec2 param_32 = _8503;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _8542 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _8499;\n            vec2 param_36 = _8503;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _8553 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _8542.xy, _8542.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _8553.xy, _8553.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _8612 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_8612 * 2.0) - vec3(1.0);\n        bool _8619 = fa_mesh_fs_params[58].w > 0.5;\n        bool _8626;\n        if (_8619)\n        {\n            _8626 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _8626 = _8619;\n        }\n        if (_8626)\n        {\n            _12898 = m.xy;\n        }\n        else\n        {\n            vec3 _8635 = m;\n            vec2 _8637 = _8635.xy * fa_mesh_fs_params[6].x;\n            vec3 _13193 = _8635;\n            _13193.x = _8637.x;\n            _13193.y = _8637.y;\n            m = _13193;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _13193;\n            _12875 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _8651 = dFdx(i.uv);\n    vec2 _8655 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _8651;\n        vec2 param_51 = _8655;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _8651;\n        vec2 param_57 = _8655;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _8694 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _8651;\n        vec2 param_61 = _8655;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _8705 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _8694.xy, _8694.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _8705.xy, _8705.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _8763 = fa_tex_fix(param_69, param_70);\n    vec4 _13197 = mrt;\n    _13197.x = _8763.x;\n    _13197.y = _8763.y;\n    _13197.z = _8763.z;\n    mrt = _13197;\n    vec2 _8787 = dFdx(i.uv);\n    vec2 _8791 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _8787;\n        vec2 param_74 = _8791;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _8787;\n        vec2 param_80 = _8791;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _8830 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _8787;\n        vec2 param_84 = _8791;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _8841 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _8830.xy, _8830.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _8841.xy, _8841.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _8900 = fa_tex_fix(param_92, param_93);\n    vec2 _8912 = dFdx(i.uv);\n    vec2 _8916 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _8912;\n        vec2 param_97 = _8916;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _8912;\n        vec2 param_103 = _8916;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _8955 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _8912;\n        vec2 param_107 = _8916;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _8966 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _8955.xy, _8955.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _8966.xy, _8966.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _9030 = fa_tex_fix(param_115, param_116);\n    float _12880 = fa_mesh_fs_params[20].x;\n    float _12881 = fa_mesh_fs_params[20].y;\n    float _12884 = fa_mesh_fs_params[20].z;\n    float _12883 = fa_mesh_fs_params[21].w;\n    float _12886 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _12880 *= _8900.y;\n            _12881 *= _8900.z;\n            _12883 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _12884 *= mrt.x;\n            _12886 *= mrt.w;\n        }\n    }\n    return Surface(_8479.xyz, _8479.w, _12875, clamp(fa_mesh_fs_params[5].x * _8763.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8763.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8900.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _9030), _12880, _12881, fa_mesh_fs_params[21].xyz, _12883, _12884, fa_mesh_fs_params[20].w, _12886, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _12898);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1940 = rect.zw - rect.xy;\n    vec2 _1944 = _1940 * atlas;\n    vec2 _1948 = ddx * _1944;\n    vec2 _1952 = ddy * _1944;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1940), clamp(0.5 * log2(max(max(dot(_1948, _1948), dot(_1952, _1952)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1985 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1992;\n    if (!_1985)\n    {\n        _1992 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1992 = _1985;\n    }\n    if (_1992)\n    {\n        return;\n    }\n    vec3 _1998 = dFdx(world_pos);\n    vec3 _2001 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2005 = fa_cluster_texel(param);\n    int _2009 = int(_2005.w);\n    if (_2009 < 1)\n    {\n        return;\n    }\n    int _2019 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2019;\n    vec4 _2023 = fa_light_texel(param_1);\n    vec2 _2026 = _2023.yz;\n    int _2030 = int(_2023.w);\n    int param_2 = _2019 + 1;\n    vec4 _2035 = fa_light_texel(param_2);\n    float _2036 = _2035.x;\n    int _2042 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2046 = int(_2005.z);\n    vec3 _2311;\n    for (int k = 0; k < _2009; k++)\n    {\n        int _2059 = _2046 + k;\n        int param_3 = _2030 + (_2059 >> 2);\n        int _2076 = (_2019 + 2) + (int(fa_light_texel(param_3)[_2059 & 3]) * 7);\n        int param_4 = _2076 + 6;\n        vec4 _2081 = fa_light_texel(param_4);\n        if (((int(_2081.w + 0.5) >> _2042) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2076;\n        vec4 _2096 = fa_light_texel(param_5);\n        int param_6 = _2076 + 1;\n        vec4 _2101 = fa_light_texel(param_6);\n        int param_7 = _2076 + 2;\n        vec4 _2106 = fa_light_texel(param_7);\n        vec3 _2109 = _2096.xyz;\n        float _2114 = dot(_2109, world_pos) + _2096.w;\n        vec3 _2116 = _2101.xyz;\n        float _2121 = dot(_2116, world_pos) + _2101.w;\n        vec3 _2123 = _2106.xyz;\n        float _2128 = dot(_2123, world_pos) + _2106.w;\n        bool _2133 = abs(_2114) > 0.5;\n        bool _2141;\n        if (!_2133)\n        {\n            _2141 = abs(_2121) > 0.5;\n        }\n        else\n        {\n            _2141 = _2133;\n        }\n        bool _2149;\n        if (!_2141)\n        {\n            _2149 = abs(_2128) > 0.5;\n        }\n        else\n        {\n            _2149 = _2141;\n        }\n        if (_2149)\n        {\n            continue;\n        }\n        float _2164 = clamp(dot(geo_normal, normalize(_2123)) * _2081.z, 0.0, 1.0);\n        if (_2164 <= 0.0)\n        {\n            continue;\n        }\n        float _2184 = (clamp((0.5 - abs(_2128)) * 10.0, 0.0, 1.0) * _2164) * _2081.x;\n        vec2 _2192 = vec2(_2114 + 0.5, 0.5 - _2121);\n        vec2 _2202 = vec2(dot(_2109, _1998), dot(_2116, _1998));\n        vec2 _2212 = vec2(dot(_2109, _2001), dot(_2116, _2001));\n        int param_8 = _2076 + 5;\n        vec4 _2217 = fa_light_texel(param_8);\n        int param_9 = _2076 + 3;\n        vec4 _2222 = fa_light_texel(param_9);\n        int param_10 = _2076 + 4;\n        vec4 _2227 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2217.xyz;\n        bool _2237 = _2222.z > _2222.x;\n        if (_2237)\n        {\n            vec4 param_11 = _2222;\n            vec2 param_12 = _2192;\n            vec2 param_13 = _2026;\n            vec2 param_14 = _2202;\n            vec2 param_15 = _2212;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2036 > 0.5) && (_2036 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2263 = fa_dc_to_linear(param_16);\n                vec4 _12976 = tx;\n                _12976.x = _2263.x;\n                _12976.y = _2263.y;\n                _12976.z = _2263.z;\n                tx = _12976;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2184 * tex_a) * _2217.w, 0.0, 1.0)));\n        if (_2227.z > _2227.x)\n        {\n            vec4 param_17 = _2227;\n            vec2 param_18 = _2192;\n            vec2 param_19 = _2026;\n            vec2 param_20 = _2202;\n            vec2 param_21 = _2212;\n            vec4 _2307 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2036 > 1.5)\n            {\n                vec3 param_22 = _2307.xyz;\n                vec3 _2317 = fa_dc_to_srgb(param_22);\n                _2311 = _2317;\n            }\n            else\n            {\n                _2311 = _2307.xyz;\n            }\n            vec3 _2326 = (_2311 * 2.0) - vec3(1.0);\n            vec2 _2331 = _2326.xy * _2081.y;\n            vec3 _2353 = (normalize(_2109) * _2331.x) + (normalize(_2116) * _2331.y);\n            vec3 _2356 = normalize(normal);\n            normal = normalize(mix(_2356, normalize((_2356 * max(_2326.z, 0.0500000007450580596923828125)) + (_2353 - (_2356 * dot(_2356, _2353)))), vec3(clamp(_2184 * (_2237 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _9361 = ix < org.x;\n    bool _9370;\n    if (!_9361)\n    {\n        _9370 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9370 = _9361;\n    }\n    bool _9378;\n    if (!_9370)\n    {\n        _9378 = iz < org.y;\n    }\n    else\n    {\n        _9378 = _9370;\n    }\n    bool _9387;\n    if (!_9378)\n    {\n        _9387 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9387 = _9378;\n    }\n    if (_9387)\n    {\n        return 0.0;\n    }\n    int _9397 = ((ix & 31) * 32) + (iz & 31);\n    int _9402 = base + (_9397 >> 2);\n    vec4 _9413 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9402 & 1023, _9402 >> 10), 0);\n    int _9416 = _9397 & 3;\n    float _9420;\n    if (_9416 == 0)\n    {\n        _9420 = _9413.x;\n    }\n    else\n    {\n        float _9428;\n        if (_9416 == 1)\n        {\n            _9428 = _9413.y;\n        }\n        else\n        {\n            float _9436;\n            if (_9416 == 2)\n            {\n                _9436 = _9413.z;\n            }\n            else\n            {\n                _9436 = _9413.w;\n            }\n            _9428 = _9436;\n        }\n        _9420 = _9428;\n    }\n    return float(y < (_9420 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9466 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9471 = _9466.xz - vec2(0.5);\n    vec2 _9474 = floor(_9471);\n    vec2 _9478 = _9471 - _9474;\n    int _9482 = int(_9474.x);\n    int _9486 = int(_9474.y);\n    int _9490 = int(fa_mesh_fs_params[68].x);\n    ivec2 _9498 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _9482;\n    int param_1 = _9486;\n    float _9506 = _9466.y;\n    float param_2 = _9506;\n    int param_3 = _9490;\n    ivec2 param_4 = _9498;\n    int _9514 = _9482 + 1;\n    int param_5 = _9514;\n    int param_6 = _9486;\n    float param_7 = _9506;\n    int param_8 = _9490;\n    ivec2 param_9 = _9498;\n    int _9528 = _9486 + 1;\n    int param_10 = _9482;\n    int param_11 = _9528;\n    float param_12 = _9506;\n    int param_13 = _9490;\n    ivec2 param_14 = _9498;\n    int param_15 = _9514;\n    int param_16 = _9528;\n    float param_17 = _9506;\n    int param_18 = _9490;\n    ivec2 param_19 = _9498;\n    float _9558 = _9478.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9558), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9558), _9478.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _9148 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _9158 = _9148 + vec3(dot(_9148, _9148.yzx + vec3(33.3300018310546875)));\n    return fract((_9158.x + _9158.y) * _9158.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _9172 = floor(p);\n    vec2 _9175 = fract(p);\n    vec2 _9183 = (_9175 * _9175) * (vec2(3.0) - (_9175 * 2.0));\n    vec2 _9188 = mod(_9172, vec2(period));\n    vec2 _9195 = mod(_9172 + vec2(1.0), vec2(period));\n    vec2 param = _9188;\n    vec2 param_1 = vec2(_9195.x, _9188.y);\n    float _9207 = _9183.x;\n    vec2 param_2 = vec2(_9188.x, _9195.y);\n    vec2 param_3 = _9195;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9207), mix(fa_hash21(param_2), fa_hash21(param_3), _9207), _9183.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _9250 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9250 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _9258 = xz * 3.0;\n    vec2 _9264 = mod(floor(_9258), vec2(3840.0));\n    vec2 param = _9264 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _9282 = fract(_9258) - vec2(0.5);\n    vec2 param_1 = _9264 + vec2(3.0);\n    vec2 param_2 = _9264 + vec2(29.0);\n    vec2 _9300 = _9282 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _9264 + vec2(17.0);\n    float _9312 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _9315 = length(_9300);\n    float _9320 = _9315 - (_9312 * 0.3499999940395355224609375);\n    return (_9300 / vec2(max(_9315, 9.9999997473787516355514526367188e-05))) * ((sin(_9320 * 70.0) * (((1.0 - _9312) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9320)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_9282.x), abs(_9282.y))))) * _9250);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9574 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _9574;\n    float _9578 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _9578;\n    float _9582 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _9582;\n    if (((_9574 <= 0.0) && (_9578 <= 0.0)) && (_9582 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9600 = 1.0 - fa_shelter(param);\n    float _9602 = wet;\n    float _9603 = _9602 * _9600;\n    wet = _9603;\n    float _9605 = snow;\n    float _9606 = _9605 * _9600;\n    snow = _9606;\n    float _9608 = pud;\n    float _9609 = _9608 * _9600;\n    pud = _9609;\n    if (((_9603 <= 0.0) && (_9606 <= 0.0)) && (_9609 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9624 = s.normal;\n    float _9628 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9624).y);\n    float _9631 = s.metallic;\n    float _9633 = 1.0 - clamp(_9631, 0.0, 1.0);\n    float _9637 = 1.0 - _9628;\n    float _9638 = wet * _9637;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9638) * _9633));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9638);\n    float _9661 = (0.300000011920928955078125 * _9638) * _9633;\n    if (_9661 > s.clearcoat)\n    {\n        s.clearcoat = _9661;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9674;\n    if (pud > 0.0)\n    {\n        _9674 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9674 = 0.0;\n    }\n    if (_9674 > 0.0)\n    {\n        vec2 _9692 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9692 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9692 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9726 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9674) * _9637;\n        if (_9726 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9726));\n            float _9741 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_9741 > 0.0)\n            {\n                vec2 param_5 = _9692;\n                float param_6 = _9741;\n                float param_7 = fa_footprint;\n                vec2 _9753 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9753.x, 0.0, _9753.y) * _9726);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9726));\n            s.metallic *= (1.0 - _9726);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9726);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9726);\n            s.clearcoat = max(s.clearcoat, _9726);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9628 * 0.949999988079071044921875));\n    s.metallic *= _9637;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9628);\n    s.clearcoat *= _9637;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _10457 = float(3 << rootLevel);\n    float span = _10457;\n    vec3 _10463 = floor(rel / vec3(_10457));\n    bool _10466 = any(lessThan(_10463, vec3(0.0)));\n    bool _10474;\n    if (!_10466)\n    {\n        _10474 = any(greaterThanEqual(_10463, dims));\n    }\n    else\n    {\n        _10474 = _10466;\n    }\n    if (_10474)\n    {\n        return 0;\n    }\n    int _10494 = int((_10463.x + (dims.x * (_10463.y + (dims.y * _10463.z)))) + 0.5);\n    int param = base + (_10494 / 4);\n    int code = int(fa_light_texel(param)[_10494 & 3]);\n    vec3 org = _10463 * span;\n    int _10512 = rootLevel + 2;\n    for (int k = 0; (k < _10512) && (code > 0); k++)\n    {\n        float _10525 = span;\n        float _10526 = _10525 * 0.5;\n        span = _10526;\n        vec3 _10528 = org;\n        vec3 _10533 = step(_10528 + vec3(_10526), rel);\n        org = _10528 + (_10533 * _10526);\n        int _10551 = int(((_10533.x + (2.0 * _10533.y)) + (4.0 * _10533.z)) + 0.5);\n        int param_1 = (base + code) + (_10551 / 4);\n        code = int(fa_light_texel(param_1)[_10551 & 3]);\n    }\n    int _10568;\n    if (code < 0)\n    {\n        _10568 = -code;\n    }\n    else\n    {\n        _10568 = 0;\n    }\n    return _10568;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5616 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5619 = _5616.x;\n    float _5621 = _5616.z;\n    vec2 e = vec2(_5619, _5621);\n    if (_5616.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5621)) * ((_5619 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5619)) * ((_5621 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _10583 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _10591 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _10599 = fa_light_texel(param_2);\n    float _10603 = max(_10583.w, 9.9999997473787516355514526367188e-05);\n    vec3 _10611 = (fa_world_pos - _10583.xyz) / vec3(_10603);\n    int _10618 = region + int(_10599.x + 0.5);\n    int param_3 = _10618;\n    vec3 param_4 = _10611;\n    vec3 param_5 = _10591.xyz;\n    int param_6 = int(_10591.w + 0.5);\n    int _10632 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_10632 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _10646 = _10611 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _10650 = _10618 + _10632;\n    int param_7 = _10650;\n    vec4 _10652 = fa_light_texel(param_7);\n    bool _10656 = _10652.x < 0.0;\n    int _10659;\n    if (_10656)\n    {\n        _10659 = min(int(_10652.y + 0.5), 8);\n    }\n    else\n    {\n        _10659 = 1;\n    }\n    float _10673 = 0.3257350027561187744140625 * n.y;\n    float _10677 = 0.3257350027561187744140625 * n.z;\n    float _10681 = 0.3257350027561187744140625 * n.x;\n    float _10688 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _10695 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10704 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10711 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10724 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _10734 = 8 + int(_10599.w);\n    int _10746;\n    float _10902;\n    float _10915;\n    float _10929;\n    for (int i = 0; i < _10659; i++)\n    {\n        if (_10656)\n        {\n            int param_8 = (_10650 + 1) + (i / 4);\n            _10746 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _10746 = _10632;\n        }\n        vec4 brick = _10652;\n        if (_10656)\n        {\n            int param_9 = _10618 + _10746;\n            brick = fa_light_texel(param_9);\n        }\n        int _10779 = int(brick.x + 0.5);\n        int _10782 = _10779 & 15;\n        float _10786 = float(1 << _10782);\n        bool _10789 = !_10656;\n        bool _10795;\n        if (_10789)\n        {\n            _10795 = (_10779 & 16) != 0;\n        }\n        else\n        {\n            _10795 = _10789;\n        }\n        bool _10799 = (_10779 & 32) != 0;\n        vec3 spot = _10611;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_10656)\n        {\n            vec3 _10808 = spot;\n            vec3 _10817 = clamp(_10808, brick.yzw, brick.yzw + vec3(3.0 * _10786));\n            float _10824 = 1.0 - (length(_10808 - _10817) / _10786);\n            within = _10824;\n            spot = _10817;\n            if (!(_10824 > 0.0))\n            {\n                continue;\n            }\n            float _10834 = 1.0 - within;\n            pull = within / max(_10834 * _10834, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _10603 * _10786;\n            info.x = float(_10782);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _10861 = (spot - brick.yzw) / vec3(_10786);\n        vec3 _10864 = floor(_10861);\n        vec3 _10865 = clamp(_10864, vec3(0.0), vec3(2.0));\n        vec3 _10870 = clamp(_10861 - _10865, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _10734; k++)\n        {\n            float _10888 = float(k & 1);\n            float _10892 = float((k >> 1) & 1);\n            float _10896 = float((k >> 2) & 1);\n            if (_10888 > 0.5)\n            {\n                _10902 = _10870.x;\n            }\n            else\n            {\n                _10902 = 1.0 - _10870.x;\n            }\n            if (_10892 > 0.5)\n            {\n                _10915 = _10870.y;\n            }\n            else\n            {\n                _10915 = 1.0 - _10870.y;\n            }\n            if (_10896 > 0.5)\n            {\n                _10929 = _10870.z;\n            }\n            else\n            {\n                _10929 = 1.0 - _10870.z;\n            }\n            float w = (_10902 * _10915) * _10929;\n            vec3 _10943 = _10865 + vec3(_10888, _10892, _10896);\n            int _10956 = int(((_10943.x + (4.0 * _10943.y)) + (16.0 * _10943.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_10618 + _10746) + 1) + (_10956 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _10976 = int(blocks[_10956 & 3]);\n            if (_10976 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_10976 < 0))\n            {\n                continue;\n            }\n            vec2 _11003 = vec2(float(_10976 % 102) * 10.0, 1024.0 + (float(_10976 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_10799)\n            {\n                vec2 param_11 = _11003 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _11026 = ((_10646 - (brick.yzw + (_10943 * _10786))) * _10603) - moved;\n            float _11029 = length(_11026);\n            if (_11029 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _11038 = _11026 / vec3(_11029);\n                float _11045 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_11038, n)) * 0.5);\n                w *= (_11045 * _11045);\n                if (!_10795)\n                {\n                    vec3 param_12 = _11038;\n                    vec2 param_13 = (_11003 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _11066 = fa_gi_fetch(param_13);\n                    float _11073 = min(_11029 / _10599.y, 1.0);\n                    float _11076 = _11066.x;\n                    if (_11073 > _11076)\n                    {\n                        float _11089 = max(_11066.y - (_11076 * _11076), 0.0);\n                        float _11094 = _11073 - _11076;\n                        float _11103 = _11089 / max(_11089 + (_11094 * _11094), 9.9999999600419720025001879548654e-13);\n                        w *= ((_11103 * _11103) * _11103);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _11003 + vec2(0.5, 10.5);\n            vec4 _11123 = fa_gi_fetch(param_14);\n            vec2 param_15 = _11003 + vec2(1.5, 10.5);\n            vec4 _11128 = fa_gi_fetch(param_15);\n            vec2 param_16 = _11003 + vec2(2.5, 10.5);\n            vec4 _11133 = fa_gi_fetch(param_16);\n            vec2 param_17 = _11003 + vec2(3.5, 10.5);\n            vec4 _11138 = fa_gi_fetch(param_17);\n            vec2 param_18 = _11003 + vec2(4.5, 10.5);\n            vec4 _11143 = fa_gi_fetch(param_18);\n            vec2 param_19 = _11003 + vec2(5.5, 10.5);\n            vec4 _11148 = fa_gi_fetch(param_19);\n            vec2 param_20 = _11003 + vec2(6.5, 10.5);\n            here += ((((((((((_11123.xyz * 0.2820948064327239990234375) + (vec3(_11123.w, _11128.xy) * _10673)) + (vec3(_11128.zw, _11133.x) * _10677)) + (_11133.yzw * _10681)) + (_11138.xyz * _10688)) + (vec3(_11138.w, _11143.xy) * _10695)) + (vec3(_11143.zw, _11148.x) * _10704)) + (_11148.yzw * _10711)) + (fa_gi_fetch(param_20).xyz * _10724)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _11239 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_11239 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_11239 / total));\n        weights += _11239;\n        if (_10789 || (_11239 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_10864, vec3(1.0)), 2.0);\n        }\n        if (_10656 && (_11239 > strongest))\n        {\n            strongest = _11239;\n            spacing = _10603 * _10786;\n            info.x = float(_10782);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _10599.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _11313 = !moving;\n    bool _11320;\n    if (_11313)\n    {\n        _11320 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _11320 = _11313;\n    }\n    if (_11320)\n    {\n        return;\n    }\n    vec4 _11325 = slot;\n    float _11327 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _11325;\n    spacing = _11327;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _11336 = left * layer.w;\n    bool _11339 = !(left > 0.001000000047497451305389404296875);\n    bool _11346;\n    if (!_11339)\n    {\n        _11346 = !(_11336 > 0.0);\n    }\n    else\n    {\n        _11346 = _11339;\n    }\n    if (_11346)\n    {\n        return;\n    }\n    acc += (layer.xyz * _11336);\n    left -= _11336;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _11364 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _11369 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _11369) && (i < 8); i++)\n    {\n        int param = _11364;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _11411 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _11411;\n        if (!(_11411.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_11369 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5596 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5596;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6248 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6253 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6248 > 0.0005000000237487256526947021484375)\n    {\n        if (_6253)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6248;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6248;\n        }\n    }\n    bool _6303 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6303)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6334 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6334)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6253 || _6303) || _6334)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _9842 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _9847 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _9852 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _9857 = fa_light_texel(param_3);\n    bool _9860 = _9857.z < 0.5;\n    bool _9868;\n    if (!_9860)\n    {\n        _9868 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _9868 = _9860;\n    }\n    if (_9868)\n    {\n        return vec3(0.0);\n    }\n    float _9875 = max(_9842.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9878 = _9847.xyz;\n    vec3 _9882 = _9842.xyz;\n    vec3 _9886 = (fa_world_pos - _9882) / vec3(_9875);\n    vec3 _9895 = min(_9886 + vec3(0.5), (_9878 - vec3(0.5)) - _9886);\n    float _9904 = min(_9895.x, min(_9895.y, _9895.z));\n    if (!(_9904 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9919 = _9878 - vec3(1.0);\n    vec3 _9920 = clamp(_9886, vec3(0.0), _9919);\n    vec3 _9928 = min(floor(_9920), max(_9878 - vec3(2.0), vec3(0.0)));\n    vec3 _9932 = _9920 - _9928;\n    vec3 _9943 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9875));\n    int _9948 = int(_9852.y + 0.5);\n    float _9953 = 0.3257350027561187744140625 * n.y;\n    float _9957 = 0.3257350027561187744140625 * n.z;\n    float _9961 = 0.3257350027561187744140625 * n.x;\n    float _9968 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9975 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9984 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9991 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10004 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _10011 = 8 + int(_9857.w);\n    float _10038;\n    float _10051;\n    float _10065;\n    for (int k = 0; k < _10011; k++)\n    {\n        float _10024 = float(k & 1);\n        float _10028 = float((k >> 1) & 1);\n        float _10032 = float((k >> 2) & 1);\n        if (_10024 > 0.5)\n        {\n            _10038 = _9932.x;\n        }\n        else\n        {\n            _10038 = 1.0 - _9932.x;\n        }\n        if (_10028 > 0.5)\n        {\n            _10051 = _9932.y;\n        }\n        else\n        {\n            _10051 = 1.0 - _9932.y;\n        }\n        if (_10032 > 0.5)\n        {\n            _10065 = _9932.z;\n        }\n        else\n        {\n            _10065 = 1.0 - _9932.z;\n        }\n        float _10075 = (_10038 * _10051) * _10065;\n        if (!(_10075 > 0.0))\n        {\n            continue;\n        }\n        vec3 _10088 = min(_9928 + vec3(_10024, _10028, _10032), _9919);\n        int _10108 = int(((_9852.x + _10088.x) + (_9847.x * (_10088.y + (_9847.y * _10088.z)))) + 0.5);\n        vec2 _10122 = vec2(float(_10108 % _9948) * 10.0, 1024.0 + (float(_10108 / _9948) * 11.0));\n        vec2 param_4 = _10122 + vec2(9.5, 10.5);\n        vec4 _10130 = fa_gi_fetch(param_4);\n        bool _10133 = _10130.y < 0.5;\n        bool _10142;\n        if (!_10133)\n        {\n            _10142 = _10130.x > _9857.y;\n        }\n        else\n        {\n            _10142 = _10133;\n        }\n        if (_10142)\n        {\n            continue;\n        }\n        vec3 _10154 = _9943 - (_9882 + (_10088 * _9875));\n        float _10157 = length(_10154);\n        vec3 _10163 = _10154 / vec3(max(_10157, 9.9999997473787516355514526367188e-05));\n        float _10173 = max(9.9999997473787516355514526367188e-05, (dot(-_10163, n) + 1.0) * 0.5);\n        float w = _10075 * (_10173 * _10173);\n        vec3 param_5 = _10163;\n        vec2 param_6 = (_10122 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _10192 = fa_gi_fetch(param_6);\n        float _10199 = _10157 / max(_9852.z, 9.9999997473787516355514526367188e-05);\n        float _10202 = _10192.x;\n        if (_10199 > _10202)\n        {\n            float _10215 = max(_10192.y - (_10202 * _10202), 0.0);\n            float _10220 = _10199 - _10202;\n            float _10229 = _10215 / max(_10215 + (_10220 * _10220), 9.9999999600419720025001879548654e-13);\n            w *= ((_10229 * _10229) * _10229);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _10122 + vec2(0.5, 10.5);\n        vec2 param_8 = _10122 + vec2(1.5, 10.5);\n        vec2 param_9 = _10122 + vec2(2.5, 10.5);\n        vec2 param_10 = _10122 + vec2(3.5, 10.5);\n        vec2 param_11 = _10122 + vec2(4.5, 10.5);\n        vec2 param_12 = _10122 + vec2(5.5, 10.5);\n        vec2 param_13 = _10122 + vec2(6.5, 10.5);\n        vec2 param_14 = _10122 + vec2(7.5, 10.5);\n        vec2 param_15 = _10122 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _9953)) + (fa_gi_fetch(param_9).xyz * _9957)) + (fa_gi_fetch(param_10).xyz * _9961)) + (fa_gi_fetch(param_11).xyz * _9968)) + (fa_gi_fetch(param_12).xyz * _9975)) + (fa_gi_fetch(param_13).xyz * _9984)) + (fa_gi_fetch(param_14).xyz * _9991)) + (fa_gi_fetch(param_15).xyz * _10004)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_9904 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _10354;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _10354 = _9857.x;\n    }\n    else\n    {\n        _10354 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_9852.w * _10354);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _10374 = fa_mesh_fs_params[71].x > 0.0;\n    bool _10382;\n    if (_10374)\n    {\n        _10382 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _10382 = _10374;\n    }\n    vec4 _10383;\n    if (_10382)\n    {\n        _10383 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _10383 = fa_mesh_fs_params[0];\n    }\n    vec3 _10395 = normalize(_10383.xyz - fa_world_pos);\n    int _10400 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _10405 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10405) && (k < 8); k++)\n    {\n        int param = _10400 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _10395;\n        vec3 _10430 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10435 = param_3 * left;\n        acc += (_10430 * _10435);\n        left -= _10435;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _11711 = 1.0 - fa_pv_cover;\n    float left = _11711;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_11711 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _11726 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _11726;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _11767 = vec4(fa_world_pos, 1.0);\n        vec2 _11786 = vec2(dot(fa_mesh_fs_params[26], _11767), dot(fa_mesh_fs_params[27], _11767)) / vec2(max(dot(fa_mesh_fs_params[28], _11767), 9.9999997473787516355514526367188e-05));\n        float _11795;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _11795 = (_11786.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _11795 = 0.5 - (_11786.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_11786.x * 0.5) + 0.5, _11795) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6436 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6444 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6447 = int(_6436);\n    int _6450 = int(_6444);\n    float _6460 = _6444 - float(_6450);\n    int _6515 = (_6447 * 9) + _6450;\n    int _6535 = ((_6447 + 1) * 9) + _6450;\n    return mix(mix(_6511[_6515], _6511[_6515 + 1], _6460), mix(_6511[_6535], _6511[_6535 + 1], _6460), _6436 - float(_6447));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _12699 = false;\n    float _12700 = 1.0;\n    float _12701 = 1.0;\n    float _12702 = 1.0;\n    float _12703 = 0.0;\n    float _12704 = 0.0;\n    float _12705 = 0.0;\n    float _12706 = 0.0;\n    float _12708 = 1.0;\n    bool _12709 = false;\n    vec3 _12710 = vec3(0.0);\n    float _12711 = 1.0;\n    float _12712 = 1.0;\n    float _12713 = 1.0;\n    float _12714 = 0.0;\n    float _12715 = 0.0;\n    vec3 _12716 = vec3(1.0, 0.0, 0.0);\n    vec3 _12717 = vec3(0.0, 0.0, 1.0);\n    float _12718 = 1.0;\n    float _12719 = 1.0;\n    bool _12720 = false;\n    float _12721 = 0.0;\n    vec3 _12722 = vec3(1.0, 0.0, 0.0);\n    float _12723 = 0.0;\n    float _12724 = 0.0;\n    vec3 _12725 = vec3(1.0);\n    float _12726 = 0.0;\n    float _6594 = clamp(s.specular, 0.0, 1.0);\n    float _6598 = clamp(s.ior, 1.0, 3.0);\n    bool _6603 = (_6594 != 1.0) || (_6598 != 1.5);\n    bool _6611;\n    if (!_6603)\n    {\n        _6611 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6611 = _6603;\n    }\n    if (_6611)\n    {\n        float _6619 = (_6598 - 1.0) / (_6598 + 1.0);\n        f0 = mix(min(vec3(_6619 * _6619) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6594, s.albedo, vec3(metallic));\n        _12700 = mix(_6594, 1.0, metallic);\n        _12699 = true;\n    }\n    float _6646 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6646 > 0.0)\n    {\n        float _6654 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _12703 = _6646;\n        _12704 = _6654;\n        float _6661 = _6654 * _6654;\n        _12705 = _6661;\n        _12706 = _6661 * _6661;\n        float _6673 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _12708 = _6673;\n        _12701 = 1.0 - (_6646 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6673, 0.0, 1.0), 5.0))));\n        _12699 = true;\n    }\n    vec3 _6692 = max(s.sheen_color, vec3(0.0));\n    float _6701 = max(_6692.x, max(_6692.y, _6692.z));\n    if (_6701 > 0.0)\n    {\n        float _6709 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _12709 = true;\n        _12710 = _6692;\n        _12711 = _6709;\n        _12712 = _6709 * _6709;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6709;\n        float _6726 = fa_sheen_albedo(param, param_1);\n        _12714 = _6726;\n        _12713 = 1.0 - min(_6701 * _6726, 1.0);\n        _12699 = true;\n    }\n    _12702 = _12701 * _12713;\n    float _6745 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6745 != 0.0)\n    {\n        vec3 _6760 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6760;\n        if (dot(_6760, _6760) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6772 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6772.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6772.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6772.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6776 = t;\n        vec3 _6777 = normalize(_6776);\n        t = _6777;\n        vec3 _6802 = normalize((_6777 * cos(s.anisotropy_rotation)) + ((cross(n, _6777) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _12716 = _6802;\n        _12717 = cross(n, _6802);\n        float _6812 = roughness * roughness;\n        float _6818 = mix(_6812, 1.0, _6745 * _6745);\n        bool _6820 = _6745 > 0.0;\n        _12718 = _6820 ? _6818 : _6812;\n        _12719 = _6820 ? _6812 : _6818;\n        _12715 = _6745;\n        _12699 = true;\n    }\n    float _6837 = clamp(s.hair, 0.0, 1.0);\n    if (_6837 > 0.0)\n    {\n        vec3 _6852 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6852;\n        if (dot(_6852, _6852) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6863 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6863.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6863.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6863.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6867 = t_1;\n        vec3 _6868 = normalize(_6867);\n        t_1 = _6868;\n        vec3 _6877 = cross(n, _6868) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _12722 = normalize((t_1 * s.hair_flow.x) + (_6877 * s.hair_flow.y));\n        }\n        else\n        {\n            _12722 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6877 * sin(s.anisotropy_rotation)));\n        }\n        _12720 = true;\n        _12721 = _6837;\n        _12723 = clamp(s.hair_shift, -1.0, 1.0);\n        _12724 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _12725 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _12726 = clamp(s.hair_wrap, 0.0, 1.0) * _6837;\n        _12699 = true;\n    }\n    return FaLayers(_12699, _12700, _12701, _12702, _12703, _12704, _12705, _12706, i.world_normal, _12708, _12709, _12710, _12711, _12712, _12713, _12714, _12715, _12716, _12717, _12718, _12719, _12720, _12721, _12722, _12723, _12724, _12725, _12726);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6400 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6403 = _6400.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6403 * _6403, exp2((-9.27999973297119140625) * ndv)) * _6403) + _6400.y)) + _6400.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5835 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5842 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5849 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5855 = dot(bx.xyz, d);\n    float _5859 = dot(by.xyz, d);\n    float _5863 = dot(bz.xyz, d);\n    float _5869;\n    if (_5855 > 9.9999999747524270787835121154785e-07)\n    {\n        _5869 = (1.0 - _5835) / _5855;\n    }\n    else\n    {\n        float _5883;\n        if (_5855 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5883 = ((-1.0) - _5835) / _5855;\n        }\n        else\n        {\n            _5883 = 1000000015047466219876688855040.0;\n        }\n        _5869 = _5883;\n    }\n    float tx = _5869;\n    float _5900;\n    if (_5859 > 9.9999999747524270787835121154785e-07)\n    {\n        _5900 = (1.0 - _5842) / _5859;\n    }\n    else\n    {\n        float _5913;\n        if (_5859 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5913 = ((-1.0) - _5842) / _5859;\n        }\n        else\n        {\n            _5913 = 1000000015047466219876688855040.0;\n        }\n        _5900 = _5913;\n    }\n    float ty = _5900;\n    float _5929;\n    if (_5863 > 9.9999999747524270787835121154785e-07)\n    {\n        _5929 = (1.0 - _5849) / _5863;\n    }\n    else\n    {\n        float _5942;\n        if (_5863 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5942 = ((-1.0) - _5849) / _5863;\n        }\n        else\n        {\n            _5942 = 1000000015047466219876688855040.0;\n        }\n        _5929 = _5942;\n    }\n    float _5954 = tx;\n    float _5957 = (_5954 > 0.0) ? _5954 : 1000000015047466219876688855040.0;\n    tx = _5957;\n    float _5958 = ty;\n    float _5961 = (_5958 > 0.0) ? _5958 : 1000000015047466219876688855040.0;\n    ty = _5961;\n    float _5971 = min(_5957, min(_5961, (_5929 > 0.0) ? _5929 : 1000000015047466219876688855040.0));\n    if (_5971 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5987 = (fa_world_pos + (d * _5971)) - posw.xyz;\n    vec3 _5992;\n    if (dot(_5987, _5987) > 1.0000000133514319600180897396058e-10)\n    {\n        _5992 = normalize(_5987);\n    }\n    else\n    {\n        _5992 = d;\n    }\n    return _5992;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5668;\n    if (lv == 0)\n    {\n        _5668 = 0.0;\n    }\n    else\n    {\n        _5668 = res + 2.0;\n    }\n    float _5678;\n    if (lv == 0)\n    {\n        _5678 = 0.0;\n    }\n    else\n    {\n        _5678 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5668, _5678)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5724;\n    if (res > 64.5)\n    {\n        _5724 = 5.0;\n    }\n    else\n    {\n        _5724 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5739 = clamp(rough, 0.0, 1.0) * (_5724 - 1.0);\n    int _5746 = int(min(floor(_5739), _5724 - 2.0));\n    float _5751 = _5739 - float(_5746);\n    vec3 param = d;\n    vec2 _5755 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5746;\n    vec2 param_4 = _5755;\n    vec3 _5765 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5751 < 0.00200000009499490261077880859375)\n    {\n        return _5765;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5746 + 1;\n    vec2 param_8 = _5755;\n    return mix(_5765, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5751));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6018 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6022 = _6018 > 0.0005000000237487256526947021484375;\n    bool _6028;\n    if (_6022)\n    {\n        _6028 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6028 = _6022;\n    }\n    if (_6028)\n    {\n        float _6034 = rough * rough;\n        float _6063 = 0.60000002384185791015625 * _6034;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6034)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6063, 0.0500000007450580596923828125 + _6063, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6034 * 0.60000002384185791015625)) * _6018;\n    }\n    vec4 _6127;\n    vec4 _6148;\n    vec4 _6162;\n    vec4 _6176;\n    vec4 _6190;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6018;\n        bool _6117;\n        if (_6022)\n        {\n            _6117 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6117 = _6022;\n        }\n        bool run = _6117;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6127 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6127 = fa_mesh_fs_params[47];\n            }\n            origin = _6127.xy;\n            res = _6127.z;\n            wgt = _6127.w;\n            run = _6127.w > 0.0;\n            if (t == 1)\n            {\n                _6148 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6148 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6162 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6162 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6176 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6176 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6190 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6190 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6148;\n                vec4 param_2 = _6162;\n                vec4 param_3 = _6176;\n                vec4 param_4 = _6190;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6956 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6956, _6956) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6956), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6984;\n            if (L.aniso >= 0.0)\n            {\n                _6984 = L.b;\n            }\n            else\n            {\n                _6984 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6984, v), _6984), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7015 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7015.x) + (vec3(L.f90) * _7015.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7085 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7085.x) + _7085.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _7136 = clamp(s.metallic, 0.0, 1.0);\n    float _7140 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _7151 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _7151;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _7136;\n    float param_5 = _7140;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_7136));\n    FaLayers _7168 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _7168;\n    vec3 param_8 = _7151;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _7140;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7462;\n    if (fa_lm.z > 0.5)\n    {\n        _7462 = 0.0;\n    }\n    else\n    {\n        _7462 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _7478 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_7462 >= 1.0) && (!_7478))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _7493 = fa_light_texel(param_1);\n    bool _7508;\n    if (_7478)\n    {\n        _7508 = (int(_7493.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _7508 = _7478;\n    }\n    if (_7508)\n    {\n        return 0.0;\n    }\n    bool _7513 = _7462 < 1.0;\n    bool _7519;\n    if (_7513)\n    {\n        _7519 = _7493.w > 0.5;\n    }\n    else\n    {\n        _7519 = _7513;\n    }\n    return _7519 ? _7462 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _939 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _952 = (c - (ru * hx)) - p;\n        vec3 _958 = ru * (2.0 * hx);\n        float _964 = max(dot(_958, _958), 9.9999999392252902907785028219223e-09);\n        float _968 = dot(_952, _958);\n        float t = clamp((-_968) / _964, 0.0, 1.0);\n        if (_939)\n        {\n            float _983 = dot(r, _958);\n            float _989 = _964 - (_983 * _983);\n            if (abs(_989) > (9.9999997473787516355514526367188e-06 * _964))\n            {\n                t = clamp(((dot(r, _952) * _983) - _968) / _989, 0.0, 1.0);\n            }\n        }\n        return (p + _952) + (_958 * t);\n    }\n    vec3 q = p;\n    float _1021 = dot(r, axis);\n    bool _1029;\n    if (_939)\n    {\n        _1029 = abs(_1021) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1029 = _939;\n    }\n    if (_1029)\n    {\n        float _1039 = dot(c - p, axis) / _1021;\n        if (_1039 > 0.0)\n        {\n            q = p + (r * _1039);\n        }\n    }\n    vec3 _1052 = q - c;\n    vec2 xy = vec2(dot(_1052, ru), dot(_1052, uu));\n    if (shape > 0.5)\n    {\n        float _1067 = length(xy);\n        if (_1067 > hx)\n        {\n            xy *= (hx / _1067);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _858 = dot(d, right);\n    float _862 = dot(d, up);\n    float _873;\n    if (((_858 * _858) + (_862 * _862)) > 1.0000000133514319600180897396058e-10)\n    {\n        _873 = atan(_862, _858) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _873 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_873 - floor(_873)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _645 = abs(d);\n    float _647 = _645.x;\n    float _649 = _645.y;\n    bool _650 = _647 >= _649;\n    bool _658;\n    if (_650)\n    {\n        _658 = _647 >= _645.z;\n    }\n    else\n    {\n        _658 = _650;\n    }\n    int _659;\n    if (_658)\n    {\n        _659 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _672;\n        if (_649 >= _645.z)\n        {\n            _672 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _672 = (d.z > 0.0) ? 4 : 5;\n        }\n        _659 = _672;\n    }\n    return _659;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1105 = fa_light_base(param);\n    bool _1109 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1105;\n    vec4 _1113 = fa_light_texel(param_1);\n    int param_2 = _1105 + 1;\n    vec4 _1118 = fa_light_texel(param_2);\n    float _1121 = _1118.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1131 = _1109 && (_1121 > 2.5);\n    fa_light_is_area = _1131;\n    bool _1133 = _1121 < 0.5;\n    vec3 l;\n    if (_1133)\n    {\n        l = normalize(_1113.xyz);\n        if (_1109)\n        {\n            int param_3 = _1105 + 6;\n            vec4 _1147 = fa_light_texel(param_3);\n            if (_1147.z > 0.5)\n            {\n                int param_4 = _1105 + 4;\n                vec4 _1157 = fa_light_texel(param_4);\n                int param_5 = _1105 + 5;\n                vec4 _1162 = fa_light_texel(param_5);\n                vec2 param_6 = _1147.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1157.xyz) * _1157.w, (-dot(world_pos, _1162.xyz)) * _1162.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1192 = _1113.xyz;\n        vec3 _1194 = _1192 - world_pos;\n        vec3 to_light = _1194;\n        float _1197 = length(_1194);\n        float reach = _1197;\n        bool front = true;\n        if (_1131)\n        {\n            int param_8 = _1105 + 7;\n            reach = max(_1197 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1105 + 4;\n            vec4 _1221 = fa_light_texel(param_9);\n            int param_10 = _1105 + 5;\n            vec4 _1226 = fa_light_texel(param_10);\n            int param_11 = _1105 + 6;\n            vec4 _1231 = fa_light_texel(param_11);\n            float _1232 = _1231.w;\n            int param_12 = _1105 + 2;\n            vec3 _1239 = normalize(fa_light_texel(param_12).xyz);\n            bool _1241 = _1232 > 1.5;\n            bool _1249;\n            if (!_1241)\n            {\n                _1249 = dot(_1239, to_light) < 0.0;\n            }\n            else\n            {\n                _1249 = _1241;\n            }\n            front = _1249;\n            vec3 r = vec3(0.0);\n            bool _1255 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1266;\n            if (_1255)\n            {\n                _1266 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1266 = _1255;\n            }\n            vec4 _1267;\n            if (_1266)\n            {\n                _1267 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1267 = fa_mesh_fs_params[0];\n            }\n            vec3 _1280 = _1267.xyz - world_pos;\n            bool _1284 = dot(n, n) > 0.5;\n            bool _1292;\n            if (_1284)\n            {\n                _1292 = dot(_1280, _1280) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1292 = _1284;\n            }\n            if (_1292)\n            {\n                r = reflect(-normalize(_1280), normalize(n));\n            }\n            vec3 param_13 = _1192;\n            vec3 param_14 = _1239;\n            vec3 param_15 = _1221.xyz;\n            vec3 param_16 = _1226.xyz;\n            float param_17 = _1221.w;\n            float param_18 = _1226.w;\n            float param_19 = _1232;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1328 = length(to_light);\n        dist = _1328;\n        l = to_light / vec3(max(_1328, 9.9999997473787516355514526367188e-05));\n        float _1342 = reach / max(_1113.w, 0.001000000047497451305389404296875);\n        float _1348 = clamp(1.0 - (_1342 * _1342), 0.0, 1.0);\n        float _1350;\n        if (front)\n        {\n            _1350 = _1348 * _1348;\n        }\n        else\n        {\n            _1350 = 0.0;\n        }\n        atten = _1350;\n        bool _1361 = _1121 < 2.5;\n        if ((_1121 > 1.5) && _1361)\n        {\n            int param_22 = _1105 + 2;\n            vec4 _1369 = fa_light_texel(param_22);\n            float _1379 = _1369.w;\n            int param_23 = _1105 + 3;\n            vec4 _1384 = fa_light_texel(param_23);\n            float _1385 = _1384.x;\n            float cos_inner = _1385;\n            if (_1385 > 1.5)\n            {\n                cos_inner = mix(_1379, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1379, cos_inner, dot(-l, normalize(_1369.xyz)));\n        }\n        if (_1109 && (_1121 < 1.5))\n        {\n            int param_24 = _1105 + 6;\n            vec4 _1409 = fa_light_texel(param_24);\n            if (_1409.z > 0.5)\n            {\n                vec3 _1417 = -to_light;\n                int param_25 = _1105 + 4;\n                int param_26 = _1105 + 5;\n                vec3 _1431 = fa_light_texel(param_25).xyz;\n                vec3 _1435 = fa_light_texel(param_26).xyz;\n                vec3 _1444 = vec3(dot(_1417, _1431), dot(_1417, _1435), dot(_1417, cross(_1431, _1435)));\n                vec3 param_27 = _1444;\n                int _1448 = fa_cube_face(param_27);\n                int param_28 = _1448;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1475 = vec2(dot(_1444, cross(param_29, param_30)), dot(_1444, param_30)) / vec2(max(dot(_1444, param_29), 9.9999997473787516355514526367188e-05));\n                int _1479 = _1448 / 3;\n                vec2 param_31 = _1409.xy + (vec2(float(_1448 - (_1479 * 3)), float(_1479)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1475.x), 0.5 - (0.5 * _1475.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1105 + 7;\n            vec4 _1509 = fa_light_texel(param_33);\n            if (_1509.z > 0.5)\n            {\n                int param_34 = _1105 + 2;\n                int param_35 = _1105 + 4;\n                int param_36 = _1105 + 5;\n                vec2 param_37 = _1509.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1109 && _1361)\n            {\n                int param_42 = _1105 + 6;\n                vec4 _1556 = fa_light_texel(param_42);\n                int param_43 = _1105 + 7;\n                vec4 _1561 = fa_light_texel(param_43);\n                bool _1564 = _1556.z > 0.5;\n                bool _1571;\n                if (!_1564)\n                {\n                    _1571 = _1561.z > 0.5;\n                }\n                else\n                {\n                    _1571 = _1564;\n                }\n                if (_1571)\n                {\n                    int param_44 = _1105 + 2;\n                    vec4 _1578 = fa_light_texel(param_44);\n                    vec3 _1582 = normalize(_1578.xyz);\n                    int param_45 = _1105 + 4;\n                    vec4 _1587 = fa_light_texel(param_45);\n                    int param_46 = _1105 + 5;\n                    vec4 _1592 = fa_light_texel(param_46);\n                    if (_1564)\n                    {\n                        vec3 _1600 = -to_light;\n                        float _1607 = _1578.w;\n                        float _1623 = 0.5 / max(dot(_1600, _1582) * (sqrt(max(1.0 - (_1607 * _1607), 0.0)) / max(_1607, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1556.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1600, _1587.xyz) * _1623), 0.5 - (dot(_1600, _1592.xyz) * _1623));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1561.z > 0.5)\n                    {\n                        vec2 param_49 = _1561.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1582;\n                        vec3 param_52 = _1587.xyz;\n                        vec3 param_53 = _1592.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _12687 = _1118.xyz * atten;\n    if (_1109)\n    {\n        _12687 *= fa_light_tint;\n    }\n    int _1691;\n    if (_1133)\n    {\n        _1691 = 0;\n    }\n    else\n    {\n        _1691 = ((_1121 > 1.5) && (_1121 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _12687, atten, 1.0, dist, _1691);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5086 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5093 = texelFetch(fa_screen_tex_fa_shadow_smp, _5086, 0);\n    bool _5096 = _5093.w > 0.5;\n    bool _5106;\n    if (_5096)\n    {\n        _5106 = abs(d - _5093.x) <= tol;\n    }\n    else\n    {\n        _5106 = _5096;\n    }\n    if (_5106)\n    {\n        best = min(best, mod(floor(_5093.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5086;\n    }\n    return best;\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3282 = int(face.y + 0.5);\n    int _3293 = 32 >> _3282;\n    int _3296 = 32 >> ((want < _3282) ? _3282 : want);\n    int n = _3296;\n    vec2 _3308 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3320 = ivec2(clamp(floor(_3308 * float(_3296)), vec2(0.0), vec2(float(_3296 - 1))));\n    ivec2 page = _3320;\n    int _3338 = (((((_3293 * _3293) - (_3296 * _3296)) * 4) / 3) + (_3320.y * _3296)) + _3320.x;\n    int param = int(face.x + 0.5) + (_3338 >> 2);\n    vec4 _3348 = fa_light_texel(param);\n    int _3351 = _3338 & 3;\n    float _3355;\n    if (_3351 == 0)\n    {\n        _3355 = _3348.x;\n    }\n    else\n    {\n        float _3363;\n        if (_3351 == 1)\n        {\n            _3363 = _3348.y;\n        }\n        else\n        {\n            float _3371;\n            if (_3351 == 2)\n            {\n                _3371 = _3348.z;\n            }\n            else\n            {\n                _3371 = _3348.w;\n            }\n            _3363 = _3371;\n        }\n        _3355 = _3363;\n    }\n    if (_3355 < 0.5)\n    {\n        return -1;\n    }\n    int _3390 = int(_3355 + 0.5);\n    int _3394 = (_3390 >> 14) & 15;\n    int _3396 = 32 >> _3394;\n    n = _3396;\n    float _3399 = float(_3396);\n    page = ivec2(clamp(floor(_3308 * _3399), vec2(0.0), vec2(float(_3396 - 1))));\n    int _3411 = (_3390 & 16383) - 1;\n    int _3416 = int(fa_shadows[44].w + 0.5);\n    float _3427 = ((2.0 * face.z) * q.z) / (_3399 * 128.0);\n    float _3432;\n    if (biases.y > 0.0)\n    {\n        _3432 = biases.y;\n    }\n    else\n    {\n        _3432 = 1.5 * _3427;\n    }\n    vec3 _3446 = q + (dq * _3432);\n    float _3454 = _3446.z;\n    int _3474 = _3411 / _3416;\n    vec2 _3484 = vec2(float(_3411 - (_3474 * _3416)), float(_3474)) * 136.0;\n    uv = ((_3484 + vec2(4.0)) + clamp(((((_3446.xy / vec2((2.0 * face.z) * max(_3454, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3484 + vec2(0.5)) / fa_shadows[46].xy, (_3484 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3514;\n    if (biases.x > 0.0)\n    {\n        _3514 = biases.x;\n    }\n    else\n    {\n        _3514 = 1.5 * _3427;\n    }\n    z = vec4(_3454 - (_3514 * (1.0 + (0.5 * biases.z))), _3427, (_3427 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3390 >> 18);\n    return _3394;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2494 = fa_shadow_depth(param, param_1);\n    float _2498;\n    if (conv.x < 0.5)\n    {\n        _2498 = _2494;\n    }\n    else\n    {\n        _2498 = (conv.y * conv.z) / (conv.z - (_2494 * (conv.z - conv.y)));\n    }\n    return _2498;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2396;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2396 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2396 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2396, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2544 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2550 = vec2(cos(_2544), sin(_2544));\n    vec2 dir = _2550;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2559;\n        if (k < 0.0)\n        {\n            _2559 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2559 = k;\n        }\n        float _2582 = clamp((_2559 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2600 = sqrt((float(i) + 0.5) * 0.0625) * _2582;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2600));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2614 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2614 < (zr - (_2600 * plane)))\n            {\n                sum += _2614;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2642 = sum / cnt;\n        float _2652;\n        if (k < 0.0)\n        {\n            _2652 = (-k) / max(_2642, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2652 = k;\n        }\n        fa_shadow_want = ((max(zr - _2642, 0.0) * unit) * _2652) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2550;\n    }\n    float lit = 0.0;\n    int _2686 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2686; i_1++)\n    {\n        float _2705 = sqrt((float(i_1) + 0.5) / float(_2686)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2705));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2705 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2686);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3548 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3555;\n    if (!_3548)\n    {\n        _3555 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3555 = _3548;\n    }\n    if (_3555)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3568 = fa_light_texel(param);\n    float _3569 = _3568.x;\n    if (_3569 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3578 = int(_3569 + 0.5);\n    int param_1 = _3578;\n    vec4 _3582 = fa_light_texel(param_1);\n    int param_2 = _3578 + 1;\n    vec4 _3587 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3590 = _3582.y;\n    if (_3590 > 0.0)\n    {\n        float _3607 = 1.0 - smoothstep(0.75 * _3590, _3590, length(world - fa_shadows[27].xyz));\n        fade = _3607;\n        if (_3607 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3615 = _3582.x;\n    bool _3616 = _3615 > 2.5;\n    int face = 0;\n    bool _3620 = _3615 > 3.5;\n    bool _3632;\n    if (!_3620)\n    {\n        bool _3625 = !_3616;\n        bool _3631;\n        if (_3625)\n        {\n            _3631 = _3615 > 1.5;\n        }\n        else\n        {\n            _3631 = _3625;\n        }\n        _3632 = _3631;\n    }\n    else\n    {\n        _3632 = _3620;\n    }\n    if (_3632)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3646 = clamp(dot(n, l), 0.0, 1.0);\n    float _3652 = sqrt(1.0 - (_3646 * _3646));\n    int _3657 = int(_3582.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3616)\n    {\n        int param_4 = _3578 + 2;\n        vec4 _3676 = fa_light_texel(param_4);\n        int param_5 = (_3578 + 3) + face;\n        vec4 _3683 = fa_light_texel(param_5);\n        if (_3683.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3694 = world - lpos;\n        vec3 axis;\n        if (_3620)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3694;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3652;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3578 + 4;\n            vec3 _3724 = fa_light_texel(param_12).xyz;\n            int param_13 = _3578 + 5;\n            vec3 _3730 = fa_light_texel(param_13).xyz;\n            int param_14 = _3578 + 6;\n            vec3 _3736 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3694, _3724), dot(_3694, _3730), dot(_3694, _3736));\n            vec3 _3756 = vec3(dot(n, _3724), dot(n, _3730), dot(n, _3736));\n            axis = _3756;\n            dq = _3756 * _3652;\n        }\n        planes = _3676.xy;\n        bool _3766 = q.z < _3676.x;\n        bool _3775;\n        if (!_3766)\n        {\n            _3775 = q.z > planes.y;\n        }\n        else\n        {\n            _3775 = _3766;\n        }\n        bool _3788;\n        if (!_3775)\n        {\n            _3788 = abs(q.x) > (_3676.w * q.z);\n        }\n        else\n        {\n            _3788 = _3775;\n        }\n        bool _3801;\n        if (!_3788)\n        {\n            _3801 = abs(q.y) > (_3676.w * q.z);\n        }\n        else\n        {\n            _3801 = _3788;\n        }\n        if (_3801)\n        {\n            return 1.0;\n        }\n        float _3808 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3587.xy, min(sqrt(1.0 - (_3808 * _3808)) / max(abs(dot(n, _3694)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3683.xy, _3676.w, 0.0);\n        int _3881 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3676.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3587.z)), int(_3683.z + 0.5), 5);\n        own = _3881;\n        bool _3886 = (_3657 == 2) && (_3881 < 5);\n        wide = _3886;\n        tries = _3886 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3895 = (_3578 + 2) + (face * 6);\n        int param_15 = _3895;\n        int param_16 = _3895 + 1;\n        int param_17 = _3895 + 3;\n        vec4 _3909 = fa_light_texel(param_17);\n        int param_18 = _3895 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3895 + 5;\n        vec4 _3918 = fa_light_texel(param_19);\n        float _3930 = _3918.x * max(dot(_3909, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3947 = clamp(dot(n, _3909.xyz), -1.0, 1.0);\n        float _3966 = min(sqrt(1.0 - (_3947 * _3947)) / max(abs(dot(n, world - lpos)) / max(dot(_3909, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3969 = _3587.y;\n        float _3971;\n        if (_3969 > 0.0)\n        {\n            _3971 = _3969;\n        }\n        else\n        {\n            _3971 = 1.5 * _3930;\n        }\n        vec4 _3991 = vec4(world + (n * (_3971 * _3652)), 1.0);\n        float _3995 = dot(_3909, _3991);\n        if (_3995 < _3918.y)\n        {\n            return 1.0;\n        }\n        vec2 _4012 = vec2(dot(fa_light_texel(param_15), _3991), dot(fa_light_texel(param_16), _3991)) / vec2(_3995);\n        uv = _4012;\n        bool _4017 = _4012.x < rect.x;\n        bool _4026;\n        if (!_4017)\n        {\n            _4026 = uv.x > rect.z;\n        }\n        else\n        {\n            _4026 = _4017;\n        }\n        bool _4035;\n        if (!_4026)\n        {\n            _4035 = uv.y < rect.y;\n        }\n        else\n        {\n            _4035 = _4026;\n        }\n        bool _4044;\n        if (!_4035)\n        {\n            _4044 = uv.y > rect.w;\n        }\n        else\n        {\n            _4044 = _4035;\n        }\n        if (_4044)\n        {\n            return 1.0;\n        }\n        float _4050 = _3587.x;\n        float _4052;\n        if (_4050 > 0.0)\n        {\n            _4052 = _4050;\n        }\n        else\n        {\n            _4052 = 1.5 * _3930;\n        }\n        z = vec4(_3995 - (_4052 * (1.0 + (0.5 * _3966))), _3930, (_3930 * min(_3966, 3.0)) * 0.5, 0.0);\n        planes = _3918.yz;\n    }\n    float s = -1.0;\n    int _4092;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4124;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3616)\n        {\n            if (wide)\n            {\n                _4092 = min((own + 2), 5);\n            }\n            else\n            {\n                _4092 = own;\n            }\n            int param_20 = _4092;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4113 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4113;\n            if (_4113 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4124 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4124 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3657;\n        float param_37 = _3582.w;\n        float param_38 = _4124;\n        float _4167 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4167 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4167;\n        if (_3616)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4187;\n    if (s < 0.0)\n    {\n        _4187 = 1.0;\n    }\n    else\n    {\n        _4187 = mix(1.0, s, fade);\n    }\n    return _4187;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5126 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5132;\n    if (_5126)\n    {\n        _5132 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5132 = _5126;\n    }\n    bool _5138;\n    if (_5132)\n    {\n        _5138 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5138 = _5132;\n    }\n    if (_5138)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5150 = fa_light_texel(param);\n        float _5151 = _5150.z;\n        if (_5151 > 0.5)\n        {\n            traced = true;\n            float _5164 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5169 = fa_rt_slope;\n            float _5170 = ((0.00200000009499490261077880859375 * _5164) + 0.00999999977648258209228515625) + _5169;\n            vec4 _5176 = vec4(world, 1.0);\n            float _5181 = dot(fa_mesh_fs_params[28], _5176);\n            if (_5181 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5198 = vec2(dot(fa_mesh_fs_params[26], _5176), dot(fa_mesh_fs_params[27], _5176)) / vec2(_5181);\n                float _5203 = (_5198.x * 0.5) + 0.5;\n                float _5207;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5207 = (_5198.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5207 = 0.5 - (_5198.y * 0.5);\n                }\n                bool _5223 = _5203 >= 0.0;\n                bool _5229;\n                if (_5223)\n                {\n                    _5229 = _5203 < 1.0;\n                }\n                else\n                {\n                    _5229 = _5223;\n                }\n                bool _5235;\n                if (_5229)\n                {\n                    _5235 = _5207 >= 0.0;\n                }\n                else\n                {\n                    _5235 = _5229;\n                }\n                bool _5241;\n                if (_5235)\n                {\n                    _5241 = _5207 < 1.0;\n                }\n                else\n                {\n                    _5241 = _5235;\n                }\n                if (_5241)\n                {\n                    ivec2 _5248 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5259 = clamp(ivec2(vec2(_5203, _5207) * fa_mesh_fs_params[24].zw), ivec2(0), _5248 - ivec2(1));\n                    bool _5262 = _5151 < 1.5;\n                    float _5263;\n                    if (_5262)\n                    {\n                        _5263 = 1.0;\n                    }\n                    else\n                    {\n                        _5263 = (_5151 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5277 = texelFetch(fa_screen_tex_fa_shadow_smp, _5259, 0);\n                    bool _5280 = _5277.w > 0.5;\n                    bool _5290;\n                    if (_5280)\n                    {\n                        _5290 = abs(_5164 - _5277.x) <= _5170;\n                    }\n                    else\n                    {\n                        _5290 = _5280;\n                    }\n                    if (_5290)\n                    {\n                        best = mod(floor(_5277.z / _5263), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5259;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5259 + ivec2(-1);\n                        ivec2 param_2 = _5248;\n                        float param_3 = _5164;\n                        float param_4 = _5170;\n                        float param_5 = _5263;\n                        float param_6 = best;\n                        float _5315 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5315;\n                        ivec2 param_7 = _5259 + ivec2(0, -1);\n                        ivec2 param_8 = _5248;\n                        float param_9 = _5164;\n                        float param_10 = _5170;\n                        float param_11 = _5263;\n                        float param_12 = _5315;\n                        float _5330 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5330;\n                        ivec2 param_13 = _5259 + ivec2(1, -1);\n                        ivec2 param_14 = _5248;\n                        float param_15 = _5164;\n                        float param_16 = _5170;\n                        float param_17 = _5263;\n                        float param_18 = _5330;\n                        float _5345 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5345;\n                        ivec2 param_19 = _5259 + ivec2(-1, 0);\n                        ivec2 param_20 = _5248;\n                        float param_21 = _5164;\n                        float param_22 = _5170;\n                        float param_23 = _5263;\n                        float param_24 = _5345;\n                        float _5360 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5360;\n                        ivec2 param_25 = _5259 + ivec2(1, 0);\n                        ivec2 param_26 = _5248;\n                        float param_27 = _5164;\n                        float param_28 = _5170;\n                        float param_29 = _5263;\n                        float param_30 = _5360;\n                        float _5375 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5375;\n                        ivec2 param_31 = _5259 + ivec2(-1, 1);\n                        ivec2 param_32 = _5248;\n                        float param_33 = _5164;\n                        float param_34 = _5170;\n                        float param_35 = _5263;\n                        float param_36 = _5375;\n                        float _5390 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5390;\n                        ivec2 param_37 = _5259 + ivec2(0, 1);\n                        ivec2 param_38 = _5248;\n                        float param_39 = _5164;\n                        float param_40 = _5170;\n                        float param_41 = _5263;\n                        float param_42 = _5390;\n                        float _5405 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5405;\n                        ivec2 param_43 = _5259 + ivec2(1);\n                        ivec2 param_44 = _5248;\n                        float param_45 = _5164;\n                        float param_46 = _5170;\n                        float param_47 = _5263;\n                        float param_48 = _5405;\n                        float _5420 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5420;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5439 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5248.x, 0), 0);\n                        float _5443;\n                        if (_5262)\n                        {\n                            _5443 = _5439.y;\n                        }\n                        else\n                        {\n                            float _5451;\n                            if (_5151 < 2.5)\n                            {\n                                _5451 = _5439.z;\n                            }\n                            else\n                            {\n                                _5451 = _5439.w;\n                            }\n                            _5443 = _5451;\n                        }\n                        if (_5443 < 16777214.0)\n                        {\n                            float param_49 = _5443;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5470 = !traced;\n    bool _5477;\n    if (!_5470)\n    {\n        _5477 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5477 = _5470;\n    }\n    if (_5477)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5490 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5490;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2435;\n    if (i == 0)\n    {\n        _2435 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2453;\n        if (i == 1)\n        {\n            _2453 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2461;\n            if (i == 2)\n            {\n                _2461 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2461 = fa_shadows[24].w;\n            }\n            _2453 = _2461;\n        }\n        _2435 = _2453;\n    }\n    return _2435;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2751 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2756 = clamp(dot(n, l), 0.0, 1.0);\n    float _2762 = sqrt(1.0 - (_2756 * _2756));\n    float _2770 = min(_2762 / max(_2756, 0.20000000298023223876953125), 4.0);\n    float _2775;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2775 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2775 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2800 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2775 * _2762)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2800.xy;\n    z = vec4(0.0);\n    float _2808 = _2800.x;\n    bool _2811 = _2808 < rect.x;\n    bool _2820;\n    if (!_2811)\n    {\n        _2820 = _2808 > rect.z;\n    }\n    else\n    {\n        _2820 = _2811;\n    }\n    bool _2829;\n    if (!_2820)\n    {\n        _2829 = _2800.y < rect.y;\n    }\n    else\n    {\n        _2829 = _2820;\n    }\n    bool _2838;\n    if (!_2829)\n    {\n        _2838 = _2800.y > rect.w;\n    }\n    else\n    {\n        _2838 = _2829;\n    }\n    bool _2845;\n    if (!_2838)\n    {\n        _2845 = _2800.z > 1.0;\n    }\n    else\n    {\n        _2845 = _2838;\n    }\n    if (_2845)\n    {\n        return false;\n    }\n    float _2854;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2854 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2854 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2800.z - ((_2854 * (1.0 + (0.5 * _2770))) / _2751), fa_shadows[ci * 1 + 20].x, _2751, ((fa_shadows[ci * 1 + 20].x * min(_2770, 3.0)) * 0.5) / _2751);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2904 = fa_vsm_texel(param);\n    int _2907 = entry & 3;\n    float _2910;\n    if (_2907 == 0)\n    {\n        _2910 = _2904.x;\n    }\n    else\n    {\n        float _2918;\n        if (_2907 == 1)\n        {\n            _2918 = _2904.y;\n        }\n        else\n        {\n            float _2926;\n            if (_2907 == 2)\n            {\n                _2926 = _2904.z;\n            }\n            else\n            {\n                _2926 = _2904.w;\n            }\n            _2918 = _2926;\n        }\n        _2910 = _2918;\n    }\n    return _2910;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2953 = 0.125 * exp2(float(level));\n    float _2959 = exp2(float(got - level));\n    float _2982 = _2953 * _2959;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2953)) + vec2(0.5))) / vec2(_2959)) * _2982), _2982, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3001 = 0.125 * exp2(float(level));\n    vec2 _3010 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3001));\n    float _3012 = _3010.x;\n    bool _3013 = _3012 < 0.0;\n    bool _3020;\n    if (!_3013)\n    {\n        _3020 = _3010.y < 0.0;\n    }\n    else\n    {\n        _3020 = _3013;\n    }\n    bool _3027;\n    if (!_3020)\n    {\n        _3027 = _3012 >= 64.0;\n    }\n    else\n    {\n        _3027 = _3020;\n    }\n    bool _3034;\n    if (!_3027)\n    {\n        _3034 = _3010.y >= 64.0;\n    }\n    else\n    {\n        _3034 = _3027;\n    }\n    if (_3034)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3050 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3010)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3050.y * 64) + _3050.x;\n    float _3062 = fa_vsm_entry(param, param_1);\n    if (_3062 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3074 = (int(_3062 + 0.5) >> 14) & 15;\n    if (_3074 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3074;\n        vec2 param_4 = _3010;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3062);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3010 * _3001), _3001, _3062);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3111 = int(found.w + 0.5);\n    int _3119 = (_3111 & 16383) - 1;\n    int _3125 = int(fa_shadows[44].w + 0.5);\n    float _3129 = found.z * 0.0078125;\n    float _3134;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3134 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3134 = found.z * 0.01171875;\n    }\n    float _3147 = _3134 * b.z;\n    int _3173 = _3119 / _3125;\n    vec2 _3184 = vec2(float(_3119 - (_3173 * _3125)), float(_3173)) * 136.0;\n    uv = ((_3184 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3147)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3184 + vec2(0.5)) / fa_shadows[46].xy, (_3184 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3218 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3223;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3223 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3223 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3147)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3223 * (1.0 + (0.5 * b.w))) / _3218), _3129, _3218, ((_3129 * min(b.w, 3.0)) * 0.5) / _3218);\n    fa_vsm_fresh = float(_3111 >> 18);\n    return (_3111 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4207 = int(fa_shadows[25].x + 0.5);\n    if (_4207 < 1)\n    {\n        return 1.0;\n    }\n    bool _4216 = fa_shadows[29].y > 0.5;\n    float _4226 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4229;\n    if (_4216)\n    {\n        _4229 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4207 - 1;\n        _4229 = fa_shadow_split_at(param);\n    }\n    if (_4226 > _4229)\n    {\n        return 1.0;\n    }\n    int _4251 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4216)\n    {\n        int _4268 = int(fa_shadows[45].w + 0.5);\n        float _4283 = log2(max(((fa_shadows[45].x * _4226) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4288 = clamp(int(floor(_4283)), 0, _4268);\n        own = _4288;\n        if (((fa_shadows[25].y > 0.0) && (_4283 > 0.0)) && (_4288 < _4268))\n        {\n            t = clamp((fract(_4283) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4313 = (_4251 == 2) && (own < _4268);\n        wide = _4313;\n        int _4315;\n        if (_4313)\n        {\n            _4315 = min((own + 2), _4268);\n        }\n        else\n        {\n            _4315 = own;\n        }\n        m = _4315;\n        end = _4268 + 1;\n        tries = _4268 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4331 = _4207 > 1;\n        bool _4338;\n        if (_4331)\n        {\n            _4338 = _4226 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4338 = _4331;\n        }\n        if (_4338)\n        {\n            m = 1;\n        }\n        bool _4342 = _4207 > 2;\n        bool _4349;\n        if (_4342)\n        {\n            _4349 = _4226 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4349 = _4342;\n        }\n        if (_4349)\n        {\n            m = 2;\n        }\n        bool _4353 = _4207 > 3;\n        bool _4360;\n        if (_4353)\n        {\n            _4360 = _4226 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4360 = _4353;\n        }\n        if (_4360)\n        {\n            m = 3;\n        }\n        int _4364 = min(_4207, 4);\n        end = _4364;\n        tries = _4364;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4216)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4400 = clamp(dot(n, l), 0.0, 1.0);\n        float _4406 = sqrt(1.0 - (_4400 * _4400));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4406, min(_4406 / max(_4400, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4499;\n    int _4570;\n    float _4598;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4216)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4453 = fa_vsm_page_at(param_1, param_2);\n            float _4455 = _4453.w;\n            bool _4456 = _4455 >= 0.0;\n            has = _4456;\n            none = (_4455 > (-1.5)) && (!_4456);\n            if (_4456)\n            {\n                vec4 param_3 = _4453;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4476 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4476;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4492 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4492;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4499 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4499 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4251;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4499;\n            float _4541 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4541;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4570 = end;\n            }\n            else\n            {\n                _4570 = m + 1;\n            }\n            m = _4570;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4216)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4598 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4598 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4617 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4598, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4226 - (fa_shadow_split_at(param_29) - _4617)) / _4617, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4216)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4216)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4666 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4226 - (fa_shadows[24].x - _4666)) / _4666, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4687;\n        if ((found + 1) < _4207)\n        {\n            _4687 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4687 = 1.0;\n        }\n        s = mix(s, _4687, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _4877 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4883;\n    if (_4877)\n    {\n        _4883 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4883 = _4877;\n    }\n    if (_4883)\n    {\n        float _4897 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4905 = vec4(fa_world_pos, 1.0);\n        float _4911 = dot(fa_mesh_fs_params[28], _4905);\n        if (_4911 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4930 = vec2(dot(fa_mesh_fs_params[26], _4905), dot(fa_mesh_fs_params[27], _4905)) / vec2(_4911);\n            float _4935 = (_4930.x * 0.5) + 0.5;\n            float _4939;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4939 = (_4930.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4939 = 0.5 - (_4930.y * 0.5);\n            }\n            bool _4955 = _4935 >= 0.0;\n            bool _4961;\n            if (_4955)\n            {\n                _4961 = _4935 < 1.0;\n            }\n            else\n            {\n                _4961 = _4955;\n            }\n            bool _4967;\n            if (_4961)\n            {\n                _4967 = _4939 >= 0.0;\n            }\n            else\n            {\n                _4967 = _4961;\n            }\n            bool _4973;\n            if (_4967)\n            {\n                _4973 = _4939 < 1.0;\n            }\n            else\n            {\n                _4973 = _4967;\n            }\n            if (_4973)\n            {\n                ivec2 _4989 = clamp(ivec2(vec2(_4935, _4939) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _4997 = texelFetch(fa_screen_tex_fa_shadow_smp, _4989, 0);\n                bool _5000 = _4997.w > 0.5;\n                bool _5016;\n                if (_5000)\n                {\n                    _5016 = abs(_4897 - _4997.x) <= (((0.00200000009499490261077880859375 * _4897) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5016 = _5000;\n                }\n                if (_5016)\n                {\n                    rt_hit = true;\n                    rt_vis = _4997.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5036 = texelFetch(fa_screen_tex_fa_shadow_smp, _4989 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5037 = _5036.x;\n                        if (_5037 < 16777214.0)\n                        {\n                            float param = _5037;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5050 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5050)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5063 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5063;\n    }\n    if (rt_hit)\n    {\n        float _5068;\n        if (_5050)\n        {\n            _5068 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5068 = rt_vis;\n        }\n        return _5068;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7189 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7196;\n    if (!_7189)\n    {\n        _7196 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7196 = _7189;\n    }\n    if (_7196)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7209 = fa_light_texel(param);\n    float _7210 = _7209.y;\n    float len = _7210;\n    if (_7210 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7220 = fa_mesh_fs_params[71].x > 0.0;\n    bool _7228;\n    if (_7220)\n    {\n        _7228 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _7228 = _7220;\n    }\n    vec4 _7229;\n    if (_7228)\n    {\n        _7229 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _7229 = fa_mesh_fs_params[0];\n    }\n    float _7240 = length(world - _7229.xyz);\n    float _7249 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7240);\n    if (_7249 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7255 = len;\n    float _7258 = min(_7255, 0.89999997615814208984375 * dist);\n    len = _7258;\n    float _7263 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7240);\n    float _7268 = _7263 + (0.5 * _7258);\n    vec3 _7274 = world + (gn * _7263);\n    float _7276 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7337;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7291 = (float(k) + _7276) * 0.083333335816860198974609375;\n        vec3 _7299 = _7274 + (l * (_7291 * len));\n        vec4 _7305 = vec4(_7299, 1.0);\n        float _7310 = dot(fa_mesh_fs_params[28], _7305);\n        if (_7310 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7328 = vec2(dot(fa_mesh_fs_params[26], _7305), dot(fa_mesh_fs_params[27], _7305)) / vec2(_7310);\n        float _7332 = _7328.x * 0.5;\n        float _7333 = _7332 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7337 = (_7328.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7337 = 0.5 - (_7328.y * 0.5);\n        }\n        bool _7353 = _7333 < 0.0;\n        bool _7360;\n        if (!_7353)\n        {\n            _7360 = _7333 >= 1.0;\n        }\n        else\n        {\n            _7360 = _7353;\n        }\n        bool _7367;\n        if (!_7360)\n        {\n            _7367 = _7337 < 0.0;\n        }\n        else\n        {\n            _7367 = _7360;\n        }\n        bool _7374;\n        if (!_7367)\n        {\n            _7374 = _7337 >= 1.0;\n        }\n        else\n        {\n            _7374 = _7367;\n        }\n        if (_7374)\n        {\n            break;\n        }\n        vec4 _7398 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7333, _7337) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7398.w < 0.5)\n        {\n            continue;\n        }\n        float _7416 = (dot(fa_mesh_fs_params[29].xyz, _7299) + fa_mesh_fs_params[29].w) - _7398.x;\n        if ((_7416 > _7263) && (_7416 < _7268))\n        {\n            occ = max(occ, (1.0 - (_7291 * _7291)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7333, 0.5 - _7332), min(_7337, 1.0 - _7337))));\n        }\n    }\n    return 1.0 - (occ * _7249);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7586 = fa_baked_keep(param);\n    if (_7586 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7612 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _12855 = _7612.color;\n    float _12856 = _7612.attenuation;\n    float _12857 = _7612.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _7616 = shadow_always || fa_light_is_area;\n    bool _7623;\n    if (!_7616)\n    {\n        _7623 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _7623 = _7616;\n    }\n    bool _7632;\n    if (!_7623)\n    {\n        _7632 = dot(seen, _7612.direction) > 0.0;\n    }\n    else\n    {\n        _7632 = _7623;\n    }\n    bool _7641;\n    if (!_7632)\n    {\n        _7641 = dot(coat, _7612.direction) > 0.0;\n    }\n    else\n    {\n        _7641 = _7632;\n    }\n    bool _7648;\n    if (_7641)\n    {\n        _7648 = _7612.type == 0;\n    }\n    else\n    {\n        _7648 = _7641;\n    }\n    if (_7648 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7612.direction;\n        float _7659 = fa_shadow_factor(param_5, param_6);\n        _12857 = _7659;\n        _12855 = (_12855 * _7659) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7676;\n        if (_7641)\n        {\n            _7676 = _7612.type != 0;\n        }\n        else\n        {\n            _7676 = _7641;\n        }\n        bool _7682;\n        if (_7676)\n        {\n            _7682 = _12856 > 0.0;\n        }\n        else\n        {\n            _7682 = _7676;\n        }\n        if (_7682)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7612.direction;\n            float _7701 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12857 = _7701;\n            _12855 = (_12855 * _7701) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7720;\n    if (_7641)\n    {\n        _7720 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _7720 = _7641;\n    }\n    bool _7726;\n    if (_7720)\n    {\n        _7726 = _12856 > 0.0;\n    }\n    else\n    {\n        _7726 = _7720;\n    }\n    if (_7726)\n    {\n        float _7733;\n        if (_7612.type == 0)\n        {\n            _7733 = 1000000000.0;\n        }\n        else\n        {\n            _7733 = _7612._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7612.direction;\n        float param_18 = _7733;\n        float _7751 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12857 *= _7751;\n        _12855 *= _7751;\n    }\n    float _7764 = _12856;\n    float _7765 = _7764 * _7586;\n    _12856 = _7765;\n    vec3 _7769 = _12855;\n    vec3 _7770 = _7769 * _7586;\n    _12855 = _7770;\n    return LightSample(_7612.direction, _7770, _7765, _12857, _7612._distance, _7612.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4731 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4734;\n            if (_4731 == 0)\n            {\n                _4734 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4742;\n                if (_4731 == 1)\n                {\n                    _4742 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4750;\n                    if (_4731 == 2)\n                    {\n                        _4750 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4758;\n                        if (_4731 == 3)\n                        {\n                            _4758 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4768 = bvec3(_4731 == 4);\n                            _4758 = vec3(_4768.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4768.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4768.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4750 = _4758;\n                    }\n                    _4742 = _4750;\n                }\n                _4734 = _4742;\n            }\n            paint = mix(_4734, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4790 = int(fa_shadows[25].x + 0.5);\n    float _4800 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4803 = _4790 > 0;\n    bool _4812;\n    if (_4803)\n    {\n        int param = _4790 - 1;\n        _4812 = _4800 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4812 = _4803;\n    }\n    if (_4812)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4816 = _4790 > 1;\n        bool _4823;\n        if (_4816)\n        {\n            _4823 = _4800 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4823 = _4816;\n        }\n        if (_4823)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4827 = _4790 > 2;\n        bool _4834;\n        if (_4827)\n        {\n            _4834 = _4800 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4834 = _4827;\n        }\n        if (_4834)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4838 = _4790 > 3;\n        bool _4845;\n        if (_4838)\n        {\n            _4845 = _4800 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4845 = _4838;\n        }\n        if (_4845)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _11660 = int(fa_pv_info.x + 0.5);\n    vec3 _11664;\n    if (_11660 == 0)\n    {\n        _11664 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _11671;\n        if (_11660 == 1)\n        {\n            _11671 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _11681 = bvec3(_11660 == 2);\n            _11671 = vec3(_11681.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _11681.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _11681.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _11664 = _11671;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _11664 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8238 = ivec2(frag) & ivec2(3);\n    int _8241 = _8238.x;\n    int _8244 = _8238.y;\n    int _8245 = _8244 & 1;\n    int _8258 = _8244 >> 1;\n    return (float((4 * ((2 * ((_8241 & 1) ^ _8245)) + _8245)) + ((2 * ((_8241 >> 1) ^ _8258)) + _8258)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8281 = fa_mesh_fs_params[55].z > 0.5;\n    if (_8281)\n    {\n        vec3 param = c;\n        vec3 _8286 = fa_linear_to_srgb(param);\n        c = _8286;\n    }\n    float _8291 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _8296;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _8306;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _8306 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _8306 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8306, 0.0);\n        _8296 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8296 = 0.5;\n    }\n    c = floor((c * _8291) + vec3(_8296)) / vec3(_8291);\n    if (_8281)\n    {\n        vec3 param_2 = c;\n        vec3 _8336 = fa_srgb_to_linear(param_2);\n        c = _8336;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _12416 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12416 = -_12416;\n    }\n    vec2 param = fa_uv;\n    vec2 _11913 = fa_retro_uv(param);\n    bool _11920 = fa_mesh_fs_params[71].x > 0.0;\n    bool _11928;\n    if (_11920)\n    {\n        _11928 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _11928 = _11920;\n    }\n    vec4 _11929;\n    if (_11928)\n    {\n        _11929 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _11929 = fa_mesh_fs_params[0];\n    }\n    vec3 _11941 = normalize(_11929.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _12416, fa_world_tangent, _11913, fa_vertex_color, _11941, gl_FrontFacing);\n    Surface _11949 = fa_standard_surface(param_2);\n    vec3 _12455 = _11949.albedo;\n    float _12456 = _11949.alpha;\n    vec3 _12457 = _11949.normal;\n    float _12458 = _11949.metallic;\n    float _12459 = _11949.roughness;\n    float _12460 = _11949.occlusion;\n    vec3 _12461 = _11949.emission;\n    float _12462 = _11949.clearcoat;\n    float _12463 = _11949.clearcoat_roughness;\n    vec3 _12464 = _11949.sheen_color;\n    float _12465 = _11949.sheen_roughness;\n    float _12466 = _11949.anisotropy;\n    float _12467 = _11949.anisotropy_rotation;\n    float _12468 = _11949.specular;\n    float _12469 = _11949.ior;\n    vec3 _12470 = _11949.specular_color;\n    float _12471 = _11949.transmission;\n    float _12472 = _11949.thickness;\n    vec3 _12473 = _11949.attenuation_color;\n    float _12474 = _11949.attenuation_distance;\n    float _12475 = _11949.hair;\n    float _12476 = _11949.hair_shift;\n    float _12477 = _11949.hair_secondary_shift;\n    vec3 _12478 = _11949.hair_secondary_color;\n    float _12479 = _11949.hair_wrap;\n    vec2 _12480 = _11949.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _12416, fa_world_tangent, _11913, fa_vertex_color, _11941, gl_FrontFacing);\n    Surface param_4 = _11949;\n    surface(param_3, param_4);\n    _12455 = param_4.albedo;\n    _12456 = param_4.alpha;\n    _12457 = param_4.normal;\n    _12458 = param_4.metallic;\n    _12459 = param_4.roughness;\n    _12460 = param_4.occlusion;\n    _12461 = param_4.emission;\n    _12462 = param_4.clearcoat;\n    _12463 = param_4.clearcoat_roughness;\n    _12464 = param_4.sheen_color;\n    _12465 = param_4.sheen_roughness;\n    _12466 = param_4.anisotropy;\n    _12467 = param_4.anisotropy_rotation;\n    _12468 = param_4.specular;\n    _12469 = param_4.ior;\n    _12470 = param_4.specular_color;\n    _12471 = param_4.transmission;\n    _12472 = param_4.thickness;\n    _12473 = param_4.attenuation_color;\n    _12474 = param_4.attenuation_distance;\n    _12475 = param_4.hair;\n    _12476 = param_4.hair_shift;\n    _12477 = param_4.hair_secondary_shift;\n    _12478 = param_4.hair_secondary_color;\n    _12479 = param_4.hair_wrap;\n    _12480 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _12416;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _12455 = param_7;\n    _12457 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_12455, _12456, _12457, _12458, _12459, _12460, _12461, _12462, _12463, _12464, _12465, _12466, _12467, _12468, _12469, _12470, _12471, _12472, _12473, _12474, _12475, _12476, _12477, _12478, _12479, _12480);\n        vec3 param_10 = _12416;\n        fa_apply_weather(param_9, param_10);\n        _12455 = param_9.albedo;\n        _12456 = param_9.alpha;\n        _12457 = param_9.normal;\n        _12458 = param_9.metallic;\n        _12459 = param_9.roughness;\n        _12460 = param_9.occlusion;\n        _12461 = param_9.emission;\n        _12462 = param_9.clearcoat;\n        _12463 = param_9.clearcoat_roughness;\n        _12464 = param_9.sheen_color;\n        _12465 = param_9.sheen_roughness;\n        _12466 = param_9.anisotropy;\n        _12467 = param_9.anisotropy_rotation;\n        _12468 = param_9.specular;\n        _12469 = param_9.ior;\n        _12470 = param_9.specular_color;\n        _12471 = param_9.transmission;\n        _12472 = param_9.thickness;\n        _12473 = param_9.attenuation_color;\n        _12474 = param_9.attenuation_distance;\n        _12475 = param_9.hair;\n        _12476 = param_9.hair_shift;\n        _12477 = param_9.hair_secondary_shift;\n        _12478 = param_9.hair_secondary_color;\n        _12479 = param_9.hair_wrap;\n        _12480 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _12455;\n    }\n    else\n    {\n        vec3 _12000 = _12457;\n        vec3 _12001 = normalize(_12000);\n        bool _12007 = fa_mesh_fs_params[54].y > 0.5;\n        bool _12013;\n        if (_12007)\n        {\n            _12013 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _12013 = _12007;\n        }\n        if (_12013)\n        {\n            vec3 param_11 = _12001;\n            vec3 param_12 = _11941;\n            fa_pv_apply(param_11, param_12);\n        }\n        _12457 = _12001;\n        vec3 param_13 = _12001;\n        SurfaceInput param_14 = SurfaceInput(fa_world_pos, _12416, fa_world_tangent, _11913, fa_vertex_color, _11941, gl_FrontFacing);\n        Surface param_15 = Surface(_12455, _12456, _12457, _12458, _12459, _12460, _12461, _12462, _12463, _12464, _12465, _12466, _12467, _12468, _12469, _12470, _12471, _12472, _12473, _12474, _12475, _12476, _12477, _12478, _12479, _12480);\n        vec3 param_16 = fa_indirect_diffuse(param_13);\n        vec3 lit = ambient(param_14, param_15, param_16);\n        int _12036 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _12036; ln++)\n        {\n            int param_17 = ln;\n            int _12049 = fa_cl_light(param_17);\n            int param_18 = _12049;\n            if (fa_baked_keep(param_18) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _12049;\n            vec3 param_20 = fa_world_pos;\n            vec3 param_21 = _12416;\n            vec3 param_22 = _12416;\n            vec3 param_23 = _12416;\n            bool param_24 = true;\n            LightSample _12070 = fa_light_shadowed(param_19, param_20, param_21, param_22, param_23, param_24);\n            SurfaceInput param_25 = SurfaceInput(fa_world_pos, _12416, fa_world_tangent, _11913, fa_vertex_color, _11941, gl_FrontFacing);\n            Surface param_26 = Surface(_12455, _12456, _12457, _12458, _12459, _12460, _12461, _12462, _12463, _12464, _12465, _12466, _12467, _12468, _12469, _12470, _12471, _12472, _12473, _12474, _12475, _12476, _12477, _12478, _12479, _12480);\n            LightSample param_27 = _12070;\n            lit += light(param_25, param_26, param_27);\n        }\n        result = lit;\n    }\n    vec3 _12085 = result;\n    vec3 _12086 = _12085 + _12461;\n    result = _12086;\n    vec3 param_28 = _12086;\n    vec3 param_29 = fa_world_pos;\n    vec3 _12092 = fa_shadow_debug(param_28, param_29);\n    result = _12092;\n    vec3 param_30 = _12092;\n    result = fa_pv_debug(param_30);\n    bool _12098 = fa_mesh_fs_params[7].w > 0.0;\n    bool _12105;\n    if (!_12098)\n    {\n        _12105 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _12105 = _12098;\n    }\n    if (_12105)\n    {\n        bool _12121;\n        if (_11920)\n        {\n            _12121 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _12121 = _11920;\n        }\n        vec4 _12122;\n        if (_12121)\n        {\n            _12122 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _12122 = fa_mesh_fs_params[0];\n        }\n        vec3 _12132 = fa_world_pos - _12122.xyz;\n        float _12138 = dot(_12132, fa_mesh_fs_params[9].xyz);\n        bool _12142 = fa_mesh_fs_params[9].w > 0.5;\n        float _12143;\n        if (_12142)\n        {\n            _12143 = _12138;\n        }\n        else\n        {\n            _12143 = length(_12132);\n        }\n        float _12155 = _12143 - fa_mesh_fs_params[8].x;\n        if (_12155 > 0.0)\n        {\n            float _12164 = fa_mesh_fs_params[7].w * _12155;\n            float tau = _12164 * _12164;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _12180;\n                if (_12142)\n                {\n                    _12180 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _12138);\n                }\n                else\n                {\n                    bool _12200;\n                    if (_11920)\n                    {\n                        _12200 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _12200 = _11920;\n                    }\n                    vec4 _12201;\n                    if (_12200)\n                    {\n                        _12201 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _12201 = fa_mesh_fs_params[0];\n                    }\n                    _12180 = _12201.y;\n                }\n                float _12220 = mix(_12180, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _12143, 0.0, 1.0));\n                float _12224 = fa_world_pos.y - _12220;\n                float _12229 = _12220 - fa_mesh_fs_params[8].z;\n                float _12234 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _12237 = _12229 <= 0.0;\n                bool _12238 = !_12237;\n                bool _12244;\n                if (_12238)\n                {\n                    _12244 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12244 = _12237;\n                }\n                float _12245;\n                if (_12244)\n                {\n                    _12245 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _12245 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _12229, 80.0));\n                }\n                bool _12272;\n                if (_12238)\n                {\n                    _12272 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12272 = _12237;\n                }\n                float _12273;\n                if (_12272)\n                {\n                    _12273 = fa_mesh_fs_params[8].y * _12229;\n                }\n                else\n                {\n                    _12273 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12229, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _12298 = _12234 <= 0.0;\n                bool _12305;\n                if (!_12298)\n                {\n                    _12305 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12305 = _12298;\n                }\n                float _12306;\n                if (_12305)\n                {\n                    _12306 = fa_mesh_fs_params[8].y * _12234;\n                }\n                else\n                {\n                    _12306 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12234, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _12333;\n                if (abs(_12224) < 0.001000000047497451305389404296875)\n                {\n                    _12333 = _12245;\n                }\n                else\n                {\n                    _12333 = (_12306 - _12273) / _12224;\n                }\n                tau += (_12155 * max(_12333, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_12143 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_31 = result;\n        vec3 _12403 = fa_retro_depth(param_31);\n        result = _12403;\n    }\n    fa_frag_color = vec4(result, _12456);\n}\n\n",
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
            "inst_name": "_772",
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
            "inst_name": "_2447",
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
            "inst_name": "_772",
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
            "inst_name": "_2447",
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
            "inst_name": "_772",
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
            "inst_name": "_2447",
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
            "inst_name": "_772",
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
            "inst_name": "_2447",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _659;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _659 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _659 = uv;\n    }\n    return _659;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _200;\n    if (info.x < 0.0)\n    {\n        _200 = (-1.0) - info.x;\n    }\n    else\n    {\n        _200 = info.x;\n    }\n    int _212 = int(_200);\n    int param = _212 + (level >> 1);\n    vec4 _219 = fa_vt_texel(param);\n    vec2 _224;\n    if ((level & 1) == 0)\n    {\n        _224 = _219.xy;\n    }\n    else\n    {\n        _224 = _219.zw;\n    }\n    vec2 _243 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _246 = fract(uv);\n    vec2 _261 = min(floor((_246 * _243) * vec2(0.0078125)), ceil(_243 * vec2(0.0078125)) - vec2(1.0));\n    int _277 = (int(_224.x) + (int(_261.y) * int(_224.y))) + int(_261.x);\n    int param_1 = (_212 + 8) + (_277 >> 2);\n    vec4 _286 = fa_vt_texel(param_1);\n    int _290 = _277 & 3;\n    float _294;\n    if (_290 == 0)\n    {\n        _294 = _286.x;\n    }\n    else\n    {\n        float _302;\n        if (_290 == 1)\n        {\n            _302 = _286.y;\n        }\n        else\n        {\n            float _310;\n            if (_290 == 2)\n            {\n                _310 = _286.z;\n            }\n            else\n            {\n                _310 = _286.w;\n            }\n            _302 = _310;\n        }\n        _294 = _302;\n    }\n    float _324 = max(_294 - 1.0, 0.0);\n    float _329 = floor(_324 * 0.000244140625);\n    float _334 = _324 - (_329 * 4096.0);\n    float _339 = floor(_334 * 0.015625);\n    vec2 _355 = max(floor(info.yz * exp2(-_329)), vec2(1.0));\n    return vec4((((vec2(_334 - (_339 * 64.0), _339) * 136.0) + vec2(4.0)) + clamp((_246 * _355) - (min(floor(_261 * exp2(float(level) - _329)), ceil(_355 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _355 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _412 = dx * info.yz;\n    vec2 _417 = dy * info.yz;\n    float _421 = dot(_412, _412);\n    float _425 = dot(_417, _417);\n    float _447 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _458 = clamp((0.5 * log2(max(max(min(_421, _425), max(_421, _425) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _447);\n    float _461 = floor(_458);\n    weight = _458 - _461;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_461);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_461 + 1.0, _447));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _488 = dx * tap.zw;\n    vec2 _493 = dy * tap.zw;\n    float _501 = max(length(_488), length(_493)) * side;\n    float _505;\n    if (_501 > 4.0)\n    {\n        _505 = 4.0 / _501;\n    }\n    else\n    {\n        _505 = 1.0;\n    }\n    return vec4(_488 * _505, _493 * _505);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _547 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _553 = min(_547, vec2(128.0) - _547);\n    vec3 _568 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _578 = bvec3(min(_553.x, _553.y) < 2.0);\n    return vec4(vec3(_578.x ? vec3(0.0).x : _568.x, _578.y ? vec3(0.0).y : _568.y, _578.z ? vec3(0.0).z : _568.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _635 = fa_linear_to_srgb(param);\n        c = _635;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _643 = fa_srgb_to_linear(param_1);\n            c = _643;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _108;\n    if (i.front_facing)\n    {\n        _108 = i.world_normal;\n    }\n    else\n    {\n        _108 = -i.world_normal;\n    }\n    vec3 _132 = normalize(i.world_tangent.xyz - (_108 * dot(_108, i.world_tangent.xyz)));\n    vec3 _160 = normalize(((_132 * m.x) + ((cross(_108, _132) * i.world_tangent.w) * m.y)) + (_108 * m.z));\n    vec3 _163;\n    if (i.front_facing)\n    {\n        _163 = _160;\n    }\n    else\n    {\n        _163 = -_160;\n    }\n    return _163;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _686 = dFdx(i.uv);\n    vec2 _690 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _686;\n        vec2 param_3 = _690;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _686;\n        vec2 param_9 = _690;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _732 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _686;\n        vec2 param_13 = _690;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _743 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _732.xy, _732.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _743.xy, _743.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _802 = fa_tex_fix(param_21, param_22);\n    vec4 _1953 = base_t;\n    _1953.x = _802.x;\n    _1953.y = _802.y;\n    _1953.z = _802.z;\n    base_t = _1953;\n    vec4 _817 = (_1953 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1885 = i.world_normal;\n    vec2 _1908 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _839 = dFdx(i.uv);\n        vec2 _843 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _839;\n            vec2 param_26 = _843;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _839;\n            vec2 param_32 = _843;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _882 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _839;\n            vec2 param_36 = _843;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _893 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _882.xy, _882.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _893.xy, _893.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _952 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_952 * 2.0) - vec3(1.0);\n        bool _959 = fa_mesh_fs_params[58].w > 0.5;\n        bool _966;\n        if (_959)\n        {\n            _966 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _966 = _959;\n        }\n        if (_966)\n        {\n            _1908 = m.xy;\n        }\n        else\n        {\n            vec3 _975 = m;\n            vec2 _977 = _975.xy * fa_mesh_fs_params[6].x;\n            vec3 _1962 = _975;\n            _1962.x = _977.x;\n            _1962.y = _977.y;\n            m = _1962;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1962;\n            _1885 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _991 = dFdx(i.uv);\n    vec2 _995 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _991;\n        vec2 param_51 = _995;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _991;\n        vec2 param_57 = _995;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1034 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _991;\n        vec2 param_61 = _995;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1045 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1034.xy, _1034.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1045.xy, _1045.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1103 = fa_tex_fix(param_69, param_70);\n    vec4 _1966 = mrt;\n    _1966.x = _1103.x;\n    _1966.y = _1103.y;\n    _1966.z = _1103.z;\n    mrt = _1966;\n    vec2 _1129 = dFdx(i.uv);\n    vec2 _1133 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1129;\n        vec2 param_74 = _1133;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1129;\n        vec2 param_80 = _1133;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1172 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1129;\n        vec2 param_84 = _1133;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1183 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1172.xy, _1172.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1183.xy, _1183.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1243 = fa_tex_fix(param_92, param_93);\n    vec2 _1255 = dFdx(i.uv);\n    vec2 _1259 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1255;\n        vec2 param_97 = _1259;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1255;\n        vec2 param_103 = _1259;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1298 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1255;\n        vec2 param_107 = _1259;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1309 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1298.xy, _1298.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1309.xy, _1309.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1373 = fa_tex_fix(param_115, param_116);\n    float _1890 = fa_mesh_fs_params[20].x;\n    float _1891 = fa_mesh_fs_params[20].y;\n    float _1894 = fa_mesh_fs_params[20].z;\n    float _1893 = fa_mesh_fs_params[21].w;\n    float _1896 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1890 *= _1243.y;\n            _1891 *= _1243.z;\n            _1893 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1894 *= mrt.x;\n            _1896 *= mrt.w;\n        }\n    }\n    return Surface(_817.xyz, _817.w, _1885, clamp(fa_mesh_fs_params[5].x * _1103.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1103.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1243.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1373), _1890, _1891, fa_mesh_fs_params[21].xyz, _1893, _1894, fa_mesh_fs_params[20].w, _1896, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1908);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1756 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1756 = -_1756;\n    }\n    vec2 param = fa_uv;\n    vec2 _1541 = fa_retro_uv(param);\n    bool _1549 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1557;\n    if (_1549)\n    {\n        _1557 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1557 = _1549;\n    }\n    vec4 _1558;\n    if (_1557)\n    {\n        _1558 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1558 = fa_mesh_fs_params[0];\n    }\n    vec3 _1571 = normalize(_1558.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1756, fa_world_tangent, _1541, fa_vertex_color, _1571, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1756, fa_world_tangent, _1541, fa_vertex_color, _1571, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1586 = normalize(param_3.normal);\n    vec3 _1601 = normalize(vec3(dot(fa_pre_r0, _1586), dot(fa_pre_r1, _1586), dot(fa_pre_r2, _1586)));\n    float _1613 = _1601.z;\n    vec2 e = _1601.xy / vec2((abs(_1601.x) + abs(_1601.y)) + abs(_1613));\n    if (_1613 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1656 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1663;\n    if (_1656)\n    {\n        _1663 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1663 = _1656;\n    }\n    if (_1663)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_653",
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
            "inst_name": "_653",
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
            "inst_name": "_653",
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
            "inst_name": "_653",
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
