{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "74b704ddbeb63853ac3224e75c0ab9a9389d4f8bed5f45ef2fbf21789120c303",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _419 = _278.world_pos;\n    fa_world_pos = _419;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_419, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6523[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8234;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _8234 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8234 = uv;\n    }\n    return _8234;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1721 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1728;\n    if (!_1721)\n    {\n        _1728 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1728 = _1721;\n    }\n    bool _1736;\n    if (!_1728)\n    {\n        _1736 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1736 = _1728;\n    }\n    bool _1743;\n    if (!_1736)\n    {\n        _1743 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1743 = _1736;\n    }\n    bool _1750;\n    if (!_1743)\n    {\n        _1750 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1750 = _1743;\n    }\n    if (_1750)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1760 = vec4(world_pos, 1.0);\n    float _1766 = dot(fa_mesh_fs_params[16], _1760);\n    if (!(_1766 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1788 = vec2(dot(fa_mesh_fs_params[14], _1760), dot(fa_mesh_fs_params[15], _1760)) / vec2(_1766);\n    int _1792 = int(fa_mesh_fs_params[18].x);\n    int _1796 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1796) + clamp(int(floor(((_1788.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1796 - 1)) * _1792)) + clamp(int(floor(((_1788.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1792 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1872 = fa_cluster_texel(param);\n    return ivec2(int(_1872.x), int(_1872.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7544 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7547 = fwidth(_7544);\n    bool _7550 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7557;\n    if (!_7550)\n    {\n        _7557 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7557 = _7550;\n    }\n    if (_7557)\n    {\n        fa_rt_slope = min(1.5 * _7547, 0.100000001490116119384765625 * _7544);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7572 = fa_cluster_lookup(param);\n    fa_cl_slot = _7572.x;\n    fa_cl_local = _7572.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _7812;\n    if (info.x < 0.0)\n    {\n        _7812 = (-1.0) - info.x;\n    }\n    else\n    {\n        _7812 = info.x;\n    }\n    int _7823 = int(_7812);\n    int param = _7823 + (level >> 1);\n    vec4 _7830 = fa_vt_texel(param);\n    vec2 _7835;\n    if ((level & 1) == 0)\n    {\n        _7835 = _7830.xy;\n    }\n    else\n    {\n        _7835 = _7830.zw;\n    }\n    vec2 _7853 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _7856 = fract(uv);\n    vec2 _7870 = min(floor((_7856 * _7853) * vec2(0.0078125)), ceil(_7853 * vec2(0.0078125)) - vec2(1.0));\n    int _7886 = (int(_7835.x) + (int(_7870.y) * int(_7835.y))) + int(_7870.x);\n    int param_1 = (_7823 + 8) + (_7886 >> 2);\n    vec4 _7894 = fa_vt_texel(param_1);\n    int _7897 = _7886 & 3;\n    float _7901;\n    if (_7897 == 0)\n    {\n        _7901 = _7894.x;\n    }\n    else\n    {\n        float _7909;\n        if (_7897 == 1)\n        {\n            _7909 = _7894.y;\n        }\n        else\n        {\n            float _7917;\n            if (_7897 == 2)\n            {\n                _7917 = _7894.z;\n            }\n            else\n            {\n                _7917 = _7894.w;\n            }\n            _7909 = _7917;\n        }\n        _7901 = _7909;\n    }\n    float _7931 = max(_7901 - 1.0, 0.0);\n    float _7936 = floor(_7931 * 0.000244140625);\n    float _7941 = _7931 - (_7936 * 4096.0);\n    float _7945 = floor(_7941 * 0.015625);\n    vec2 _7961 = max(floor(info.yz * exp2(-_7936)), vec2(1.0));\n    return vec4((((vec2(_7941 - (_7945 * 64.0), _7945) * 136.0) + vec2(4.0)) + clamp((_7856 * _7961) - (min(floor(_7870 * exp2(float(level) - _7936)), ceil(_7961 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _7961 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _8014 = dx * info.yz;\n    vec2 _8019 = dy * info.yz;\n    float _8023 = dot(_8014, _8014);\n    float _8027 = dot(_8019, _8019);\n    float _8048 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _8057 = clamp((0.5 * log2(max(max(min(_8023, _8027), max(_8023, _8027) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _8048);\n    float _8060 = floor(_8057);\n    weight = _8057 - _8060;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_8060);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_8060 + 1.0, _8048));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _8087 = dx * tap.zw;\n    vec2 _8092 = dy * tap.zw;\n    float _8100 = max(length(_8087), length(_8092)) * side;\n    float _8104;\n    if (_8100 > 4.0)\n    {\n        _8104 = 4.0 / _8100;\n    }\n    else\n    {\n        _8104 = 1.0;\n    }\n    return vec4(_8087 * _8104, _8092 * _8104);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _8146 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _8152 = min(_8146, vec2(128.0) - _8146);\n    vec3 _8165 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _8173 = bvec3(min(_8152.x, _8152.y) < 2.0);\n    return vec4(vec3(_8173.x ? vec3(0.0).x : _8165.x, _8173.y ? vec3(0.0).y : _8165.y, _8173.z ? vec3(0.0).z : _8165.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8218 = fa_linear_to_srgb(param);\n        c = _8218;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8226 = fa_srgb_to_linear(param_1);\n            c = _8226;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _591;\n    if (i.front_facing)\n    {\n        _591 = i.world_normal;\n    }\n    else\n    {\n        _591 = -i.world_normal;\n    }\n    vec3 _615 = normalize(i.world_tangent.xyz - (_591 * dot(_591, i.world_tangent.xyz)));\n    vec3 _642 = normalize(((_615 * m.x) + ((cross(_591, _615) * i.world_tangent.w) * m.y)) + (_591 * m.z));\n    vec3 _645;\n    if (i.front_facing)\n    {\n        _645 = _642;\n    }\n    else\n    {\n        _645 = -_642;\n    }\n    return _645;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _8363 = dFdx(i.uv);\n    vec2 _8367 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _8363;\n        vec2 param_3 = _8367;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _8363;\n        vec2 param_9 = _8367;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _8407 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _8363;\n        vec2 param_13 = _8367;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _8418 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _8407.xy, _8407.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _8418.xy, _8418.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _8477 = fa_tex_fix(param_21, param_22);\n    vec4 _13921 = base_t;\n    _13921.x = _8477.x;\n    _13921.y = _8477.y;\n    _13921.z = _8477.z;\n    base_t = _13921;\n    vec4 _8491 = (_13921 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _13612 = i.world_normal;\n    vec2 _13635 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _8511 = dFdx(i.uv);\n        vec2 _8515 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _8511;\n            vec2 param_26 = _8515;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _8511;\n            vec2 param_32 = _8515;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _8554 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _8511;\n            vec2 param_36 = _8515;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _8565 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _8554.xy, _8554.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _8565.xy, _8565.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _8624 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_8624 * 2.0) - vec3(1.0);\n        bool _8631 = fa_mesh_fs_params[58].w > 0.5;\n        bool _8638;\n        if (_8631)\n        {\n            _8638 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _8638 = _8631;\n        }\n        if (_8638)\n        {\n            _13635 = m.xy;\n        }\n        else\n        {\n            vec3 _8647 = m;\n            vec2 _8649 = _8647.xy * fa_mesh_fs_params[6].x;\n            vec3 _13930 = _8647;\n            _13930.x = _8649.x;\n            _13930.y = _8649.y;\n            m = _13930;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _13930;\n            _13612 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _8663 = dFdx(i.uv);\n    vec2 _8667 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _8663;\n        vec2 param_51 = _8667;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _8663;\n        vec2 param_57 = _8667;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _8706 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _8663;\n        vec2 param_61 = _8667;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _8717 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _8706.xy, _8706.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _8717.xy, _8717.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _8775 = fa_tex_fix(param_69, param_70);\n    vec4 _13934 = mrt;\n    _13934.x = _8775.x;\n    _13934.y = _8775.y;\n    _13934.z = _8775.z;\n    mrt = _13934;\n    vec2 _8799 = dFdx(i.uv);\n    vec2 _8803 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _8799;\n        vec2 param_74 = _8803;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _8799;\n        vec2 param_80 = _8803;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _8842 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _8799;\n        vec2 param_84 = _8803;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _8853 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _8842.xy, _8842.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _8853.xy, _8853.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _8912 = fa_tex_fix(param_92, param_93);\n    vec2 _8924 = dFdx(i.uv);\n    vec2 _8928 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _8924;\n        vec2 param_97 = _8928;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _8924;\n        vec2 param_103 = _8928;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _8967 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _8924;\n        vec2 param_107 = _8928;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _8978 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _8967.xy, _8967.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _8978.xy, _8978.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _9048 = fa_tex_fix(param_115, param_116);\n    float _13617 = fa_mesh_fs_params[20].x;\n    float _13618 = fa_mesh_fs_params[20].y;\n    float _13621 = fa_mesh_fs_params[20].z;\n    float _13620 = fa_mesh_fs_params[21].w;\n    float _13623 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _13617 *= _8912.y;\n            _13618 *= _8912.z;\n            _13620 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _13621 *= mrt.x;\n            _13623 *= mrt.w;\n        }\n    }\n    return Surface(_8491.xyz, _8491.w, _13612, clamp(fa_mesh_fs_params[5].x * _8775.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8775.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8912.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _9048), _13617, _13618, fa_mesh_fs_params[21].xyz, _13620, _13621, fa_mesh_fs_params[20].w, _13623, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _13635);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    vec4 _11910 = fa_light_texel(param);\n    vec2 _11915;\n    if ((level & 1) == 0)\n    {\n        _11915 = _11910.xy;\n    }\n    else\n    {\n        _11915 = _11910.zw;\n    }\n    vec2 _11933 = max(floor(g0.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _11947 = min(floor((uv * _11933) * vec2(0.0078125)), ceil(_11933 * vec2(0.0078125)) - vec2(1.0));\n    int _11963 = (int(_11915.x) + (int(_11947.y) * int(_11915.y))) + int(_11947.x);\n    int param_1 = (base_levels + 8) + (_11963 >> 2);\n    vec4 _11971 = fa_light_texel(param_1);\n    int _11974 = _11963 & 3;\n    float _11978;\n    if (_11974 == 0)\n    {\n        _11978 = _11971.x;\n    }\n    else\n    {\n        float _11986;\n        if (_11974 == 1)\n        {\n            _11986 = _11971.y;\n        }\n        else\n        {\n            float _11994;\n            if (_11974 == 2)\n            {\n                _11994 = _11971.z;\n            }\n            else\n            {\n                _11994 = _11971.w;\n            }\n            _11986 = _11994;\n        }\n        _11978 = _11986;\n    }\n    float _12008 = max(_11978 - 1.0, 0.0);\n    float _12012 = floor(_12008 * 0.000244140625);\n    float _12017 = _12008 - (_12012 * 4096.0);\n    float _12021 = floor(_12017 * 0.015625);\n    vec2 _12037 = max(floor(g0.yz * exp2(-_12012)), vec2(1.0));\n    return vec4(((vec2(_12017 - (_12021 * 64.0), _12021) * 136.0) + vec2(4.0)) + clamp((uv * _12037) - (min(floor(_11947 * exp2(float(level) - _12012)), ceil(_12037 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.0), vec2(131.0)), _12037);\n}\n\nvoid fa_ground_blend(vec3 world, inout Surface s)\n{\n    int _12084 = int(fa_mesh_fs_params[56].w + 0.5);\n    int param = _12084 - 1;\n    vec4 _12089 = fa_light_texel(param);\n    int param_1 = _12084;\n    vec4 _12094 = fa_light_texel(param_1);\n    int param_2 = _12084 + 1;\n    vec4 _12099 = fa_light_texel(param_2);\n    int param_3 = _12084 + 2;\n    vec4 _12104 = fa_light_texel(param_3);\n    int param_4 = _12084 + 3;\n    vec4 _12109 = fa_light_texel(param_4);\n    int param_5 = _12084 + 4;\n    vec4 _12114 = fa_light_texel(param_5);\n    vec4 _12120 = vec4(world, 1.0);\n    float _12127 = dot(_12094, _12120);\n    vec3 _12134 = dFdx(world);\n    vec3 _12137 = dFdy(world);\n    vec2 _12142 = _12109.xy;\n    vec2 _12145 = (vec3(dot(_12089, _12120), _12127, dot(_12099, _12120)).xz * _12142) + vec2(0.5);\n    bool _12149 = any(lessThan(_12145, vec2(0.0)));\n    bool _12156;\n    if (!_12149)\n    {\n        _12156 = any(greaterThan(_12145, vec2(1.0)));\n    }\n    else\n    {\n        _12156 = _12149;\n    }\n    if (_12156)\n    {\n        return;\n    }\n    vec3 _12162 = _12089.xyz;\n    vec3 _12166 = _12099.xyz;\n    vec2 _12174 = _12104.yz;\n    vec2 _12175 = (vec2(dot(_12162, _12134), dot(_12166, _12134)) * _12142) * _12174;\n    vec2 _12191 = (vec2(dot(_12162, _12137), dot(_12166, _12137)) * _12142) * _12174;\n    float _12195 = dot(_12175, _12175);\n    float _12199 = dot(_12191, _12191);\n    vec4 param_6 = _12104;\n    int param_7 = int(_12104.x + 0.5);\n    vec2 param_8 = _12145;\n    int param_9 = int(clamp((0.5 * log2(max(max(min(_12195, _12199), max(_12195, _12199) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _12109.z - 1.0));\n    vec4 _12232 = fa_ground_page(param_6, param_7, param_8, param_9);\n    vec2 _12237 = _12232.xy - vec2(0.5);\n    vec2 _12240 = floor(_12237);\n    ivec2 _12241 = ivec2(_12240);\n    vec2 _12252 = _12237 - _12240;\n    vec4 _12259 = texelFetch(fa_emissive_tex_fa_smp, _12241, 0);\n    vec4 _12267 = texelFetch(fa_emissive_tex_fa_smp, _12241 + ivec2(1, 0), 0);\n    vec4 _12275 = texelFetch(fa_emissive_tex_fa_smp, _12241 + ivec2(0, 1), 0);\n    vec4 _12283 = texelFetch(fa_emissive_tex_fa_smp, _12241 + ivec2(1), 0);\n    ivec2 _12290 = _12241 + ivec2(int(_12104.w + 0.5), 0);\n    vec4 _12292 = texelFetch(fa_emissive_tex_fa_smp, _12290, 0);\n    vec4 _12302 = texelFetch(fa_emissive_tex_fa_smp, _12290 + ivec2(1, 0), 0);\n    vec4 _12312 = texelFetch(fa_emissive_tex_fa_smp, _12290 + ivec2(0, 1), 0);\n    vec4 _12322 = texelFetch(fa_emissive_tex_fa_smp, _12290 + ivec2(1), 0);\n    float _12333 = ((_12259.w * 65280.0) + (_12292.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _12342 = ((_12267.w * 65280.0) + (_12302.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _12351 = ((_12275.w * 65280.0) + (_12312.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _12360 = ((_12283.w * 65280.0) + (_12322.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _12367 = _12252.x;\n    float _12375 = _12252.y;\n    float _12378 = _12114.y;\n    float _12393 = 1.0 - smoothstep(0.0, fa_mesh_fs_params[60].w, (_12127 - (_12114.x + (mix(mix(_12333, _12342, _12367), mix(_12351, _12360, _12367), _12375) * _12378))) * _12114.z);\n    if (_12393 <= 0.0)\n    {\n        return;\n    }\n    vec4 _12404 = vec4(_12367);\n    vec4 _12414 = vec4(_12375);\n    vec4 _12415 = mix(mix(_12259, _12267, _12404), mix(_12275, _12283, _12404), _12414);\n    vec4 _12432 = mix(mix(_12292, _12302, _12404), mix(_12312, _12322, _12404), _12414);\n    vec2 _12442 = vec2(1.0) / max(_12142 * _12232.zw, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _12480 = (_12432.xy * 2.0) - vec2(1.0);\n    vec3 _12500 = (normalize(vec3(-((mix(_12342 - _12333, _12360 - _12351, _12375) * _12378) / _12442.x), 1.0, -((mix(_12351 - _12333, _12360 - _12342, _12367) * _12378) / _12442.y))) * sqrt(max(1.0 - dot(_12480, _12480), 0.0))) + vec3(_12480.x, 0.0, _12480.y);\n    vec3 _12525;\n    if (_12109.w > 0.5)\n    {\n        vec3 param_10 = _12415.xyz;\n        float param_11 = 1.0;\n        vec3 _12532 = fa_tex_fix(param_10, param_11);\n        _12525 = _12532;\n    }\n    else\n    {\n        _12525 = _12415.xyz;\n    }\n    vec3 _12538 = vec3(_12393);\n    s.albedo = mix(s.albedo, _12525, _12538);\n    s.normal = normalize(mix(s.normal, normalize(((_12162 * _12500.x) + (_12094.xyz * _12500.y)) + (_12166 * _12500.z)), _12538));\n    s.roughness = mix(s.roughness, _12432.z, _12393);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1952 = rect.zw - rect.xy;\n    vec2 _1956 = _1952 * atlas;\n    vec2 _1960 = ddx * _1956;\n    vec2 _1964 = ddy * _1956;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1952), clamp(0.5 * log2(max(max(dot(_1960, _1960), dot(_1964, _1964)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1997 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2004;\n    if (!_1997)\n    {\n        _2004 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2004 = _1997;\n    }\n    if (_2004)\n    {\n        return;\n    }\n    vec3 _2010 = dFdx(world_pos);\n    vec3 _2013 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2017 = fa_cluster_texel(param);\n    int _2021 = int(_2017.w);\n    if (_2021 < 1)\n    {\n        return;\n    }\n    int _2031 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2031;\n    vec4 _2035 = fa_light_texel(param_1);\n    vec2 _2038 = _2035.yz;\n    int _2042 = int(_2035.w);\n    int param_2 = _2031 + 1;\n    vec4 _2047 = fa_light_texel(param_2);\n    float _2048 = _2047.x;\n    int _2054 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2058 = int(_2017.z);\n    vec3 _2323;\n    for (int k = 0; k < _2021; k++)\n    {\n        int _2071 = _2058 + k;\n        int param_3 = _2042 + (_2071 >> 2);\n        int _2088 = (_2031 + 2) + (int(fa_light_texel(param_3)[_2071 & 3]) * 7);\n        int param_4 = _2088 + 6;\n        vec4 _2093 = fa_light_texel(param_4);\n        if (((int(_2093.w + 0.5) >> _2054) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2088;\n        vec4 _2108 = fa_light_texel(param_5);\n        int param_6 = _2088 + 1;\n        vec4 _2113 = fa_light_texel(param_6);\n        int param_7 = _2088 + 2;\n        vec4 _2118 = fa_light_texel(param_7);\n        vec3 _2121 = _2108.xyz;\n        float _2126 = dot(_2121, world_pos) + _2108.w;\n        vec3 _2128 = _2113.xyz;\n        float _2133 = dot(_2128, world_pos) + _2113.w;\n        vec3 _2135 = _2118.xyz;\n        float _2140 = dot(_2135, world_pos) + _2118.w;\n        bool _2145 = abs(_2126) > 0.5;\n        bool _2153;\n        if (!_2145)\n        {\n            _2153 = abs(_2133) > 0.5;\n        }\n        else\n        {\n            _2153 = _2145;\n        }\n        bool _2161;\n        if (!_2153)\n        {\n            _2161 = abs(_2140) > 0.5;\n        }\n        else\n        {\n            _2161 = _2153;\n        }\n        if (_2161)\n        {\n            continue;\n        }\n        float _2176 = clamp(dot(geo_normal, normalize(_2135)) * _2093.z, 0.0, 1.0);\n        if (_2176 <= 0.0)\n        {\n            continue;\n        }\n        float _2196 = (clamp((0.5 - abs(_2140)) * 10.0, 0.0, 1.0) * _2176) * _2093.x;\n        vec2 _2204 = vec2(_2126 + 0.5, 0.5 - _2133);\n        vec2 _2214 = vec2(dot(_2121, _2010), dot(_2128, _2010));\n        vec2 _2224 = vec2(dot(_2121, _2013), dot(_2128, _2013));\n        int param_8 = _2088 + 5;\n        vec4 _2229 = fa_light_texel(param_8);\n        int param_9 = _2088 + 3;\n        vec4 _2234 = fa_light_texel(param_9);\n        int param_10 = _2088 + 4;\n        vec4 _2239 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2229.xyz;\n        bool _2249 = _2234.z > _2234.x;\n        if (_2249)\n        {\n            vec4 param_11 = _2234;\n            vec2 param_12 = _2204;\n            vec2 param_13 = _2038;\n            vec2 param_14 = _2214;\n            vec2 param_15 = _2224;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2048 > 0.5) && (_2048 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2275 = fa_dc_to_linear(param_16);\n                vec4 _13713 = tx;\n                _13713.x = _2275.x;\n                _13713.y = _2275.y;\n                _13713.z = _2275.z;\n                tx = _13713;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2196 * tex_a) * _2229.w, 0.0, 1.0)));\n        if (_2239.z > _2239.x)\n        {\n            vec4 param_17 = _2239;\n            vec2 param_18 = _2204;\n            vec2 param_19 = _2038;\n            vec2 param_20 = _2214;\n            vec2 param_21 = _2224;\n            vec4 _2319 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2048 > 1.5)\n            {\n                vec3 param_22 = _2319.xyz;\n                vec3 _2329 = fa_dc_to_srgb(param_22);\n                _2323 = _2329;\n            }\n            else\n            {\n                _2323 = _2319.xyz;\n            }\n            vec3 _2338 = (_2323 * 2.0) - vec3(1.0);\n            vec2 _2343 = _2338.xy * _2093.y;\n            vec3 _2365 = (normalize(_2121) * _2343.x) + (normalize(_2128) * _2343.y);\n            vec3 _2368 = normalize(normal);\n            normal = normalize(mix(_2368, normalize((_2368 * max(_2338.z, 0.0500000007450580596923828125)) + (_2365 - (_2368 * dot(_2368, _2365)))), vec3(clamp(_2196 * (_2249 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _9379 = ix < org.x;\n    bool _9388;\n    if (!_9379)\n    {\n        _9388 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9388 = _9379;\n    }\n    bool _9396;\n    if (!_9388)\n    {\n        _9396 = iz < org.y;\n    }\n    else\n    {\n        _9396 = _9388;\n    }\n    bool _9405;\n    if (!_9396)\n    {\n        _9405 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9405 = _9396;\n    }\n    if (_9405)\n    {\n        return 0.0;\n    }\n    int _9415 = ((ix & 31) * 32) + (iz & 31);\n    int _9420 = base + (_9415 >> 2);\n    vec4 _9431 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9420 & 1023, _9420 >> 10), 0);\n    int _9434 = _9415 & 3;\n    float _9438;\n    if (_9434 == 0)\n    {\n        _9438 = _9431.x;\n    }\n    else\n    {\n        float _9446;\n        if (_9434 == 1)\n        {\n            _9446 = _9431.y;\n        }\n        else\n        {\n            float _9454;\n            if (_9434 == 2)\n            {\n                _9454 = _9431.z;\n            }\n            else\n            {\n                _9454 = _9431.w;\n            }\n            _9446 = _9454;\n        }\n        _9438 = _9446;\n    }\n    return float(y < (_9438 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9484 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9489 = _9484.xz - vec2(0.5);\n    vec2 _9492 = floor(_9489);\n    vec2 _9496 = _9489 - _9492;\n    int _9500 = int(_9492.x);\n    int _9504 = int(_9492.y);\n    int _9508 = int(fa_mesh_fs_params[68].x);\n    ivec2 _9516 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _9500;\n    int param_1 = _9504;\n    float _9524 = _9484.y;\n    float param_2 = _9524;\n    int param_3 = _9508;\n    ivec2 param_4 = _9516;\n    int _9532 = _9500 + 1;\n    int param_5 = _9532;\n    int param_6 = _9504;\n    float param_7 = _9524;\n    int param_8 = _9508;\n    ivec2 param_9 = _9516;\n    int _9546 = _9504 + 1;\n    int param_10 = _9500;\n    int param_11 = _9546;\n    float param_12 = _9524;\n    int param_13 = _9508;\n    ivec2 param_14 = _9516;\n    int param_15 = _9532;\n    int param_16 = _9546;\n    float param_17 = _9524;\n    int param_18 = _9508;\n    ivec2 param_19 = _9516;\n    float _9576 = _9496.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9576), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9576), _9496.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _9166 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _9176 = _9166 + vec3(dot(_9166, _9166.yzx + vec3(33.3300018310546875)));\n    return fract((_9176.x + _9176.y) * _9176.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _9190 = floor(p);\n    vec2 _9193 = fract(p);\n    vec2 _9201 = (_9193 * _9193) * (vec2(3.0) - (_9193 * 2.0));\n    vec2 _9206 = mod(_9190, vec2(period));\n    vec2 _9213 = mod(_9190 + vec2(1.0), vec2(period));\n    vec2 param = _9206;\n    vec2 param_1 = vec2(_9213.x, _9206.y);\n    float _9225 = _9201.x;\n    vec2 param_2 = vec2(_9206.x, _9213.y);\n    vec2 param_3 = _9213;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9225), mix(fa_hash21(param_2), fa_hash21(param_3), _9225), _9201.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _9268 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9268 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _9276 = xz * 3.0;\n    vec2 _9282 = mod(floor(_9276), vec2(3840.0));\n    vec2 param = _9282 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _9300 = fract(_9276) - vec2(0.5);\n    vec2 param_1 = _9282 + vec2(3.0);\n    vec2 param_2 = _9282 + vec2(29.0);\n    vec2 _9318 = _9300 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _9282 + vec2(17.0);\n    float _9330 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _9333 = length(_9318);\n    float _9338 = _9333 - (_9330 * 0.3499999940395355224609375);\n    return (_9318 / vec2(max(_9333, 9.9999997473787516355514526367188e-05))) * ((sin(_9338 * 70.0) * (((1.0 - _9330) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9338)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_9300.x), abs(_9300.y))))) * _9268);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9592 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _9592;\n    float _9596 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _9596;\n    float _9600 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _9600;\n    if (((_9592 <= 0.0) && (_9596 <= 0.0)) && (_9600 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9618 = 1.0 - fa_shelter(param);\n    float _9620 = wet;\n    float _9621 = _9620 * _9618;\n    wet = _9621;\n    float _9623 = snow;\n    float _9624 = _9623 * _9618;\n    snow = _9624;\n    float _9626 = pud;\n    float _9627 = _9626 * _9618;\n    pud = _9627;\n    if (((_9621 <= 0.0) && (_9624 <= 0.0)) && (_9627 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9642 = s.normal;\n    float _9646 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9642).y);\n    float _9649 = s.metallic;\n    float _9651 = 1.0 - clamp(_9649, 0.0, 1.0);\n    float _9655 = 1.0 - _9646;\n    float _9656 = wet * _9655;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9656) * _9651));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9656);\n    float _9679 = (0.300000011920928955078125 * _9656) * _9651;\n    if (_9679 > s.clearcoat)\n    {\n        s.clearcoat = _9679;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9692;\n    if (pud > 0.0)\n    {\n        _9692 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9692 = 0.0;\n    }\n    if (_9692 > 0.0)\n    {\n        vec2 _9710 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9710 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9710 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9744 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9692) * _9655;\n        if (_9744 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9744));\n            float _9759 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_9759 > 0.0)\n            {\n                vec2 param_5 = _9710;\n                float param_6 = _9759;\n                float param_7 = fa_footprint;\n                vec2 _9771 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9771.x, 0.0, _9771.y) * _9744);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9744));\n            s.metallic *= (1.0 - _9744);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9744);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9744);\n            s.clearcoat = max(s.clearcoat, _9744);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9646 * 0.949999988079071044921875));\n    s.metallic *= _9655;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9646);\n    s.clearcoat *= _9655;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _10475 = float(3 << rootLevel);\n    float span = _10475;\n    vec3 _10481 = floor(rel / vec3(_10475));\n    bool _10484 = any(lessThan(_10481, vec3(0.0)));\n    bool _10492;\n    if (!_10484)\n    {\n        _10492 = any(greaterThanEqual(_10481, dims));\n    }\n    else\n    {\n        _10492 = _10484;\n    }\n    if (_10492)\n    {\n        return 0;\n    }\n    int _10512 = int((_10481.x + (dims.x * (_10481.y + (dims.y * _10481.z)))) + 0.5);\n    int param = base + (_10512 / 4);\n    int code = int(fa_light_texel(param)[_10512 & 3]);\n    vec3 org = _10481 * span;\n    int _10530 = rootLevel + 2;\n    for (int k = 0; (k < _10530) && (code > 0); k++)\n    {\n        float _10543 = span;\n        float _10544 = _10543 * 0.5;\n        span = _10544;\n        vec3 _10546 = org;\n        vec3 _10551 = step(_10546 + vec3(_10544), rel);\n        org = _10546 + (_10551 * _10544);\n        int _10569 = int(((_10551.x + (2.0 * _10551.y)) + (4.0 * _10551.z)) + 0.5);\n        int param_1 = (base + code) + (_10569 / 4);\n        code = int(fa_light_texel(param_1)[_10569 & 3]);\n    }\n    int _10586;\n    if (code < 0)\n    {\n        _10586 = -code;\n    }\n    else\n    {\n        _10586 = 0;\n    }\n    return _10586;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5628 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5631 = _5628.x;\n    float _5633 = _5628.z;\n    vec2 e = vec2(_5631, _5633);\n    if (_5628.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5633)) * ((_5631 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5631)) * ((_5633 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _10601 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _10609 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _10617 = fa_light_texel(param_2);\n    float _10621 = max(_10601.w, 9.9999997473787516355514526367188e-05);\n    vec3 _10629 = (fa_world_pos - _10601.xyz) / vec3(_10621);\n    int _10636 = region + int(_10617.x + 0.5);\n    int param_3 = _10636;\n    vec3 param_4 = _10629;\n    vec3 param_5 = _10609.xyz;\n    int param_6 = int(_10609.w + 0.5);\n    int _10650 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_10650 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _10664 = _10629 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _10668 = _10636 + _10650;\n    int param_7 = _10668;\n    vec4 _10670 = fa_light_texel(param_7);\n    bool _10674 = _10670.x < 0.0;\n    int _10677;\n    if (_10674)\n    {\n        _10677 = min(int(_10670.y + 0.5), 8);\n    }\n    else\n    {\n        _10677 = 1;\n    }\n    float _10691 = 0.3257350027561187744140625 * n.y;\n    float _10695 = 0.3257350027561187744140625 * n.z;\n    float _10699 = 0.3257350027561187744140625 * n.x;\n    float _10706 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _10713 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10722 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10729 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10742 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _10752 = 8 + int(_10617.w);\n    int _10764;\n    float _10920;\n    float _10933;\n    float _10947;\n    for (int i = 0; i < _10677; i++)\n    {\n        if (_10674)\n        {\n            int param_8 = (_10668 + 1) + (i / 4);\n            _10764 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _10764 = _10650;\n        }\n        vec4 brick = _10670;\n        if (_10674)\n        {\n            int param_9 = _10636 + _10764;\n            brick = fa_light_texel(param_9);\n        }\n        int _10797 = int(brick.x + 0.5);\n        int _10800 = _10797 & 15;\n        float _10804 = float(1 << _10800);\n        bool _10807 = !_10674;\n        bool _10813;\n        if (_10807)\n        {\n            _10813 = (_10797 & 16) != 0;\n        }\n        else\n        {\n            _10813 = _10807;\n        }\n        bool _10817 = (_10797 & 32) != 0;\n        vec3 spot = _10629;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_10674)\n        {\n            vec3 _10826 = spot;\n            vec3 _10835 = clamp(_10826, brick.yzw, brick.yzw + vec3(3.0 * _10804));\n            float _10842 = 1.0 - (length(_10826 - _10835) / _10804);\n            within = _10842;\n            spot = _10835;\n            if (!(_10842 > 0.0))\n            {\n                continue;\n            }\n            float _10852 = 1.0 - within;\n            pull = within / max(_10852 * _10852, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _10621 * _10804;\n            info.x = float(_10800);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _10879 = (spot - brick.yzw) / vec3(_10804);\n        vec3 _10882 = floor(_10879);\n        vec3 _10883 = clamp(_10882, vec3(0.0), vec3(2.0));\n        vec3 _10888 = clamp(_10879 - _10883, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _10752; k++)\n        {\n            float _10906 = float(k & 1);\n            float _10910 = float((k >> 1) & 1);\n            float _10914 = float((k >> 2) & 1);\n            if (_10906 > 0.5)\n            {\n                _10920 = _10888.x;\n            }\n            else\n            {\n                _10920 = 1.0 - _10888.x;\n            }\n            if (_10910 > 0.5)\n            {\n                _10933 = _10888.y;\n            }\n            else\n            {\n                _10933 = 1.0 - _10888.y;\n            }\n            if (_10914 > 0.5)\n            {\n                _10947 = _10888.z;\n            }\n            else\n            {\n                _10947 = 1.0 - _10888.z;\n            }\n            float w = (_10920 * _10933) * _10947;\n            vec3 _10961 = _10883 + vec3(_10906, _10910, _10914);\n            int _10974 = int(((_10961.x + (4.0 * _10961.y)) + (16.0 * _10961.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_10636 + _10764) + 1) + (_10974 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _10994 = int(blocks[_10974 & 3]);\n            if (_10994 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_10994 < 0))\n            {\n                continue;\n            }\n            vec2 _11021 = vec2(float(_10994 % 102) * 10.0, 1024.0 + (float(_10994 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_10817)\n            {\n                vec2 param_11 = _11021 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _11044 = ((_10664 - (brick.yzw + (_10961 * _10804))) * _10621) - moved;\n            float _11047 = length(_11044);\n            if (_11047 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _11056 = _11044 / vec3(_11047);\n                float _11063 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_11056, n)) * 0.5);\n                w *= (_11063 * _11063);\n                if (!_10813)\n                {\n                    vec3 param_12 = _11056;\n                    vec2 param_13 = (_11021 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _11084 = fa_gi_fetch(param_13);\n                    float _11091 = min(_11047 / _10617.y, 1.0);\n                    float _11094 = _11084.x;\n                    if (_11091 > _11094)\n                    {\n                        float _11107 = max(_11084.y - (_11094 * _11094), 0.0);\n                        float _11112 = _11091 - _11094;\n                        float _11121 = _11107 / max(_11107 + (_11112 * _11112), 9.9999999600419720025001879548654e-13);\n                        w *= ((_11121 * _11121) * _11121);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _11021 + vec2(0.5, 10.5);\n            vec4 _11141 = fa_gi_fetch(param_14);\n            vec2 param_15 = _11021 + vec2(1.5, 10.5);\n            vec4 _11146 = fa_gi_fetch(param_15);\n            vec2 param_16 = _11021 + vec2(2.5, 10.5);\n            vec4 _11151 = fa_gi_fetch(param_16);\n            vec2 param_17 = _11021 + vec2(3.5, 10.5);\n            vec4 _11156 = fa_gi_fetch(param_17);\n            vec2 param_18 = _11021 + vec2(4.5, 10.5);\n            vec4 _11161 = fa_gi_fetch(param_18);\n            vec2 param_19 = _11021 + vec2(5.5, 10.5);\n            vec4 _11166 = fa_gi_fetch(param_19);\n            vec2 param_20 = _11021 + vec2(6.5, 10.5);\n            here += ((((((((((_11141.xyz * 0.2820948064327239990234375) + (vec3(_11141.w, _11146.xy) * _10691)) + (vec3(_11146.zw, _11151.x) * _10695)) + (_11151.yzw * _10699)) + (_11156.xyz * _10706)) + (vec3(_11156.w, _11161.xy) * _10713)) + (vec3(_11161.zw, _11166.x) * _10722)) + (_11166.yzw * _10729)) + (fa_gi_fetch(param_20).xyz * _10742)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _11257 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_11257 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_11257 / total));\n        weights += _11257;\n        if (_10807 || (_11257 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_10882, vec3(1.0)), 2.0);\n        }\n        if (_10674 && (_11257 > strongest))\n        {\n            strongest = _11257;\n            spacing = _10621 * _10804;\n            info.x = float(_10800);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _10617.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _11331 = !moving;\n    bool _11338;\n    if (_11331)\n    {\n        _11338 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _11338 = _11331;\n    }\n    if (_11338)\n    {\n        return;\n    }\n    vec4 _11343 = slot;\n    float _11345 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _11343;\n    spacing = _11345;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _11354 = left * layer.w;\n    bool _11357 = !(left > 0.001000000047497451305389404296875);\n    bool _11364;\n    if (!_11357)\n    {\n        _11364 = !(_11354 > 0.0);\n    }\n    else\n    {\n        _11364 = _11357;\n    }\n    if (_11364)\n    {\n        return;\n    }\n    acc += (layer.xyz * _11354);\n    left -= _11354;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _11382 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _11387 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _11387) && (i < 8); i++)\n    {\n        int param = _11382;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _11429 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _11429;\n        if (!(_11429.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_11387 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5608 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5608;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6260 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6265 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6260 > 0.0005000000237487256526947021484375)\n    {\n        if (_6265)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6260;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6260;\n        }\n    }\n    bool _6315 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6315)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6346 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6346)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6265 || _6315) || _6346)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _9860 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _9865 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _9870 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _9875 = fa_light_texel(param_3);\n    bool _9878 = _9875.z < 0.5;\n    bool _9886;\n    if (!_9878)\n    {\n        _9886 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _9886 = _9878;\n    }\n    if (_9886)\n    {\n        return vec3(0.0);\n    }\n    float _9893 = max(_9860.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9896 = _9865.xyz;\n    vec3 _9900 = _9860.xyz;\n    vec3 _9904 = (fa_world_pos - _9900) / vec3(_9893);\n    vec3 _9913 = min(_9904 + vec3(0.5), (_9896 - vec3(0.5)) - _9904);\n    float _9922 = min(_9913.x, min(_9913.y, _9913.z));\n    if (!(_9922 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9937 = _9896 - vec3(1.0);\n    vec3 _9938 = clamp(_9904, vec3(0.0), _9937);\n    vec3 _9946 = min(floor(_9938), max(_9896 - vec3(2.0), vec3(0.0)));\n    vec3 _9950 = _9938 - _9946;\n    vec3 _9961 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9893));\n    int _9966 = int(_9870.y + 0.5);\n    float _9971 = 0.3257350027561187744140625 * n.y;\n    float _9975 = 0.3257350027561187744140625 * n.z;\n    float _9979 = 0.3257350027561187744140625 * n.x;\n    float _9986 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9993 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10002 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10009 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10022 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _10029 = 8 + int(_9875.w);\n    float _10056;\n    float _10069;\n    float _10083;\n    for (int k = 0; k < _10029; k++)\n    {\n        float _10042 = float(k & 1);\n        float _10046 = float((k >> 1) & 1);\n        float _10050 = float((k >> 2) & 1);\n        if (_10042 > 0.5)\n        {\n            _10056 = _9950.x;\n        }\n        else\n        {\n            _10056 = 1.0 - _9950.x;\n        }\n        if (_10046 > 0.5)\n        {\n            _10069 = _9950.y;\n        }\n        else\n        {\n            _10069 = 1.0 - _9950.y;\n        }\n        if (_10050 > 0.5)\n        {\n            _10083 = _9950.z;\n        }\n        else\n        {\n            _10083 = 1.0 - _9950.z;\n        }\n        float _10093 = (_10056 * _10069) * _10083;\n        if (!(_10093 > 0.0))\n        {\n            continue;\n        }\n        vec3 _10106 = min(_9946 + vec3(_10042, _10046, _10050), _9937);\n        int _10126 = int(((_9870.x + _10106.x) + (_9865.x * (_10106.y + (_9865.y * _10106.z)))) + 0.5);\n        vec2 _10140 = vec2(float(_10126 % _9966) * 10.0, 1024.0 + (float(_10126 / _9966) * 11.0));\n        vec2 param_4 = _10140 + vec2(9.5, 10.5);\n        vec4 _10148 = fa_gi_fetch(param_4);\n        bool _10151 = _10148.y < 0.5;\n        bool _10160;\n        if (!_10151)\n        {\n            _10160 = _10148.x > _9875.y;\n        }\n        else\n        {\n            _10160 = _10151;\n        }\n        if (_10160)\n        {\n            continue;\n        }\n        vec3 _10172 = _9961 - (_9900 + (_10106 * _9893));\n        float _10175 = length(_10172);\n        vec3 _10181 = _10172 / vec3(max(_10175, 9.9999997473787516355514526367188e-05));\n        float _10191 = max(9.9999997473787516355514526367188e-05, (dot(-_10181, n) + 1.0) * 0.5);\n        float w = _10093 * (_10191 * _10191);\n        vec3 param_5 = _10181;\n        vec2 param_6 = (_10140 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _10210 = fa_gi_fetch(param_6);\n        float _10217 = _10175 / max(_9870.z, 9.9999997473787516355514526367188e-05);\n        float _10220 = _10210.x;\n        if (_10217 > _10220)\n        {\n            float _10233 = max(_10210.y - (_10220 * _10220), 0.0);\n            float _10238 = _10217 - _10220;\n            float _10247 = _10233 / max(_10233 + (_10238 * _10238), 9.9999999600419720025001879548654e-13);\n            w *= ((_10247 * _10247) * _10247);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _10140 + vec2(0.5, 10.5);\n        vec2 param_8 = _10140 + vec2(1.5, 10.5);\n        vec2 param_9 = _10140 + vec2(2.5, 10.5);\n        vec2 param_10 = _10140 + vec2(3.5, 10.5);\n        vec2 param_11 = _10140 + vec2(4.5, 10.5);\n        vec2 param_12 = _10140 + vec2(5.5, 10.5);\n        vec2 param_13 = _10140 + vec2(6.5, 10.5);\n        vec2 param_14 = _10140 + vec2(7.5, 10.5);\n        vec2 param_15 = _10140 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _9971)) + (fa_gi_fetch(param_9).xyz * _9975)) + (fa_gi_fetch(param_10).xyz * _9979)) + (fa_gi_fetch(param_11).xyz * _9986)) + (fa_gi_fetch(param_12).xyz * _9993)) + (fa_gi_fetch(param_13).xyz * _10002)) + (fa_gi_fetch(param_14).xyz * _10009)) + (fa_gi_fetch(param_15).xyz * _10022)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_9922 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _10372;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _10372 = _9875.x;\n    }\n    else\n    {\n        _10372 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_9870.w * _10372);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _10392 = fa_mesh_fs_params[71].x > 0.0;\n    bool _10400;\n    if (_10392)\n    {\n        _10400 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _10400 = _10392;\n    }\n    vec4 _10401;\n    if (_10400)\n    {\n        _10401 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _10401 = fa_mesh_fs_params[0];\n    }\n    vec3 _10413 = normalize(_10401.xyz - fa_world_pos);\n    int _10418 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _10423 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10423) && (k < 8); k++)\n    {\n        int param = _10418 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _10413;\n        vec3 _10448 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10453 = param_3 * left;\n        acc += (_10448 * _10453);\n        left -= _10453;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _11729 = 1.0 - fa_pv_cover;\n    float left = _11729;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_11729 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _11744 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _11744;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _11785 = vec4(fa_world_pos, 1.0);\n        vec2 _11804 = vec2(dot(fa_mesh_fs_params[26], _11785), dot(fa_mesh_fs_params[27], _11785)) / vec2(max(dot(fa_mesh_fs_params[28], _11785), 9.9999997473787516355514526367188e-05));\n        float _11813;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _11813 = (_11804.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _11813 = 0.5 - (_11804.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_11804.x * 0.5) + 0.5, _11813) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6448 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6456 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6459 = int(_6448);\n    int _6462 = int(_6456);\n    float _6472 = _6456 - float(_6462);\n    int _6527 = (_6459 * 9) + _6462;\n    int _6547 = ((_6459 + 1) * 9) + _6462;\n    return mix(mix(_6523[_6527], _6523[_6527 + 1], _6472), mix(_6523[_6547], _6523[_6547 + 1], _6472), _6448 - float(_6459));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _13436 = false;\n    float _13437 = 1.0;\n    float _13438 = 1.0;\n    float _13439 = 1.0;\n    float _13440 = 0.0;\n    float _13441 = 0.0;\n    float _13442 = 0.0;\n    float _13443 = 0.0;\n    float _13445 = 1.0;\n    bool _13446 = false;\n    vec3 _13447 = vec3(0.0);\n    float _13448 = 1.0;\n    float _13449 = 1.0;\n    float _13450 = 1.0;\n    float _13451 = 0.0;\n    float _13452 = 0.0;\n    vec3 _13453 = vec3(1.0, 0.0, 0.0);\n    vec3 _13454 = vec3(0.0, 0.0, 1.0);\n    float _13455 = 1.0;\n    float _13456 = 1.0;\n    bool _13457 = false;\n    float _13458 = 0.0;\n    vec3 _13459 = vec3(1.0, 0.0, 0.0);\n    float _13460 = 0.0;\n    float _13461 = 0.0;\n    vec3 _13462 = vec3(1.0);\n    float _13463 = 0.0;\n    float _6606 = clamp(s.specular, 0.0, 1.0);\n    float _6610 = clamp(s.ior, 1.0, 3.0);\n    bool _6615 = (_6606 != 1.0) || (_6610 != 1.5);\n    bool _6623;\n    if (!_6615)\n    {\n        _6623 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6623 = _6615;\n    }\n    if (_6623)\n    {\n        float _6631 = (_6610 - 1.0) / (_6610 + 1.0);\n        f0 = mix(min(vec3(_6631 * _6631) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6606, s.albedo, vec3(metallic));\n        _13437 = mix(_6606, 1.0, metallic);\n        _13436 = true;\n    }\n    float _6658 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6658 > 0.0)\n    {\n        float _6666 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13440 = _6658;\n        _13441 = _6666;\n        float _6673 = _6666 * _6666;\n        _13442 = _6673;\n        _13443 = _6673 * _6673;\n        float _6685 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13445 = _6685;\n        _13438 = 1.0 - (_6658 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6685, 0.0, 1.0), 5.0))));\n        _13436 = true;\n    }\n    vec3 _6704 = max(s.sheen_color, vec3(0.0));\n    float _6713 = max(_6704.x, max(_6704.y, _6704.z));\n    if (_6713 > 0.0)\n    {\n        float _6721 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13446 = true;\n        _13447 = _6704;\n        _13448 = _6721;\n        _13449 = _6721 * _6721;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6721;\n        float _6738 = fa_sheen_albedo(param, param_1);\n        _13451 = _6738;\n        _13450 = 1.0 - min(_6713 * _6738, 1.0);\n        _13436 = true;\n    }\n    _13439 = _13438 * _13450;\n    float _6757 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6757 != 0.0)\n    {\n        vec3 _6772 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6772;\n        if (dot(_6772, _6772) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6784 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6784.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6784.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6784.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6788 = t;\n        vec3 _6789 = normalize(_6788);\n        t = _6789;\n        vec3 _6814 = normalize((_6789 * cos(s.anisotropy_rotation)) + ((cross(n, _6789) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _13453 = _6814;\n        _13454 = cross(n, _6814);\n        float _6824 = roughness * roughness;\n        float _6830 = mix(_6824, 1.0, _6757 * _6757);\n        bool _6832 = _6757 > 0.0;\n        _13455 = _6832 ? _6830 : _6824;\n        _13456 = _6832 ? _6824 : _6830;\n        _13452 = _6757;\n        _13436 = true;\n    }\n    float _6849 = clamp(s.hair, 0.0, 1.0);\n    if (_6849 > 0.0)\n    {\n        vec3 _6864 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6864;\n        if (dot(_6864, _6864) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6875 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6875.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6875.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6875.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6879 = t_1;\n        vec3 _6880 = normalize(_6879);\n        t_1 = _6880;\n        vec3 _6889 = cross(n, _6880) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13459 = normalize((t_1 * s.hair_flow.x) + (_6889 * s.hair_flow.y));\n        }\n        else\n        {\n            _13459 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6889 * sin(s.anisotropy_rotation)));\n        }\n        _13457 = true;\n        _13458 = _6849;\n        _13460 = clamp(s.hair_shift, -1.0, 1.0);\n        _13461 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13462 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _13463 = clamp(s.hair_wrap, 0.0, 1.0) * _6849;\n        _13436 = true;\n    }\n    return FaLayers(_13436, _13437, _13438, _13439, _13440, _13441, _13442, _13443, i.world_normal, _13445, _13446, _13447, _13448, _13449, _13450, _13451, _13452, _13453, _13454, _13455, _13456, _13457, _13458, _13459, _13460, _13461, _13462, _13463);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6412 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6415 = _6412.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6415 * _6415, exp2((-9.27999973297119140625) * ndv)) * _6415) + _6412.y)) + _6412.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5847 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5854 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5861 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5867 = dot(bx.xyz, d);\n    float _5871 = dot(by.xyz, d);\n    float _5875 = dot(bz.xyz, d);\n    float _5881;\n    if (_5867 > 9.9999999747524270787835121154785e-07)\n    {\n        _5881 = (1.0 - _5847) / _5867;\n    }\n    else\n    {\n        float _5895;\n        if (_5867 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5895 = ((-1.0) - _5847) / _5867;\n        }\n        else\n        {\n            _5895 = 1000000015047466219876688855040.0;\n        }\n        _5881 = _5895;\n    }\n    float tx = _5881;\n    float _5912;\n    if (_5871 > 9.9999999747524270787835121154785e-07)\n    {\n        _5912 = (1.0 - _5854) / _5871;\n    }\n    else\n    {\n        float _5925;\n        if (_5871 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5925 = ((-1.0) - _5854) / _5871;\n        }\n        else\n        {\n            _5925 = 1000000015047466219876688855040.0;\n        }\n        _5912 = _5925;\n    }\n    float ty = _5912;\n    float _5941;\n    if (_5875 > 9.9999999747524270787835121154785e-07)\n    {\n        _5941 = (1.0 - _5861) / _5875;\n    }\n    else\n    {\n        float _5954;\n        if (_5875 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5954 = ((-1.0) - _5861) / _5875;\n        }\n        else\n        {\n            _5954 = 1000000015047466219876688855040.0;\n        }\n        _5941 = _5954;\n    }\n    float _5966 = tx;\n    float _5969 = (_5966 > 0.0) ? _5966 : 1000000015047466219876688855040.0;\n    tx = _5969;\n    float _5970 = ty;\n    float _5973 = (_5970 > 0.0) ? _5970 : 1000000015047466219876688855040.0;\n    ty = _5973;\n    float _5983 = min(_5969, min(_5973, (_5941 > 0.0) ? _5941 : 1000000015047466219876688855040.0));\n    if (_5983 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5999 = (fa_world_pos + (d * _5983)) - posw.xyz;\n    vec3 _6004;\n    if (dot(_5999, _5999) > 1.0000000133514319600180897396058e-10)\n    {\n        _6004 = normalize(_5999);\n    }\n    else\n    {\n        _6004 = d;\n    }\n    return _6004;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5680;\n    if (lv == 0)\n    {\n        _5680 = 0.0;\n    }\n    else\n    {\n        _5680 = res + 2.0;\n    }\n    float _5690;\n    if (lv == 0)\n    {\n        _5690 = 0.0;\n    }\n    else\n    {\n        _5690 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5680, _5690)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5736;\n    if (res > 64.5)\n    {\n        _5736 = 5.0;\n    }\n    else\n    {\n        _5736 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5751 = clamp(rough, 0.0, 1.0) * (_5736 - 1.0);\n    int _5758 = int(min(floor(_5751), _5736 - 2.0));\n    float _5763 = _5751 - float(_5758);\n    vec3 param = d;\n    vec2 _5767 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5758;\n    vec2 param_4 = _5767;\n    vec3 _5777 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5763 < 0.00200000009499490261077880859375)\n    {\n        return _5777;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5758 + 1;\n    vec2 param_8 = _5767;\n    return mix(_5777, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5763));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6030 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6034 = _6030 > 0.0005000000237487256526947021484375;\n    bool _6040;\n    if (_6034)\n    {\n        _6040 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6040 = _6034;\n    }\n    if (_6040)\n    {\n        float _6046 = rough * rough;\n        float _6075 = 0.60000002384185791015625 * _6046;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6046)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6075, 0.0500000007450580596923828125 + _6075, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6046 * 0.60000002384185791015625)) * _6030;\n    }\n    vec4 _6139;\n    vec4 _6160;\n    vec4 _6174;\n    vec4 _6188;\n    vec4 _6202;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6030;\n        bool _6129;\n        if (_6034)\n        {\n            _6129 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6129 = _6034;\n        }\n        bool run = _6129;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6139 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6139 = fa_mesh_fs_params[47];\n            }\n            origin = _6139.xy;\n            res = _6139.z;\n            wgt = _6139.w;\n            run = _6139.w > 0.0;\n            if (t == 1)\n            {\n                _6160 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6160 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6174 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6174 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6188 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6188 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6202 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6202 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6160;\n                vec4 param_2 = _6174;\n                vec4 param_3 = _6188;\n                vec4 param_4 = _6202;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6968 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6968, _6968) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6968), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6996;\n            if (L.aniso >= 0.0)\n            {\n                _6996 = L.b;\n            }\n            else\n            {\n                _6996 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6996, v), _6996), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7027 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7027.x) + (vec3(L.f90) * _7027.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7097 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7097.x) + _7097.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _7148 = clamp(s.metallic, 0.0, 1.0);\n    float _7152 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _7163 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _7163;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _7148;\n    float param_5 = _7152;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_7148));\n    FaLayers _7180 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _7180;\n    vec3 param_8 = _7163;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _7152;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7474;\n    if (fa_lm.z > 0.5)\n    {\n        _7474 = 0.0;\n    }\n    else\n    {\n        _7474 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _7490 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_7474 >= 1.0) && (!_7490))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _7505 = fa_light_texel(param_1);\n    bool _7520;\n    if (_7490)\n    {\n        _7520 = (int(_7505.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _7520 = _7490;\n    }\n    if (_7520)\n    {\n        return 0.0;\n    }\n    bool _7525 = _7474 < 1.0;\n    bool _7531;\n    if (_7525)\n    {\n        _7531 = _7505.w > 0.5;\n    }\n    else\n    {\n        _7531 = _7525;\n    }\n    return _7531 ? _7474 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _951 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _964 = (c - (ru * hx)) - p;\n        vec3 _970 = ru * (2.0 * hx);\n        float _976 = max(dot(_970, _970), 9.9999999392252902907785028219223e-09);\n        float _980 = dot(_964, _970);\n        float t = clamp((-_980) / _976, 0.0, 1.0);\n        if (_951)\n        {\n            float _995 = dot(r, _970);\n            float _1001 = _976 - (_995 * _995);\n            if (abs(_1001) > (9.9999997473787516355514526367188e-06 * _976))\n            {\n                t = clamp(((dot(r, _964) * _995) - _980) / _1001, 0.0, 1.0);\n            }\n        }\n        return (p + _964) + (_970 * t);\n    }\n    vec3 q = p;\n    float _1033 = dot(r, axis);\n    bool _1041;\n    if (_951)\n    {\n        _1041 = abs(_1033) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1041 = _951;\n    }\n    if (_1041)\n    {\n        float _1051 = dot(c - p, axis) / _1033;\n        if (_1051 > 0.0)\n        {\n            q = p + (r * _1051);\n        }\n    }\n    vec3 _1064 = q - c;\n    vec2 xy = vec2(dot(_1064, ru), dot(_1064, uu));\n    if (shape > 0.5)\n    {\n        float _1079 = length(xy);\n        if (_1079 > hx)\n        {\n            xy *= (hx / _1079);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _870 = dot(d, right);\n    float _874 = dot(d, up);\n    float _885;\n    if (((_870 * _870) + (_874 * _874)) > 1.0000000133514319600180897396058e-10)\n    {\n        _885 = atan(_874, _870) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _885 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_885 - floor(_885)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _657 = abs(d);\n    float _659 = _657.x;\n    float _661 = _657.y;\n    bool _662 = _659 >= _661;\n    bool _670;\n    if (_662)\n    {\n        _670 = _659 >= _657.z;\n    }\n    else\n    {\n        _670 = _662;\n    }\n    int _671;\n    if (_670)\n    {\n        _671 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _684;\n        if (_661 >= _657.z)\n        {\n            _684 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _684 = (d.z > 0.0) ? 4 : 5;\n        }\n        _671 = _684;\n    }\n    return _671;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1117 = fa_light_base(param);\n    bool _1121 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1117;\n    vec4 _1125 = fa_light_texel(param_1);\n    int param_2 = _1117 + 1;\n    vec4 _1130 = fa_light_texel(param_2);\n    float _1133 = _1130.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1143 = _1121 && (_1133 > 2.5);\n    fa_light_is_area = _1143;\n    bool _1145 = _1133 < 0.5;\n    vec3 l;\n    if (_1145)\n    {\n        l = normalize(_1125.xyz);\n        if (_1121)\n        {\n            int param_3 = _1117 + 6;\n            vec4 _1159 = fa_light_texel(param_3);\n            if (_1159.z > 0.5)\n            {\n                int param_4 = _1117 + 4;\n                vec4 _1169 = fa_light_texel(param_4);\n                int param_5 = _1117 + 5;\n                vec4 _1174 = fa_light_texel(param_5);\n                vec2 param_6 = _1159.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1169.xyz) * _1169.w, (-dot(world_pos, _1174.xyz)) * _1174.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1204 = _1125.xyz;\n        vec3 _1206 = _1204 - world_pos;\n        vec3 to_light = _1206;\n        float _1209 = length(_1206);\n        float reach = _1209;\n        bool front = true;\n        if (_1143)\n        {\n            int param_8 = _1117 + 7;\n            reach = max(_1209 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1117 + 4;\n            vec4 _1233 = fa_light_texel(param_9);\n            int param_10 = _1117 + 5;\n            vec4 _1238 = fa_light_texel(param_10);\n            int param_11 = _1117 + 6;\n            vec4 _1243 = fa_light_texel(param_11);\n            float _1244 = _1243.w;\n            int param_12 = _1117 + 2;\n            vec3 _1251 = normalize(fa_light_texel(param_12).xyz);\n            bool _1253 = _1244 > 1.5;\n            bool _1261;\n            if (!_1253)\n            {\n                _1261 = dot(_1251, to_light) < 0.0;\n            }\n            else\n            {\n                _1261 = _1253;\n            }\n            front = _1261;\n            vec3 r = vec3(0.0);\n            bool _1267 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1278;\n            if (_1267)\n            {\n                _1278 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1278 = _1267;\n            }\n            vec4 _1279;\n            if (_1278)\n            {\n                _1279 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1279 = fa_mesh_fs_params[0];\n            }\n            vec3 _1292 = _1279.xyz - world_pos;\n            bool _1296 = dot(n, n) > 0.5;\n            bool _1304;\n            if (_1296)\n            {\n                _1304 = dot(_1292, _1292) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1304 = _1296;\n            }\n            if (_1304)\n            {\n                r = reflect(-normalize(_1292), normalize(n));\n            }\n            vec3 param_13 = _1204;\n            vec3 param_14 = _1251;\n            vec3 param_15 = _1233.xyz;\n            vec3 param_16 = _1238.xyz;\n            float param_17 = _1233.w;\n            float param_18 = _1238.w;\n            float param_19 = _1244;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1340 = length(to_light);\n        dist = _1340;\n        l = to_light / vec3(max(_1340, 9.9999997473787516355514526367188e-05));\n        float _1354 = reach / max(_1125.w, 0.001000000047497451305389404296875);\n        float _1360 = clamp(1.0 - (_1354 * _1354), 0.0, 1.0);\n        float _1362;\n        if (front)\n        {\n            _1362 = _1360 * _1360;\n        }\n        else\n        {\n            _1362 = 0.0;\n        }\n        atten = _1362;\n        bool _1373 = _1133 < 2.5;\n        if ((_1133 > 1.5) && _1373)\n        {\n            int param_22 = _1117 + 2;\n            vec4 _1381 = fa_light_texel(param_22);\n            float _1391 = _1381.w;\n            int param_23 = _1117 + 3;\n            vec4 _1396 = fa_light_texel(param_23);\n            float _1397 = _1396.x;\n            float cos_inner = _1397;\n            if (_1397 > 1.5)\n            {\n                cos_inner = mix(_1391, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1391, cos_inner, dot(-l, normalize(_1381.xyz)));\n        }\n        if (_1121 && (_1133 < 1.5))\n        {\n            int param_24 = _1117 + 6;\n            vec4 _1421 = fa_light_texel(param_24);\n            if (_1421.z > 0.5)\n            {\n                vec3 _1429 = -to_light;\n                int param_25 = _1117 + 4;\n                int param_26 = _1117 + 5;\n                vec3 _1443 = fa_light_texel(param_25).xyz;\n                vec3 _1447 = fa_light_texel(param_26).xyz;\n                vec3 _1456 = vec3(dot(_1429, _1443), dot(_1429, _1447), dot(_1429, cross(_1443, _1447)));\n                vec3 param_27 = _1456;\n                int _1460 = fa_cube_face(param_27);\n                int param_28 = _1460;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1487 = vec2(dot(_1456, cross(param_29, param_30)), dot(_1456, param_30)) / vec2(max(dot(_1456, param_29), 9.9999997473787516355514526367188e-05));\n                int _1491 = _1460 / 3;\n                vec2 param_31 = _1421.xy + (vec2(float(_1460 - (_1491 * 3)), float(_1491)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1487.x), 0.5 - (0.5 * _1487.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1117 + 7;\n            vec4 _1521 = fa_light_texel(param_33);\n            if (_1521.z > 0.5)\n            {\n                int param_34 = _1117 + 2;\n                int param_35 = _1117 + 4;\n                int param_36 = _1117 + 5;\n                vec2 param_37 = _1521.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1121 && _1373)\n            {\n                int param_42 = _1117 + 6;\n                vec4 _1568 = fa_light_texel(param_42);\n                int param_43 = _1117 + 7;\n                vec4 _1573 = fa_light_texel(param_43);\n                bool _1576 = _1568.z > 0.5;\n                bool _1583;\n                if (!_1576)\n                {\n                    _1583 = _1573.z > 0.5;\n                }\n                else\n                {\n                    _1583 = _1576;\n                }\n                if (_1583)\n                {\n                    int param_44 = _1117 + 2;\n                    vec4 _1590 = fa_light_texel(param_44);\n                    vec3 _1594 = normalize(_1590.xyz);\n                    int param_45 = _1117 + 4;\n                    vec4 _1599 = fa_light_texel(param_45);\n                    int param_46 = _1117 + 5;\n                    vec4 _1604 = fa_light_texel(param_46);\n                    if (_1576)\n                    {\n                        vec3 _1612 = -to_light;\n                        float _1619 = _1590.w;\n                        float _1635 = 0.5 / max(dot(_1612, _1594) * (sqrt(max(1.0 - (_1619 * _1619), 0.0)) / max(_1619, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1568.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1612, _1599.xyz) * _1635), 0.5 - (dot(_1612, _1604.xyz) * _1635));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1573.z > 0.5)\n                    {\n                        vec2 param_49 = _1573.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1594;\n                        vec3 param_52 = _1599.xyz;\n                        vec3 param_53 = _1604.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _13424 = _1130.xyz * atten;\n    if (_1121)\n    {\n        _13424 *= fa_light_tint;\n    }\n    int _1703;\n    if (_1145)\n    {\n        _1703 = 0;\n    }\n    else\n    {\n        _1703 = ((_1133 > 1.5) && (_1133 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _13424, atten, 1.0, dist, _1703);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5098 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5105 = texelFetch(fa_screen_tex_fa_shadow_smp, _5098, 0);\n    bool _5108 = _5105.w > 0.5;\n    bool _5118;\n    if (_5108)\n    {\n        _5118 = abs(d - _5105.x) <= tol;\n    }\n    else\n    {\n        _5118 = _5108;\n    }\n    if (_5118)\n    {\n        best = min(best, mod(floor(_5105.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5098;\n    }\n    return best;\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3294 = int(face.y + 0.5);\n    int _3305 = 32 >> _3294;\n    int _3308 = 32 >> ((want < _3294) ? _3294 : want);\n    int n = _3308;\n    vec2 _3320 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3332 = ivec2(clamp(floor(_3320 * float(_3308)), vec2(0.0), vec2(float(_3308 - 1))));\n    ivec2 page = _3332;\n    int _3350 = (((((_3305 * _3305) - (_3308 * _3308)) * 4) / 3) + (_3332.y * _3308)) + _3332.x;\n    int param = int(face.x + 0.5) + (_3350 >> 2);\n    vec4 _3360 = fa_light_texel(param);\n    int _3363 = _3350 & 3;\n    float _3367;\n    if (_3363 == 0)\n    {\n        _3367 = _3360.x;\n    }\n    else\n    {\n        float _3375;\n        if (_3363 == 1)\n        {\n            _3375 = _3360.y;\n        }\n        else\n        {\n            float _3383;\n            if (_3363 == 2)\n            {\n                _3383 = _3360.z;\n            }\n            else\n            {\n                _3383 = _3360.w;\n            }\n            _3375 = _3383;\n        }\n        _3367 = _3375;\n    }\n    if (_3367 < 0.5)\n    {\n        return -1;\n    }\n    int _3402 = int(_3367 + 0.5);\n    int _3406 = (_3402 >> 14) & 15;\n    int _3408 = 32 >> _3406;\n    n = _3408;\n    float _3411 = float(_3408);\n    page = ivec2(clamp(floor(_3320 * _3411), vec2(0.0), vec2(float(_3408 - 1))));\n    int _3423 = (_3402 & 16383) - 1;\n    int _3428 = int(fa_shadows[44].w + 0.5);\n    float _3439 = ((2.0 * face.z) * q.z) / (_3411 * 128.0);\n    float _3444;\n    if (biases.y > 0.0)\n    {\n        _3444 = biases.y;\n    }\n    else\n    {\n        _3444 = 1.5 * _3439;\n    }\n    vec3 _3458 = q + (dq * _3444);\n    float _3466 = _3458.z;\n    int _3486 = _3423 / _3428;\n    vec2 _3496 = vec2(float(_3423 - (_3486 * _3428)), float(_3486)) * 136.0;\n    uv = ((_3496 + vec2(4.0)) + clamp(((((_3458.xy / vec2((2.0 * face.z) * max(_3466, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3496 + vec2(0.5)) / fa_shadows[46].xy, (_3496 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3526;\n    if (biases.x > 0.0)\n    {\n        _3526 = biases.x;\n    }\n    else\n    {\n        _3526 = 1.5 * _3439;\n    }\n    z = vec4(_3466 - (_3526 * (1.0 + (0.5 * biases.z))), _3439, (_3439 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3402 >> 18);\n    return _3406;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2506 = fa_shadow_depth(param, param_1);\n    float _2510;\n    if (conv.x < 0.5)\n    {\n        _2510 = _2506;\n    }\n    else\n    {\n        _2510 = (conv.y * conv.z) / (conv.z - (_2506 * (conv.z - conv.y)));\n    }\n    return _2510;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2408;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2408 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2408 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2408, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2556 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2562 = vec2(cos(_2556), sin(_2556));\n    vec2 dir = _2562;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2571;\n        if (k < 0.0)\n        {\n            _2571 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2571 = k;\n        }\n        float _2594 = clamp((_2571 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2612 = sqrt((float(i) + 0.5) * 0.0625) * _2594;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2612));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2626 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2626 < (zr - (_2612 * plane)))\n            {\n                sum += _2626;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2654 = sum / cnt;\n        float _2664;\n        if (k < 0.0)\n        {\n            _2664 = (-k) / max(_2654, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2664 = k;\n        }\n        fa_shadow_want = ((max(zr - _2654, 0.0) * unit) * _2664) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2562;\n    }\n    float lit = 0.0;\n    int _2698 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2698; i_1++)\n    {\n        float _2717 = sqrt((float(i_1) + 0.5) / float(_2698)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2717));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2717 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2698);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3560 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3567;\n    if (!_3560)\n    {\n        _3567 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3567 = _3560;\n    }\n    if (_3567)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3580 = fa_light_texel(param);\n    float _3581 = _3580.x;\n    if (_3581 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3590 = int(_3581 + 0.5);\n    int param_1 = _3590;\n    vec4 _3594 = fa_light_texel(param_1);\n    int param_2 = _3590 + 1;\n    vec4 _3599 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3602 = _3594.y;\n    if (_3602 > 0.0)\n    {\n        float _3619 = 1.0 - smoothstep(0.75 * _3602, _3602, length(world - fa_shadows[27].xyz));\n        fade = _3619;\n        if (_3619 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3627 = _3594.x;\n    bool _3628 = _3627 > 2.5;\n    int face = 0;\n    bool _3632 = _3627 > 3.5;\n    bool _3644;\n    if (!_3632)\n    {\n        bool _3637 = !_3628;\n        bool _3643;\n        if (_3637)\n        {\n            _3643 = _3627 > 1.5;\n        }\n        else\n        {\n            _3643 = _3637;\n        }\n        _3644 = _3643;\n    }\n    else\n    {\n        _3644 = _3632;\n    }\n    if (_3644)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3658 = clamp(dot(n, l), 0.0, 1.0);\n    float _3664 = sqrt(1.0 - (_3658 * _3658));\n    int _3669 = int(_3594.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3628)\n    {\n        int param_4 = _3590 + 2;\n        vec4 _3688 = fa_light_texel(param_4);\n        int param_5 = (_3590 + 3) + face;\n        vec4 _3695 = fa_light_texel(param_5);\n        if (_3695.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3706 = world - lpos;\n        vec3 axis;\n        if (_3632)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3706;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3664;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3590 + 4;\n            vec3 _3736 = fa_light_texel(param_12).xyz;\n            int param_13 = _3590 + 5;\n            vec3 _3742 = fa_light_texel(param_13).xyz;\n            int param_14 = _3590 + 6;\n            vec3 _3748 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3706, _3736), dot(_3706, _3742), dot(_3706, _3748));\n            vec3 _3768 = vec3(dot(n, _3736), dot(n, _3742), dot(n, _3748));\n            axis = _3768;\n            dq = _3768 * _3664;\n        }\n        planes = _3688.xy;\n        bool _3778 = q.z < _3688.x;\n        bool _3787;\n        if (!_3778)\n        {\n            _3787 = q.z > planes.y;\n        }\n        else\n        {\n            _3787 = _3778;\n        }\n        bool _3800;\n        if (!_3787)\n        {\n            _3800 = abs(q.x) > (_3688.w * q.z);\n        }\n        else\n        {\n            _3800 = _3787;\n        }\n        bool _3813;\n        if (!_3800)\n        {\n            _3813 = abs(q.y) > (_3688.w * q.z);\n        }\n        else\n        {\n            _3813 = _3800;\n        }\n        if (_3813)\n        {\n            return 1.0;\n        }\n        float _3820 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3599.xy, min(sqrt(1.0 - (_3820 * _3820)) / max(abs(dot(n, _3706)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3695.xy, _3688.w, 0.0);\n        int _3893 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3688.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3599.z)), int(_3695.z + 0.5), 5);\n        own = _3893;\n        bool _3898 = (_3669 == 2) && (_3893 < 5);\n        wide = _3898;\n        tries = _3898 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3907 = (_3590 + 2) + (face * 6);\n        int param_15 = _3907;\n        int param_16 = _3907 + 1;\n        int param_17 = _3907 + 3;\n        vec4 _3921 = fa_light_texel(param_17);\n        int param_18 = _3907 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3907 + 5;\n        vec4 _3930 = fa_light_texel(param_19);\n        float _3942 = _3930.x * max(dot(_3921, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3959 = clamp(dot(n, _3921.xyz), -1.0, 1.0);\n        float _3978 = min(sqrt(1.0 - (_3959 * _3959)) / max(abs(dot(n, world - lpos)) / max(dot(_3921, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3981 = _3599.y;\n        float _3983;\n        if (_3981 > 0.0)\n        {\n            _3983 = _3981;\n        }\n        else\n        {\n            _3983 = 1.5 * _3942;\n        }\n        vec4 _4003 = vec4(world + (n * (_3983 * _3664)), 1.0);\n        float _4007 = dot(_3921, _4003);\n        if (_4007 < _3930.y)\n        {\n            return 1.0;\n        }\n        vec2 _4024 = vec2(dot(fa_light_texel(param_15), _4003), dot(fa_light_texel(param_16), _4003)) / vec2(_4007);\n        uv = _4024;\n        bool _4029 = _4024.x < rect.x;\n        bool _4038;\n        if (!_4029)\n        {\n            _4038 = uv.x > rect.z;\n        }\n        else\n        {\n            _4038 = _4029;\n        }\n        bool _4047;\n        if (!_4038)\n        {\n            _4047 = uv.y < rect.y;\n        }\n        else\n        {\n            _4047 = _4038;\n        }\n        bool _4056;\n        if (!_4047)\n        {\n            _4056 = uv.y > rect.w;\n        }\n        else\n        {\n            _4056 = _4047;\n        }\n        if (_4056)\n        {\n            return 1.0;\n        }\n        float _4062 = _3599.x;\n        float _4064;\n        if (_4062 > 0.0)\n        {\n            _4064 = _4062;\n        }\n        else\n        {\n            _4064 = 1.5 * _3942;\n        }\n        z = vec4(_4007 - (_4064 * (1.0 + (0.5 * _3978))), _3942, (_3942 * min(_3978, 3.0)) * 0.5, 0.0);\n        planes = _3930.yz;\n    }\n    float s = -1.0;\n    int _4104;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4136;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3628)\n        {\n            if (wide)\n            {\n                _4104 = min((own + 2), 5);\n            }\n            else\n            {\n                _4104 = own;\n            }\n            int param_20 = _4104;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4125 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4125;\n            if (_4125 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4136 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4136 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3669;\n        float param_37 = _3594.w;\n        float param_38 = _4136;\n        float _4179 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4179 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4179;\n        if (_3628)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4199;\n    if (s < 0.0)\n    {\n        _4199 = 1.0;\n    }\n    else\n    {\n        _4199 = mix(1.0, s, fade);\n    }\n    return _4199;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5138 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5144;\n    if (_5138)\n    {\n        _5144 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5144 = _5138;\n    }\n    bool _5150;\n    if (_5144)\n    {\n        _5150 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5150 = _5144;\n    }\n    if (_5150)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5162 = fa_light_texel(param);\n        float _5163 = _5162.z;\n        if (_5163 > 0.5)\n        {\n            traced = true;\n            float _5176 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5181 = fa_rt_slope;\n            float _5182 = ((0.00200000009499490261077880859375 * _5176) + 0.00999999977648258209228515625) + _5181;\n            vec4 _5188 = vec4(world, 1.0);\n            float _5193 = dot(fa_mesh_fs_params[28], _5188);\n            if (_5193 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5210 = vec2(dot(fa_mesh_fs_params[26], _5188), dot(fa_mesh_fs_params[27], _5188)) / vec2(_5193);\n                float _5215 = (_5210.x * 0.5) + 0.5;\n                float _5219;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5219 = (_5210.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5219 = 0.5 - (_5210.y * 0.5);\n                }\n                bool _5235 = _5215 >= 0.0;\n                bool _5241;\n                if (_5235)\n                {\n                    _5241 = _5215 < 1.0;\n                }\n                else\n                {\n                    _5241 = _5235;\n                }\n                bool _5247;\n                if (_5241)\n                {\n                    _5247 = _5219 >= 0.0;\n                }\n                else\n                {\n                    _5247 = _5241;\n                }\n                bool _5253;\n                if (_5247)\n                {\n                    _5253 = _5219 < 1.0;\n                }\n                else\n                {\n                    _5253 = _5247;\n                }\n                if (_5253)\n                {\n                    ivec2 _5260 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5271 = clamp(ivec2(vec2(_5215, _5219) * fa_mesh_fs_params[24].zw), ivec2(0), _5260 - ivec2(1));\n                    bool _5274 = _5163 < 1.5;\n                    float _5275;\n                    if (_5274)\n                    {\n                        _5275 = 1.0;\n                    }\n                    else\n                    {\n                        _5275 = (_5163 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5289 = texelFetch(fa_screen_tex_fa_shadow_smp, _5271, 0);\n                    bool _5292 = _5289.w > 0.5;\n                    bool _5302;\n                    if (_5292)\n                    {\n                        _5302 = abs(_5176 - _5289.x) <= _5182;\n                    }\n                    else\n                    {\n                        _5302 = _5292;\n                    }\n                    if (_5302)\n                    {\n                        best = mod(floor(_5289.z / _5275), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5271;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5271 + ivec2(-1);\n                        ivec2 param_2 = _5260;\n                        float param_3 = _5176;\n                        float param_4 = _5182;\n                        float param_5 = _5275;\n                        float param_6 = best;\n                        float _5327 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5327;\n                        ivec2 param_7 = _5271 + ivec2(0, -1);\n                        ivec2 param_8 = _5260;\n                        float param_9 = _5176;\n                        float param_10 = _5182;\n                        float param_11 = _5275;\n                        float param_12 = _5327;\n                        float _5342 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5342;\n                        ivec2 param_13 = _5271 + ivec2(1, -1);\n                        ivec2 param_14 = _5260;\n                        float param_15 = _5176;\n                        float param_16 = _5182;\n                        float param_17 = _5275;\n                        float param_18 = _5342;\n                        float _5357 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5357;\n                        ivec2 param_19 = _5271 + ivec2(-1, 0);\n                        ivec2 param_20 = _5260;\n                        float param_21 = _5176;\n                        float param_22 = _5182;\n                        float param_23 = _5275;\n                        float param_24 = _5357;\n                        float _5372 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5372;\n                        ivec2 param_25 = _5271 + ivec2(1, 0);\n                        ivec2 param_26 = _5260;\n                        float param_27 = _5176;\n                        float param_28 = _5182;\n                        float param_29 = _5275;\n                        float param_30 = _5372;\n                        float _5387 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5387;\n                        ivec2 param_31 = _5271 + ivec2(-1, 1);\n                        ivec2 param_32 = _5260;\n                        float param_33 = _5176;\n                        float param_34 = _5182;\n                        float param_35 = _5275;\n                        float param_36 = _5387;\n                        float _5402 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5402;\n                        ivec2 param_37 = _5271 + ivec2(0, 1);\n                        ivec2 param_38 = _5260;\n                        float param_39 = _5176;\n                        float param_40 = _5182;\n                        float param_41 = _5275;\n                        float param_42 = _5402;\n                        float _5417 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5417;\n                        ivec2 param_43 = _5271 + ivec2(1);\n                        ivec2 param_44 = _5260;\n                        float param_45 = _5176;\n                        float param_46 = _5182;\n                        float param_47 = _5275;\n                        float param_48 = _5417;\n                        float _5432 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5432;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5451 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5260.x, 0), 0);\n                        float _5455;\n                        if (_5274)\n                        {\n                            _5455 = _5451.y;\n                        }\n                        else\n                        {\n                            float _5463;\n                            if (_5163 < 2.5)\n                            {\n                                _5463 = _5451.z;\n                            }\n                            else\n                            {\n                                _5463 = _5451.w;\n                            }\n                            _5455 = _5463;\n                        }\n                        if (_5455 < 16777214.0)\n                        {\n                            float param_49 = _5455;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5482 = !traced;\n    bool _5489;\n    if (!_5482)\n    {\n        _5489 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5489 = _5482;\n    }\n    if (_5489)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5502 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5502;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2447;\n    if (i == 0)\n    {\n        _2447 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2465;\n        if (i == 1)\n        {\n            _2465 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2473;\n            if (i == 2)\n            {\n                _2473 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2473 = fa_shadows[24].w;\n            }\n            _2465 = _2473;\n        }\n        _2447 = _2465;\n    }\n    return _2447;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2763 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2768 = clamp(dot(n, l), 0.0, 1.0);\n    float _2774 = sqrt(1.0 - (_2768 * _2768));\n    float _2782 = min(_2774 / max(_2768, 0.20000000298023223876953125), 4.0);\n    float _2787;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2787 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2787 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2812 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2787 * _2774)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2812.xy;\n    z = vec4(0.0);\n    float _2820 = _2812.x;\n    bool _2823 = _2820 < rect.x;\n    bool _2832;\n    if (!_2823)\n    {\n        _2832 = _2820 > rect.z;\n    }\n    else\n    {\n        _2832 = _2823;\n    }\n    bool _2841;\n    if (!_2832)\n    {\n        _2841 = _2812.y < rect.y;\n    }\n    else\n    {\n        _2841 = _2832;\n    }\n    bool _2850;\n    if (!_2841)\n    {\n        _2850 = _2812.y > rect.w;\n    }\n    else\n    {\n        _2850 = _2841;\n    }\n    bool _2857;\n    if (!_2850)\n    {\n        _2857 = _2812.z > 1.0;\n    }\n    else\n    {\n        _2857 = _2850;\n    }\n    if (_2857)\n    {\n        return false;\n    }\n    float _2866;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2866 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2866 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2812.z - ((_2866 * (1.0 + (0.5 * _2782))) / _2763), fa_shadows[ci * 1 + 20].x, _2763, ((fa_shadows[ci * 1 + 20].x * min(_2782, 3.0)) * 0.5) / _2763);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2916 = fa_vsm_texel(param);\n    int _2919 = entry & 3;\n    float _2922;\n    if (_2919 == 0)\n    {\n        _2922 = _2916.x;\n    }\n    else\n    {\n        float _2930;\n        if (_2919 == 1)\n        {\n            _2930 = _2916.y;\n        }\n        else\n        {\n            float _2938;\n            if (_2919 == 2)\n            {\n                _2938 = _2916.z;\n            }\n            else\n            {\n                _2938 = _2916.w;\n            }\n            _2930 = _2938;\n        }\n        _2922 = _2930;\n    }\n    return _2922;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2965 = 0.125 * exp2(float(level));\n    float _2971 = exp2(float(got - level));\n    float _2994 = _2965 * _2971;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2965)) + vec2(0.5))) / vec2(_2971)) * _2994), _2994, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3013 = 0.125 * exp2(float(level));\n    vec2 _3022 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3013));\n    float _3024 = _3022.x;\n    bool _3025 = _3024 < 0.0;\n    bool _3032;\n    if (!_3025)\n    {\n        _3032 = _3022.y < 0.0;\n    }\n    else\n    {\n        _3032 = _3025;\n    }\n    bool _3039;\n    if (!_3032)\n    {\n        _3039 = _3024 >= 64.0;\n    }\n    else\n    {\n        _3039 = _3032;\n    }\n    bool _3046;\n    if (!_3039)\n    {\n        _3046 = _3022.y >= 64.0;\n    }\n    else\n    {\n        _3046 = _3039;\n    }\n    if (_3046)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3062 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3022)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3062.y * 64) + _3062.x;\n    float _3074 = fa_vsm_entry(param, param_1);\n    if (_3074 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3086 = (int(_3074 + 0.5) >> 14) & 15;\n    if (_3086 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3086;\n        vec2 param_4 = _3022;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3074);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3022 * _3013), _3013, _3074);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3123 = int(found.w + 0.5);\n    int _3131 = (_3123 & 16383) - 1;\n    int _3137 = int(fa_shadows[44].w + 0.5);\n    float _3141 = found.z * 0.0078125;\n    float _3146;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3146 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3146 = found.z * 0.01171875;\n    }\n    float _3159 = _3146 * b.z;\n    int _3185 = _3131 / _3137;\n    vec2 _3196 = vec2(float(_3131 - (_3185 * _3137)), float(_3185)) * 136.0;\n    uv = ((_3196 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3159)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3196 + vec2(0.5)) / fa_shadows[46].xy, (_3196 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3230 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3235;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3235 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3235 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3159)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3235 * (1.0 + (0.5 * b.w))) / _3230), _3141, _3230, ((_3141 * min(b.w, 3.0)) * 0.5) / _3230);\n    fa_vsm_fresh = float(_3123 >> 18);\n    return (_3123 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4219 = int(fa_shadows[25].x + 0.5);\n    if (_4219 < 1)\n    {\n        return 1.0;\n    }\n    bool _4228 = fa_shadows[29].y > 0.5;\n    float _4238 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4241;\n    if (_4228)\n    {\n        _4241 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4219 - 1;\n        _4241 = fa_shadow_split_at(param);\n    }\n    if (_4238 > _4241)\n    {\n        return 1.0;\n    }\n    int _4263 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4228)\n    {\n        int _4280 = int(fa_shadows[45].w + 0.5);\n        float _4295 = log2(max(((fa_shadows[45].x * _4238) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4300 = clamp(int(floor(_4295)), 0, _4280);\n        own = _4300;\n        if (((fa_shadows[25].y > 0.0) && (_4295 > 0.0)) && (_4300 < _4280))\n        {\n            t = clamp((fract(_4295) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4325 = (_4263 == 2) && (own < _4280);\n        wide = _4325;\n        int _4327;\n        if (_4325)\n        {\n            _4327 = min((own + 2), _4280);\n        }\n        else\n        {\n            _4327 = own;\n        }\n        m = _4327;\n        end = _4280 + 1;\n        tries = _4280 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4343 = _4219 > 1;\n        bool _4350;\n        if (_4343)\n        {\n            _4350 = _4238 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4350 = _4343;\n        }\n        if (_4350)\n        {\n            m = 1;\n        }\n        bool _4354 = _4219 > 2;\n        bool _4361;\n        if (_4354)\n        {\n            _4361 = _4238 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4361 = _4354;\n        }\n        if (_4361)\n        {\n            m = 2;\n        }\n        bool _4365 = _4219 > 3;\n        bool _4372;\n        if (_4365)\n        {\n            _4372 = _4238 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4372 = _4365;\n        }\n        if (_4372)\n        {\n            m = 3;\n        }\n        int _4376 = min(_4219, 4);\n        end = _4376;\n        tries = _4376;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4228)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4412 = clamp(dot(n, l), 0.0, 1.0);\n        float _4418 = sqrt(1.0 - (_4412 * _4412));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4418, min(_4418 / max(_4412, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4511;\n    int _4582;\n    float _4610;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4228)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4465 = fa_vsm_page_at(param_1, param_2);\n            float _4467 = _4465.w;\n            bool _4468 = _4467 >= 0.0;\n            has = _4468;\n            none = (_4467 > (-1.5)) && (!_4468);\n            if (_4468)\n            {\n                vec4 param_3 = _4465;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4488 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4488;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4504 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4504;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4511 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4511 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4263;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4511;\n            float _4553 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4553;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4582 = end;\n            }\n            else\n            {\n                _4582 = m + 1;\n            }\n            m = _4582;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4228)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4610 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4610 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4629 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4610, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4238 - (fa_shadow_split_at(param_29) - _4629)) / _4629, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4228)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4228)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4678 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4238 - (fa_shadows[24].x - _4678)) / _4678, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4699;\n        if ((found + 1) < _4219)\n        {\n            _4699 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4699 = 1.0;\n        }\n        s = mix(s, _4699, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _4889 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4895;\n    if (_4889)\n    {\n        _4895 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4895 = _4889;\n    }\n    if (_4895)\n    {\n        float _4909 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4917 = vec4(fa_world_pos, 1.0);\n        float _4923 = dot(fa_mesh_fs_params[28], _4917);\n        if (_4923 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4942 = vec2(dot(fa_mesh_fs_params[26], _4917), dot(fa_mesh_fs_params[27], _4917)) / vec2(_4923);\n            float _4947 = (_4942.x * 0.5) + 0.5;\n            float _4951;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4951 = (_4942.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4951 = 0.5 - (_4942.y * 0.5);\n            }\n            bool _4967 = _4947 >= 0.0;\n            bool _4973;\n            if (_4967)\n            {\n                _4973 = _4947 < 1.0;\n            }\n            else\n            {\n                _4973 = _4967;\n            }\n            bool _4979;\n            if (_4973)\n            {\n                _4979 = _4951 >= 0.0;\n            }\n            else\n            {\n                _4979 = _4973;\n            }\n            bool _4985;\n            if (_4979)\n            {\n                _4985 = _4951 < 1.0;\n            }\n            else\n            {\n                _4985 = _4979;\n            }\n            if (_4985)\n            {\n                ivec2 _5001 = clamp(ivec2(vec2(_4947, _4951) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _5009 = texelFetch(fa_screen_tex_fa_shadow_smp, _5001, 0);\n                bool _5012 = _5009.w > 0.5;\n                bool _5028;\n                if (_5012)\n                {\n                    _5028 = abs(_4909 - _5009.x) <= (((0.00200000009499490261077880859375 * _4909) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5028 = _5012;\n                }\n                if (_5028)\n                {\n                    rt_hit = true;\n                    rt_vis = _5009.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5048 = texelFetch(fa_screen_tex_fa_shadow_smp, _5001 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5049 = _5048.x;\n                        if (_5049 < 16777214.0)\n                        {\n                            float param = _5049;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5062 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5062)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5075 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5075;\n    }\n    if (rt_hit)\n    {\n        float _5080;\n        if (_5062)\n        {\n            _5080 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5080 = rt_vis;\n        }\n        return _5080;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7201 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7208;\n    if (!_7201)\n    {\n        _7208 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7208 = _7201;\n    }\n    if (_7208)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7221 = fa_light_texel(param);\n    float _7222 = _7221.y;\n    float len = _7222;\n    if (_7222 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7232 = fa_mesh_fs_params[71].x > 0.0;\n    bool _7240;\n    if (_7232)\n    {\n        _7240 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _7240 = _7232;\n    }\n    vec4 _7241;\n    if (_7240)\n    {\n        _7241 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _7241 = fa_mesh_fs_params[0];\n    }\n    float _7252 = length(world - _7241.xyz);\n    float _7261 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7252);\n    if (_7261 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7267 = len;\n    float _7270 = min(_7267, 0.89999997615814208984375 * dist);\n    len = _7270;\n    float _7275 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7252);\n    float _7280 = _7275 + (0.5 * _7270);\n    vec3 _7286 = world + (gn * _7275);\n    float _7288 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7349;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7303 = (float(k) + _7288) * 0.083333335816860198974609375;\n        vec3 _7311 = _7286 + (l * (_7303 * len));\n        vec4 _7317 = vec4(_7311, 1.0);\n        float _7322 = dot(fa_mesh_fs_params[28], _7317);\n        if (_7322 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7340 = vec2(dot(fa_mesh_fs_params[26], _7317), dot(fa_mesh_fs_params[27], _7317)) / vec2(_7322);\n        float _7344 = _7340.x * 0.5;\n        float _7345 = _7344 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7349 = (_7340.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7349 = 0.5 - (_7340.y * 0.5);\n        }\n        bool _7365 = _7345 < 0.0;\n        bool _7372;\n        if (!_7365)\n        {\n            _7372 = _7345 >= 1.0;\n        }\n        else\n        {\n            _7372 = _7365;\n        }\n        bool _7379;\n        if (!_7372)\n        {\n            _7379 = _7349 < 0.0;\n        }\n        else\n        {\n            _7379 = _7372;\n        }\n        bool _7386;\n        if (!_7379)\n        {\n            _7386 = _7349 >= 1.0;\n        }\n        else\n        {\n            _7386 = _7379;\n        }\n        if (_7386)\n        {\n            break;\n        }\n        vec4 _7410 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7345, _7349) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7410.w < 0.5)\n        {\n            continue;\n        }\n        float _7428 = (dot(fa_mesh_fs_params[29].xyz, _7311) + fa_mesh_fs_params[29].w) - _7410.x;\n        if ((_7428 > _7275) && (_7428 < _7280))\n        {\n            occ = max(occ, (1.0 - (_7303 * _7303)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7345, 0.5 - _7344), min(_7349, 1.0 - _7349))));\n        }\n    }\n    return 1.0 - (occ * _7261);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7598 = fa_baked_keep(param);\n    if (_7598 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7624 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _13592 = _7624.color;\n    float _13593 = _7624.attenuation;\n    float _13594 = _7624.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _7628 = shadow_always || fa_light_is_area;\n    bool _7635;\n    if (!_7628)\n    {\n        _7635 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _7635 = _7628;\n    }\n    bool _7644;\n    if (!_7635)\n    {\n        _7644 = dot(seen, _7624.direction) > 0.0;\n    }\n    else\n    {\n        _7644 = _7635;\n    }\n    bool _7653;\n    if (!_7644)\n    {\n        _7653 = dot(coat, _7624.direction) > 0.0;\n    }\n    else\n    {\n        _7653 = _7644;\n    }\n    bool _7660;\n    if (_7653)\n    {\n        _7660 = _7624.type == 0;\n    }\n    else\n    {\n        _7660 = _7653;\n    }\n    if (_7660 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7624.direction;\n        float _7671 = fa_shadow_factor(param_5, param_6);\n        _13594 = _7671;\n        _13592 = (_13592 * _7671) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7688;\n        if (_7653)\n        {\n            _7688 = _7624.type != 0;\n        }\n        else\n        {\n            _7688 = _7653;\n        }\n        bool _7694;\n        if (_7688)\n        {\n            _7694 = _13593 > 0.0;\n        }\n        else\n        {\n            _7694 = _7688;\n        }\n        if (_7694)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7624.direction;\n            float _7713 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _13594 = _7713;\n            _13592 = (_13592 * _7713) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7732;\n    if (_7653)\n    {\n        _7732 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _7732 = _7653;\n    }\n    bool _7738;\n    if (_7732)\n    {\n        _7738 = _13593 > 0.0;\n    }\n    else\n    {\n        _7738 = _7732;\n    }\n    if (_7738)\n    {\n        float _7745;\n        if (_7624.type == 0)\n        {\n            _7745 = 1000000000.0;\n        }\n        else\n        {\n            _7745 = _7624._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7624.direction;\n        float param_18 = _7745;\n        float _7763 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _13594 *= _7763;\n        _13592 *= _7763;\n    }\n    float _7776 = _13593;\n    float _7777 = _7776 * _7598;\n    _13593 = _7777;\n    vec3 _7781 = _13592;\n    vec3 _7782 = _7781 * _7598;\n    _13592 = _7782;\n    return LightSample(_7624.direction, _7782, _7777, _13594, _7624._distance, _7624.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4743 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4746;\n            if (_4743 == 0)\n            {\n                _4746 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4754;\n                if (_4743 == 1)\n                {\n                    _4754 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4762;\n                    if (_4743 == 2)\n                    {\n                        _4762 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4770;\n                        if (_4743 == 3)\n                        {\n                            _4770 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4780 = bvec3(_4743 == 4);\n                            _4770 = vec3(_4780.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4780.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4780.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4762 = _4770;\n                    }\n                    _4754 = _4762;\n                }\n                _4746 = _4754;\n            }\n            paint = mix(_4746, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4802 = int(fa_shadows[25].x + 0.5);\n    float _4812 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4815 = _4802 > 0;\n    bool _4824;\n    if (_4815)\n    {\n        int param = _4802 - 1;\n        _4824 = _4812 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4824 = _4815;\n    }\n    if (_4824)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4828 = _4802 > 1;\n        bool _4835;\n        if (_4828)\n        {\n            _4835 = _4812 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4835 = _4828;\n        }\n        if (_4835)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4839 = _4802 > 2;\n        bool _4846;\n        if (_4839)\n        {\n            _4846 = _4812 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4846 = _4839;\n        }\n        if (_4846)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4850 = _4802 > 3;\n        bool _4857;\n        if (_4850)\n        {\n            _4857 = _4812 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4857 = _4850;\n        }\n        if (_4857)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _11678 = int(fa_pv_info.x + 0.5);\n    vec3 _11682;\n    if (_11678 == 0)\n    {\n        _11682 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _11689;\n        if (_11678 == 1)\n        {\n            _11689 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _11699 = bvec3(_11678 == 2);\n            _11689 = vec3(_11699.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _11699.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _11699.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _11682 = _11689;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _11682 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8250 = ivec2(frag) & ivec2(3);\n    int _8253 = _8250.x;\n    int _8256 = _8250.y;\n    int _8257 = _8256 & 1;\n    int _8270 = _8256 >> 1;\n    return (float((4 * ((2 * ((_8253 & 1) ^ _8257)) + _8257)) + ((2 * ((_8253 >> 1) ^ _8270)) + _8270)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8293 = fa_mesh_fs_params[55].z > 0.5;\n    if (_8293)\n    {\n        vec3 param = c;\n        vec3 _8298 = fa_linear_to_srgb(param);\n        c = _8298;\n    }\n    float _8303 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _8308;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _8318;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _8318 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _8318 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8318, 0.0);\n        _8308 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8308 = 0.5;\n    }\n    c = floor((c * _8303) + vec3(_8308)) / vec3(_8303);\n    if (_8293)\n    {\n        vec3 param_2 = c;\n        vec3 _8348 = fa_srgb_to_linear(param_2);\n        c = _8348;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _13100 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13100 = -_13100;\n    }\n    vec2 param = fa_uv;\n    vec2 _12585 = fa_retro_uv(param);\n    bool _12592 = fa_mesh_fs_params[71].x > 0.0;\n    bool _12600;\n    if (_12592)\n    {\n        _12600 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _12600 = _12592;\n    }\n    vec4 _12601;\n    if (_12600)\n    {\n        _12601 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _12601 = fa_mesh_fs_params[0];\n    }\n    vec3 _12613 = normalize(_12601.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _13100, fa_world_tangent, _12585, fa_vertex_color, _12613, gl_FrontFacing);\n    Surface _12621 = fa_standard_surface(param_2);\n    vec3 _13139 = _12621.albedo;\n    float _13140 = _12621.alpha;\n    vec3 _13141 = _12621.normal;\n    float _13142 = _12621.metallic;\n    float _13143 = _12621.roughness;\n    float _13144 = _12621.occlusion;\n    vec3 _13145 = _12621.emission;\n    float _13146 = _12621.clearcoat;\n    float _13147 = _12621.clearcoat_roughness;\n    vec3 _13148 = _12621.sheen_color;\n    float _13149 = _12621.sheen_roughness;\n    float _13150 = _12621.anisotropy;\n    float _13151 = _12621.anisotropy_rotation;\n    float _13152 = _12621.specular;\n    float _13153 = _12621.ior;\n    vec3 _13154 = _12621.specular_color;\n    float _13155 = _12621.transmission;\n    float _13156 = _12621.thickness;\n    vec3 _13157 = _12621.attenuation_color;\n    float _13158 = _12621.attenuation_distance;\n    float _13159 = _12621.hair;\n    float _13160 = _12621.hair_shift;\n    float _13161 = _12621.hair_secondary_shift;\n    vec3 _13162 = _12621.hair_secondary_color;\n    float _13163 = _12621.hair_wrap;\n    vec2 _13164 = _12621.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _13100, fa_world_tangent, _12585, fa_vertex_color, _12613, gl_FrontFacing);\n    Surface param_4 = _12621;\n    surface(param_3, param_4);\n    _13139 = param_4.albedo;\n    _13140 = param_4.alpha;\n    _13141 = param_4.normal;\n    _13142 = param_4.metallic;\n    _13143 = param_4.roughness;\n    _13144 = param_4.occlusion;\n    _13145 = param_4.emission;\n    _13146 = param_4.clearcoat;\n    _13147 = param_4.clearcoat_roughness;\n    _13148 = param_4.sheen_color;\n    _13149 = param_4.sheen_roughness;\n    _13150 = param_4.anisotropy;\n    _13151 = param_4.anisotropy_rotation;\n    _13152 = param_4.specular;\n    _13153 = param_4.ior;\n    _13154 = param_4.specular_color;\n    _13155 = param_4.transmission;\n    _13156 = param_4.thickness;\n    _13157 = param_4.attenuation_color;\n    _13158 = param_4.attenuation_distance;\n    _13159 = param_4.hair;\n    _13160 = param_4.hair_shift;\n    _13161 = param_4.hair_secondary_shift;\n    _13162 = param_4.hair_secondary_color;\n    _13163 = param_4.hair_wrap;\n    _13164 = param_4.hair_flow;\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        vec3 param_5 = fa_world_pos;\n        Surface param_6 = Surface(_13139, _13140, _13141, _13142, _13143, _13144, _13145, _13146, _13147, _13148, _13149, _13150, _13151, _13152, _13153, _13154, _13155, _13156, _13157, _13158, _13159, _13160, _13161, _13162, _13163, _13164);\n        fa_ground_blend(param_5, param_6);\n        _13139 = param_6.albedo;\n        _13140 = param_6.alpha;\n        _13141 = param_6.normal;\n        _13142 = param_6.metallic;\n        _13143 = param_6.roughness;\n        _13144 = param_6.occlusion;\n        _13145 = param_6.emission;\n        _13146 = param_6.clearcoat;\n        _13147 = param_6.clearcoat_roughness;\n        _13148 = param_6.sheen_color;\n        _13149 = param_6.sheen_roughness;\n        _13150 = param_6.anisotropy;\n        _13151 = param_6.anisotropy_rotation;\n        _13152 = param_6.specular;\n        _13153 = param_6.ior;\n        _13154 = param_6.specular_color;\n        _13155 = param_6.transmission;\n        _13156 = param_6.thickness;\n        _13157 = param_6.attenuation_color;\n        _13158 = param_6.attenuation_distance;\n        _13159 = param_6.hair;\n        _13160 = param_6.hair_shift;\n        _13161 = param_6.hair_secondary_shift;\n        _13162 = param_6.hair_secondary_color;\n        _13163 = param_6.hair_wrap;\n        _13164 = param_6.hair_flow;\n    }\n    vec3 param_7 = fa_world_pos;\n    vec3 param_8 = _13100;\n    vec3 param_9 = _13139;\n    vec3 param_10 = _13141;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _13139 = param_9;\n    _13141 = param_10;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_11 = Surface(_13139, _13140, _13141, _13142, _13143, _13144, _13145, _13146, _13147, _13148, _13149, _13150, _13151, _13152, _13153, _13154, _13155, _13156, _13157, _13158, _13159, _13160, _13161, _13162, _13163, _13164);\n        vec3 param_12 = _13100;\n        fa_apply_weather(param_11, param_12);\n        _13139 = param_11.albedo;\n        _13140 = param_11.alpha;\n        _13141 = param_11.normal;\n        _13142 = param_11.metallic;\n        _13143 = param_11.roughness;\n        _13144 = param_11.occlusion;\n        _13145 = param_11.emission;\n        _13146 = param_11.clearcoat;\n        _13147 = param_11.clearcoat_roughness;\n        _13148 = param_11.sheen_color;\n        _13149 = param_11.sheen_roughness;\n        _13150 = param_11.anisotropy;\n        _13151 = param_11.anisotropy_rotation;\n        _13152 = param_11.specular;\n        _13153 = param_11.ior;\n        _13154 = param_11.specular_color;\n        _13155 = param_11.transmission;\n        _13156 = param_11.thickness;\n        _13157 = param_11.attenuation_color;\n        _13158 = param_11.attenuation_distance;\n        _13159 = param_11.hair;\n        _13160 = param_11.hair_shift;\n        _13161 = param_11.hair_secondary_shift;\n        _13162 = param_11.hair_secondary_color;\n        _13163 = param_11.hair_wrap;\n        _13164 = param_11.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _13139;\n    }\n    else\n    {\n        vec3 _12684 = _13141;\n        vec3 _12685 = normalize(_12684);\n        bool _12691 = fa_mesh_fs_params[54].y > 0.5;\n        bool _12697;\n        if (_12691)\n        {\n            _12697 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _12697 = _12691;\n        }\n        if (_12697)\n        {\n            vec3 param_13 = _12685;\n            vec3 param_14 = _12613;\n            fa_pv_apply(param_13, param_14);\n        }\n        _13141 = _12685;\n        vec3 param_15 = _12685;\n        SurfaceInput param_16 = SurfaceInput(fa_world_pos, _13100, fa_world_tangent, _12585, fa_vertex_color, _12613, gl_FrontFacing);\n        Surface param_17 = Surface(_13139, _13140, _13141, _13142, _13143, _13144, _13145, _13146, _13147, _13148, _13149, _13150, _13151, _13152, _13153, _13154, _13155, _13156, _13157, _13158, _13159, _13160, _13161, _13162, _13163, _13164);\n        vec3 param_18 = fa_indirect_diffuse(param_15);\n        vec3 lit = ambient(param_16, param_17, param_18);\n        int _12720 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _12720; ln++)\n        {\n            int param_19 = ln;\n            int _12733 = fa_cl_light(param_19);\n            int param_20 = _12733;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            int param_21 = _12733;\n            vec3 param_22 = fa_world_pos;\n            vec3 param_23 = _13100;\n            vec3 param_24 = _13100;\n            vec3 param_25 = _13100;\n            bool param_26 = true;\n            LightSample _12754 = fa_light_shadowed(param_21, param_22, param_23, param_24, param_25, param_26);\n            SurfaceInput param_27 = SurfaceInput(fa_world_pos, _13100, fa_world_tangent, _12585, fa_vertex_color, _12613, gl_FrontFacing);\n            Surface param_28 = Surface(_13139, _13140, _13141, _13142, _13143, _13144, _13145, _13146, _13147, _13148, _13149, _13150, _13151, _13152, _13153, _13154, _13155, _13156, _13157, _13158, _13159, _13160, _13161, _13162, _13163, _13164);\n            LightSample param_29 = _12754;\n            lit += light(param_27, param_28, param_29);\n        }\n        result = lit;\n    }\n    vec3 _12769 = result;\n    vec3 _12770 = _12769 + _13145;\n    result = _12770;\n    vec3 param_30 = _12770;\n    vec3 param_31 = fa_world_pos;\n    vec3 _12776 = fa_shadow_debug(param_30, param_31);\n    result = _12776;\n    vec3 param_32 = _12776;\n    result = fa_pv_debug(param_32);\n    bool _12782 = fa_mesh_fs_params[7].w > 0.0;\n    bool _12789;\n    if (!_12782)\n    {\n        _12789 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _12789 = _12782;\n    }\n    if (_12789)\n    {\n        bool _12805;\n        if (_12592)\n        {\n            _12805 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _12805 = _12592;\n        }\n        vec4 _12806;\n        if (_12805)\n        {\n            _12806 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _12806 = fa_mesh_fs_params[0];\n        }\n        vec3 _12816 = fa_world_pos - _12806.xyz;\n        float _12822 = dot(_12816, fa_mesh_fs_params[9].xyz);\n        bool _12826 = fa_mesh_fs_params[9].w > 0.5;\n        float _12827;\n        if (_12826)\n        {\n            _12827 = _12822;\n        }\n        else\n        {\n            _12827 = length(_12816);\n        }\n        float _12839 = _12827 - fa_mesh_fs_params[8].x;\n        if (_12839 > 0.0)\n        {\n            float _12848 = fa_mesh_fs_params[7].w * _12839;\n            float tau = _12848 * _12848;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _12864;\n                if (_12826)\n                {\n                    _12864 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _12822);\n                }\n                else\n                {\n                    bool _12884;\n                    if (_12592)\n                    {\n                        _12884 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _12884 = _12592;\n                    }\n                    vec4 _12885;\n                    if (_12884)\n                    {\n                        _12885 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _12885 = fa_mesh_fs_params[0];\n                    }\n                    _12864 = _12885.y;\n                }\n                float _12904 = mix(_12864, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _12827, 0.0, 1.0));\n                float _12908 = fa_world_pos.y - _12904;\n                float _12913 = _12904 - fa_mesh_fs_params[8].z;\n                float _12918 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _12921 = _12913 <= 0.0;\n                bool _12922 = !_12921;\n                bool _12928;\n                if (_12922)\n                {\n                    _12928 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12928 = _12921;\n                }\n                float _12929;\n                if (_12928)\n                {\n                    _12929 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _12929 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _12913, 80.0));\n                }\n                bool _12956;\n                if (_12922)\n                {\n                    _12956 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12956 = _12921;\n                }\n                float _12957;\n                if (_12956)\n                {\n                    _12957 = fa_mesh_fs_params[8].y * _12913;\n                }\n                else\n                {\n                    _12957 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12913, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _12982 = _12918 <= 0.0;\n                bool _12989;\n                if (!_12982)\n                {\n                    _12989 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12989 = _12982;\n                }\n                float _12990;\n                if (_12989)\n                {\n                    _12990 = fa_mesh_fs_params[8].y * _12918;\n                }\n                else\n                {\n                    _12990 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12918, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _13017;\n                if (abs(_12908) < 0.001000000047497451305389404296875)\n                {\n                    _13017 = _12929;\n                }\n                else\n                {\n                    _13017 = (_12990 - _12957) / _12908;\n                }\n                tau += (_12839 * max(_13017, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_12827 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_33 = result;\n        vec3 _13087 = fa_retro_depth(param_33);\n        result = _13087;\n    }\n    fa_frag_color = vec4(result, _13140);\n}\n\n",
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
            "inst_name": "_784",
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
            "inst_name": "_2459",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_784",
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
            "inst_name": "_2459",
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
            "inst_name": "_784",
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
            "inst_name": "_2459",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_784",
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
            "inst_name": "_2459",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _659;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _659 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _659 = uv;\n    }\n    return _659;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _200;\n    if (info.x < 0.0)\n    {\n        _200 = (-1.0) - info.x;\n    }\n    else\n    {\n        _200 = info.x;\n    }\n    int _212 = int(_200);\n    int param = _212 + (level >> 1);\n    vec4 _219 = fa_vt_texel(param);\n    vec2 _224;\n    if ((level & 1) == 0)\n    {\n        _224 = _219.xy;\n    }\n    else\n    {\n        _224 = _219.zw;\n    }\n    vec2 _243 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _246 = fract(uv);\n    vec2 _261 = min(floor((_246 * _243) * vec2(0.0078125)), ceil(_243 * vec2(0.0078125)) - vec2(1.0));\n    int _277 = (int(_224.x) + (int(_261.y) * int(_224.y))) + int(_261.x);\n    int param_1 = (_212 + 8) + (_277 >> 2);\n    vec4 _286 = fa_vt_texel(param_1);\n    int _290 = _277 & 3;\n    float _294;\n    if (_290 == 0)\n    {\n        _294 = _286.x;\n    }\n    else\n    {\n        float _302;\n        if (_290 == 1)\n        {\n            _302 = _286.y;\n        }\n        else\n        {\n            float _310;\n            if (_290 == 2)\n            {\n                _310 = _286.z;\n            }\n            else\n            {\n                _310 = _286.w;\n            }\n            _302 = _310;\n        }\n        _294 = _302;\n    }\n    float _324 = max(_294 - 1.0, 0.0);\n    float _329 = floor(_324 * 0.000244140625);\n    float _334 = _324 - (_329 * 4096.0);\n    float _339 = floor(_334 * 0.015625);\n    vec2 _355 = max(floor(info.yz * exp2(-_329)), vec2(1.0));\n    return vec4((((vec2(_334 - (_339 * 64.0), _339) * 136.0) + vec2(4.0)) + clamp((_246 * _355) - (min(floor(_261 * exp2(float(level) - _329)), ceil(_355 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _355 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _412 = dx * info.yz;\n    vec2 _417 = dy * info.yz;\n    float _421 = dot(_412, _412);\n    float _425 = dot(_417, _417);\n    float _447 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _458 = clamp((0.5 * log2(max(max(min(_421, _425), max(_421, _425) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _447);\n    float _461 = floor(_458);\n    weight = _458 - _461;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_461);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_461 + 1.0, _447));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _488 = dx * tap.zw;\n    vec2 _493 = dy * tap.zw;\n    float _501 = max(length(_488), length(_493)) * side;\n    float _505;\n    if (_501 > 4.0)\n    {\n        _505 = 4.0 / _501;\n    }\n    else\n    {\n        _505 = 1.0;\n    }\n    return vec4(_488 * _505, _493 * _505);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _547 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _553 = min(_547, vec2(128.0) - _547);\n    vec3 _568 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _578 = bvec3(min(_553.x, _553.y) < 2.0);\n    return vec4(vec3(_578.x ? vec3(0.0).x : _568.x, _578.y ? vec3(0.0).y : _568.y, _578.z ? vec3(0.0).z : _568.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _635 = fa_linear_to_srgb(param);\n        c = _635;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _643 = fa_srgb_to_linear(param_1);\n            c = _643;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _108;\n    if (i.front_facing)\n    {\n        _108 = i.world_normal;\n    }\n    else\n    {\n        _108 = -i.world_normal;\n    }\n    vec3 _132 = normalize(i.world_tangent.xyz - (_108 * dot(_108, i.world_tangent.xyz)));\n    vec3 _160 = normalize(((_132 * m.x) + ((cross(_108, _132) * i.world_tangent.w) * m.y)) + (_108 * m.z));\n    vec3 _163;\n    if (i.front_facing)\n    {\n        _163 = _160;\n    }\n    else\n    {\n        _163 = -_160;\n    }\n    return _163;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _686 = dFdx(i.uv);\n    vec2 _690 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _686;\n        vec2 param_3 = _690;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _686;\n        vec2 param_9 = _690;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _732 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _686;\n        vec2 param_13 = _690;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _743 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _732.xy, _732.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _743.xy, _743.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _802 = fa_tex_fix(param_21, param_22);\n    vec4 _1959 = base_t;\n    _1959.x = _802.x;\n    _1959.y = _802.y;\n    _1959.z = _802.z;\n    base_t = _1959;\n    vec4 _817 = (_1959 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1891 = i.world_normal;\n    vec2 _1914 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _839 = dFdx(i.uv);\n        vec2 _843 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _839;\n            vec2 param_26 = _843;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _839;\n            vec2 param_32 = _843;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _882 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _839;\n            vec2 param_36 = _843;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _893 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _882.xy, _882.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _893.xy, _893.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _952 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_952 * 2.0) - vec3(1.0);\n        bool _959 = fa_mesh_fs_params[58].w > 0.5;\n        bool _966;\n        if (_959)\n        {\n            _966 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _966 = _959;\n        }\n        if (_966)\n        {\n            _1914 = m.xy;\n        }\n        else\n        {\n            vec3 _975 = m;\n            vec2 _977 = _975.xy * fa_mesh_fs_params[6].x;\n            vec3 _1968 = _975;\n            _1968.x = _977.x;\n            _1968.y = _977.y;\n            m = _1968;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1968;\n            _1891 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _991 = dFdx(i.uv);\n    vec2 _995 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _991;\n        vec2 param_51 = _995;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _991;\n        vec2 param_57 = _995;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1034 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _991;\n        vec2 param_61 = _995;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1045 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1034.xy, _1034.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1045.xy, _1045.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1103 = fa_tex_fix(param_69, param_70);\n    vec4 _1972 = mrt;\n    _1972.x = _1103.x;\n    _1972.y = _1103.y;\n    _1972.z = _1103.z;\n    mrt = _1972;\n    vec2 _1129 = dFdx(i.uv);\n    vec2 _1133 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1129;\n        vec2 param_74 = _1133;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1129;\n        vec2 param_80 = _1133;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1172 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1129;\n        vec2 param_84 = _1133;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1183 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1172.xy, _1172.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1183.xy, _1183.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1243 = fa_tex_fix(param_92, param_93);\n    vec2 _1255 = dFdx(i.uv);\n    vec2 _1259 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1255;\n        vec2 param_97 = _1259;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1255;\n        vec2 param_103 = _1259;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1298 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1255;\n        vec2 param_107 = _1259;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1309 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1298.xy, _1298.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1309.xy, _1309.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1379 = fa_tex_fix(param_115, param_116);\n    float _1896 = fa_mesh_fs_params[20].x;\n    float _1897 = fa_mesh_fs_params[20].y;\n    float _1900 = fa_mesh_fs_params[20].z;\n    float _1899 = fa_mesh_fs_params[21].w;\n    float _1902 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1896 *= _1243.y;\n            _1897 *= _1243.z;\n            _1899 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1900 *= mrt.x;\n            _1902 *= mrt.w;\n        }\n    }\n    return Surface(_817.xyz, _817.w, _1891, clamp(fa_mesh_fs_params[5].x * _1103.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1103.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1243.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1379), _1896, _1897, fa_mesh_fs_params[21].xyz, _1899, _1900, fa_mesh_fs_params[20].w, _1902, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1914);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1762 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1762 = -_1762;\n    }\n    vec2 param = fa_uv;\n    vec2 _1547 = fa_retro_uv(param);\n    bool _1555 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1563;\n    if (_1555)\n    {\n        _1563 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1563 = _1555;\n    }\n    vec4 _1564;\n    if (_1563)\n    {\n        _1564 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1564 = fa_mesh_fs_params[0];\n    }\n    vec3 _1577 = normalize(_1564.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1762, fa_world_tangent, _1547, fa_vertex_color, _1577, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1762, fa_world_tangent, _1547, fa_vertex_color, _1577, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1592 = normalize(param_3.normal);\n    vec3 _1607 = normalize(vec3(dot(fa_pre_r0, _1592), dot(fa_pre_r1, _1592), dot(fa_pre_r2, _1592)));\n    float _1619 = _1607.z;\n    vec2 e = _1607.xy / vec2((abs(_1607.x) + abs(_1607.y)) + abs(_1619));\n    if (_1619 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1662 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1669;\n    if (_1662)\n    {\n        _1669 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1669 = _1662;\n    }\n    if (_1669)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
