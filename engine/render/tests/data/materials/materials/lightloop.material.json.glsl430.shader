{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "06415c42ace7a45d29bb830e7dc4e9945580f0b30697ea73dff5c6ec4e43ca93",
  "slang": "glsl430",
  "params": [
    "dark",
    "skyAmount"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6222[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[2];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 10) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_water_see;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8123;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _8123 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8123 = uv;\n    }\n    return _8123;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1694 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1701;\n    if (!_1694)\n    {\n        _1701 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1701 = _1694;\n    }\n    bool _1709;\n    if (!_1701)\n    {\n        _1709 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1709 = _1701;\n    }\n    bool _1716;\n    if (!_1709)\n    {\n        _1716 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1716 = _1709;\n    }\n    bool _1723;\n    if (!_1716)\n    {\n        _1723 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1723 = _1716;\n    }\n    if (_1723)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1733 = vec4(world_pos, 1.0);\n    float _1739 = dot(fa_mesh_fs_params[16], _1733);\n    if (!(_1739 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1761 = vec2(dot(fa_mesh_fs_params[14], _1733), dot(fa_mesh_fs_params[15], _1733)) / vec2(_1739);\n    int _1765 = int(fa_mesh_fs_params[18].x);\n    int _1769 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1769) + clamp(int(floor(((_1761.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1769 - 1)) * _1765)) + clamp(int(floor(((_1761.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1765 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1845 = fa_cluster_texel(param);\n    return ivec2(int(_1845.x), int(_1845.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7253 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7256 = fwidth(_7253);\n    bool _7259 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7266;\n    if (!_7259)\n    {\n        _7266 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7266 = _7259;\n    }\n    if (_7266)\n    {\n        fa_rt_slope = min(1.5 * _7256, 0.100000001490116119384765625 * _7253);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7281 = fa_cluster_lookup(param);\n    fa_cl_slot = _7281.x;\n    fa_cl_local = _7281.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _7692;\n    if (info.x < 0.0)\n    {\n        _7692 = (-1.0) - info.x;\n    }\n    else\n    {\n        _7692 = info.x;\n    }\n    int _7703 = int(_7692);\n    int param = _7703 + (level >> 1);\n    vec4 _7710 = fa_vt_texel(param);\n    vec2 _7715;\n    if ((level & 1) == 0)\n    {\n        _7715 = _7710.xy;\n    }\n    else\n    {\n        _7715 = _7710.zw;\n    }\n    vec2 _7734 = vec2(max((ivec2(info.yz + vec2(0.5)) >> ivec2(level)), ivec2(1)));\n    vec2 _7737 = fract(uv);\n    vec2 _7751 = min(floor((_7737 * _7734) * vec2(0.0078125)), ceil(_7734 * vec2(0.0078125)) - vec2(1.0));\n    int _7767 = (int(_7715.x) + (int(_7751.y) * int(_7715.y))) + int(_7751.x);\n    int param_1 = (_7703 + 8) + (_7767 >> 2);\n    vec4 _7775 = fa_vt_texel(param_1);\n    int _7778 = _7767 & 3;\n    float _7782;\n    if (_7778 == 0)\n    {\n        _7782 = _7775.x;\n    }\n    else\n    {\n        float _7790;\n        if (_7778 == 1)\n        {\n            _7790 = _7775.y;\n        }\n        else\n        {\n            float _7798;\n            if (_7778 == 2)\n            {\n                _7798 = _7775.z;\n            }\n            else\n            {\n                _7798 = _7775.w;\n            }\n            _7790 = _7798;\n        }\n        _7782 = _7790;\n    }\n    float _7812 = max(_7782 - 1.0, 0.0);\n    float _7817 = floor(_7812 * 0.000244140625);\n    float _7822 = _7812 - (_7817 * 4096.0);\n    float _7826 = floor(_7822 * 0.015625);\n    int _7836 = int(_7817);\n    vec2 _7847 = vec2(max((ivec2(info.yz + vec2(0.5)) >> ivec2(_7836)), ivec2(1)));\n    return vec4((((vec2(_7822 - (_7826 * 64.0), _7826) * 136.0) + vec2(4.0)) + clamp((_7737 * _7847) - (min(vec2(ivec2(_7751 + vec2(0.5)) >> ivec2(max((_7836 - level), 0))), ceil(_7847 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _7847 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _7903 = dx * info.yz;\n    vec2 _7908 = dy * info.yz;\n    float _7912 = dot(_7903, _7903);\n    float _7916 = dot(_7908, _7908);\n    float _7937 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _7946 = clamp((0.5 * log2(max(max(min(_7912, _7916), max(_7912, _7916) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _7937);\n    float _7949 = floor(_7946);\n    weight = _7946 - _7949;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_7949);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_7949 + 1.0, _7937));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _7976 = dx * tap.zw;\n    vec2 _7981 = dy * tap.zw;\n    float _7989 = max(length(_7976), length(_7981)) * side;\n    float _7993;\n    if (_7989 > 4.0)\n    {\n        _7993 = 4.0 / _7989;\n    }\n    else\n    {\n        _7993 = 1.0;\n    }\n    return vec4(_7976 * _7993, _7981 * _7993);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _8035 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _8041 = min(_8035, vec2(128.0) - _8035);\n    vec3 _8054 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _8062 = bvec3(min(_8041.x, _8041.y) < 2.0);\n    return vec4(vec3(_8062.x ? vec3(0.0).x : _8054.x, _8062.y ? vec3(0.0).y : _8054.y, _8062.z ? vec3(0.0).z : _8054.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8107 = fa_linear_to_srgb(param);\n        c = _8107;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8115 = fa_srgb_to_linear(param_1);\n            c = _8115;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _561;\n    if (i.front_facing)\n    {\n        _561 = i.world_normal;\n    }\n    else\n    {\n        _561 = -i.world_normal;\n    }\n    vec3 _585 = normalize(i.world_tangent.xyz - (_561 * dot(_561, i.world_tangent.xyz)));\n    vec3 _613 = normalize(((_585 * m.x) + ((cross(_561, _585) * i.world_tangent.w) * m.y)) + (_561 * m.z));\n    vec3 _616;\n    if (i.front_facing)\n    {\n        _616 = _613;\n    }\n    else\n    {\n        _616 = -_613;\n    }\n    return _616;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _8252 = dFdx(i.uv);\n    vec2 _8256 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _8252;\n        vec2 param_3 = _8256;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _8252;\n        vec2 param_9 = _8256;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _8296 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _8252;\n        vec2 param_13 = _8256;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _8307 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _8296.xy, _8296.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _8307.xy, _8307.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _8366 = fa_tex_fix(param_21, param_22);\n    vec4 _12984 = base_t;\n    _12984.x = _8366.x;\n    _12984.y = _8366.y;\n    _12984.z = _8366.z;\n    base_t = _12984;\n    vec4 _8380 = (_12984 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _12675 = i.world_normal;\n    vec2 _12698 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _8400 = dFdx(i.uv);\n        vec2 _8404 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _8400;\n            vec2 param_26 = _8404;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _8400;\n            vec2 param_32 = _8404;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _8443 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _8400;\n            vec2 param_36 = _8404;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _8454 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _8443.xy, _8443.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _8454.xy, _8454.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _8513 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_8513 * 2.0) - vec3(1.0);\n        bool _8520 = fa_mesh_fs_params[58].w > 0.5;\n        bool _8527;\n        if (_8520)\n        {\n            _8527 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _8527 = _8520;\n        }\n        if (_8527)\n        {\n            _12698 = m.xy;\n        }\n        else\n        {\n            vec3 _8536 = m;\n            vec2 _8538 = _8536.xy * fa_mesh_fs_params[6].x;\n            vec3 _12993 = _8536;\n            _12993.x = _8538.x;\n            _12993.y = _8538.y;\n            m = _12993;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _12993;\n            _12675 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _8552 = dFdx(i.uv);\n    vec2 _8556 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _8552;\n        vec2 param_51 = _8556;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _8552;\n        vec2 param_57 = _8556;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _8595 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _8552;\n        vec2 param_61 = _8556;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _8606 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _8595.xy, _8595.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _8606.xy, _8606.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _8664 = fa_tex_fix(param_69, param_70);\n    vec4 _12997 = mrt;\n    _12997.x = _8664.x;\n    _12997.y = _8664.y;\n    _12997.z = _8664.z;\n    mrt = _12997;\n    vec2 _8688 = dFdx(i.uv);\n    vec2 _8692 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _8688;\n        vec2 param_74 = _8692;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _8688;\n        vec2 param_80 = _8692;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _8731 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _8688;\n        vec2 param_84 = _8692;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _8742 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _8731.xy, _8731.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _8742.xy, _8742.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _8801 = fa_tex_fix(param_92, param_93);\n    vec2 _8813 = dFdx(i.uv);\n    vec2 _8817 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _8813;\n        vec2 param_97 = _8817;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _8813;\n        vec2 param_103 = _8817;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _8856 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _8813;\n        vec2 param_107 = _8817;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _8867 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _8856.xy, _8856.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _8867.xy, _8867.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _8937 = fa_tex_fix(param_115, param_116);\n    float _12680 = fa_mesh_fs_params[20].x;\n    float _12681 = fa_mesh_fs_params[20].y;\n    float _12684 = fa_mesh_fs_params[20].z;\n    float _12683 = fa_mesh_fs_params[21].w;\n    float _12686 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _12680 *= _8801.y;\n            _12681 *= _8801.z;\n            _12683 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _12684 *= mrt.x;\n            _12686 *= mrt.w;\n        }\n    }\n    return Surface(_8380.xyz, _8380.w, _12675, clamp(fa_mesh_fs_params[5].x * _8664.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8664.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8801.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8937), _12680, _12681, fa_mesh_fs_params[21].xyz, _12683, _12684, fa_mesh_fs_params[20].w, _12686, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _12698);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    vec4 _11024 = fa_light_texel(param);\n    vec2 _11029;\n    if ((level & 1) == 0)\n    {\n        _11029 = _11024.xy;\n    }\n    else\n    {\n        _11029 = _11024.zw;\n    }\n    vec2 _11048 = vec2(max((ivec2(g0.yz + vec2(0.5)) >> ivec2(level)), ivec2(1)));\n    vec2 _11062 = min(floor((uv * _11048) * vec2(0.0078125)), ceil(_11048 * vec2(0.0078125)) - vec2(1.0));\n    int _11078 = (int(_11029.x) + (int(_11062.y) * int(_11029.y))) + int(_11062.x);\n    int param_1 = (base_levels + 8) + (_11078 >> 2);\n    vec4 _11086 = fa_light_texel(param_1);\n    int _11089 = _11078 & 3;\n    float _11093;\n    if (_11089 == 0)\n    {\n        _11093 = _11086.x;\n    }\n    else\n    {\n        float _11101;\n        if (_11089 == 1)\n        {\n            _11101 = _11086.y;\n        }\n        else\n        {\n            float _11109;\n            if (_11089 == 2)\n            {\n                _11109 = _11086.z;\n            }\n            else\n            {\n                _11109 = _11086.w;\n            }\n            _11101 = _11109;\n        }\n        _11093 = _11101;\n    }\n    float _11123 = max(_11093 - 1.0, 0.0);\n    float _11127 = floor(_11123 * 0.000244140625);\n    float _11132 = _11123 - (_11127 * 4096.0);\n    float _11136 = floor(_11132 * 0.015625);\n    int _11146 = int(_11127);\n    vec2 _11157 = vec2(max((ivec2(g0.yz + vec2(0.5)) >> ivec2(_11146)), ivec2(1)));\n    return vec4(((vec2(_11132 - (_11136 * 64.0), _11136) * 136.0) + vec2(4.0)) + clamp((uv * _11157) - (min(vec2(ivec2(_11062 + vec2(0.5)) >> ivec2(max((_11146 - level), 0))), ceil(_11157 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.0), vec2(131.0)), _11157);\n}\n\nvoid fa_ground_blend(vec3 world, inout Surface s)\n{\n    int _11207 = int(fa_mesh_fs_params[56].w + 0.5);\n    int param = _11207 - 1;\n    vec4 _11212 = fa_light_texel(param);\n    int param_1 = _11207;\n    vec4 _11217 = fa_light_texel(param_1);\n    int param_2 = _11207 + 1;\n    vec4 _11222 = fa_light_texel(param_2);\n    int param_3 = _11207 + 2;\n    vec4 _11227 = fa_light_texel(param_3);\n    int param_4 = _11207 + 3;\n    vec4 _11232 = fa_light_texel(param_4);\n    int param_5 = _11207 + 4;\n    vec4 _11237 = fa_light_texel(param_5);\n    vec4 _11243 = vec4(world, 1.0);\n    float _11250 = dot(_11217, _11243);\n    vec3 _11257 = dFdx(world);\n    vec3 _11260 = dFdy(world);\n    vec2 _11265 = _11232.xy;\n    vec2 _11268 = (vec3(dot(_11212, _11243), _11250, dot(_11222, _11243)).xz * _11265) + vec2(0.5);\n    bool _11272 = any(lessThan(_11268, vec2(0.0)));\n    bool _11279;\n    if (!_11272)\n    {\n        _11279 = any(greaterThan(_11268, vec2(1.0)));\n    }\n    else\n    {\n        _11279 = _11272;\n    }\n    if (_11279)\n    {\n        return;\n    }\n    vec3 _11285 = _11212.xyz;\n    vec3 _11289 = _11222.xyz;\n    vec2 _11297 = _11227.yz;\n    vec2 _11298 = (vec2(dot(_11285, _11257), dot(_11289, _11257)) * _11265) * _11297;\n    vec2 _11314 = (vec2(dot(_11285, _11260), dot(_11289, _11260)) * _11265) * _11297;\n    float _11318 = dot(_11298, _11298);\n    float _11322 = dot(_11314, _11314);\n    vec4 param_6 = _11227;\n    int param_7 = int(_11227.x + 0.5);\n    vec2 param_8 = _11268;\n    int param_9 = int(clamp((0.5 * log2(max(max(min(_11318, _11322), max(_11318, _11322) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _11232.z - 1.0));\n    vec4 _11355 = fa_ground_page(param_6, param_7, param_8, param_9);\n    vec2 _11360 = _11355.xy - vec2(0.5);\n    vec2 _11363 = floor(_11360);\n    ivec2 _11364 = ivec2(_11363);\n    vec2 _11375 = _11360 - _11363;\n    vec4 _11382 = texelFetch(fa_emissive_tex_fa_smp, _11364, 0);\n    vec4 _11390 = texelFetch(fa_emissive_tex_fa_smp, _11364 + ivec2(1, 0), 0);\n    vec4 _11398 = texelFetch(fa_emissive_tex_fa_smp, _11364 + ivec2(0, 1), 0);\n    vec4 _11406 = texelFetch(fa_emissive_tex_fa_smp, _11364 + ivec2(1), 0);\n    ivec2 _11413 = _11364 + ivec2(int(_11227.w + 0.5), 0);\n    vec4 _11415 = texelFetch(fa_emissive_tex_fa_smp, _11413, 0);\n    vec4 _11425 = texelFetch(fa_emissive_tex_fa_smp, _11413 + ivec2(1, 0), 0);\n    vec4 _11435 = texelFetch(fa_emissive_tex_fa_smp, _11413 + ivec2(0, 1), 0);\n    vec4 _11445 = texelFetch(fa_emissive_tex_fa_smp, _11413 + ivec2(1), 0);\n    float _11456 = ((_11382.w * 65280.0) + (_11415.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11465 = ((_11390.w * 65280.0) + (_11425.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11474 = ((_11398.w * 65280.0) + (_11435.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11483 = ((_11406.w * 65280.0) + (_11445.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _11490 = _11375.x;\n    float _11498 = _11375.y;\n    float _11501 = _11237.y;\n    float _11516 = 1.0 - smoothstep(0.0, fa_mesh_fs_params[60].w, (_11250 - (_11237.x + (mix(mix(_11456, _11465, _11490), mix(_11474, _11483, _11490), _11498) * _11501))) * _11237.z);\n    if (_11516 <= 0.0)\n    {\n        return;\n    }\n    vec4 _11527 = vec4(_11490);\n    vec4 _11537 = vec4(_11498);\n    vec4 _11538 = mix(mix(_11382, _11390, _11527), mix(_11398, _11406, _11527), _11537);\n    vec4 _11555 = mix(mix(_11415, _11425, _11527), mix(_11435, _11445, _11527), _11537);\n    vec2 _11565 = vec2(1.0) / max(_11265 * _11355.zw, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _11603 = (_11555.xy * 2.0) - vec2(1.0);\n    vec3 _11623 = (normalize(vec3(-((mix(_11465 - _11456, _11483 - _11474, _11498) * _11501) / _11565.x), 1.0, -((mix(_11474 - _11456, _11483 - _11465, _11490) * _11501) / _11565.y))) * sqrt(max(1.0 - dot(_11603, _11603), 0.0))) + vec3(_11603.x, 0.0, _11603.y);\n    vec3 _11648;\n    if (_11232.w > 0.5)\n    {\n        vec3 param_10 = _11538.xyz;\n        float param_11 = 1.0;\n        vec3 _11655 = fa_tex_fix(param_10, param_11);\n        _11648 = _11655;\n    }\n    else\n    {\n        _11648 = _11538.xyz;\n    }\n    vec3 _11661 = vec3(_11516);\n    s.albedo = mix(s.albedo, _11648, _11661);\n    s.normal = normalize(mix(s.normal, normalize(((_11285 * _11623.x) + (_11217.xyz * _11623.y)) + (_11289 * _11623.z)), _11661));\n    s.roughness = mix(s.roughness, _11555.z, _11516);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1925 = rect.zw - rect.xy;\n    vec2 _1929 = _1925 * atlas;\n    vec2 _1933 = ddx * _1929;\n    vec2 _1937 = ddy * _1929;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1925), clamp(0.5 * log2(max(max(dot(_1933, _1933), dot(_1937, _1937)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1970 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1977;\n    if (!_1970)\n    {\n        _1977 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1977 = _1970;\n    }\n    if (_1977)\n    {\n        return;\n    }\n    vec3 _1983 = dFdx(world_pos);\n    vec3 _1986 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1990 = fa_cluster_texel(param);\n    int _1994 = int(_1990.w);\n    if (_1994 < 1)\n    {\n        return;\n    }\n    int _2004 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2004;\n    vec4 _2008 = fa_light_texel(param_1);\n    vec2 _2011 = _2008.yz;\n    int _2015 = int(_2008.w);\n    int param_2 = _2004 + 1;\n    vec4 _2020 = fa_light_texel(param_2);\n    float _2021 = _2020.x;\n    int _2027 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2031 = int(_1990.z);\n    vec3 _2296;\n    for (int k = 0; k < _1994; k++)\n    {\n        int _2044 = _2031 + k;\n        int param_3 = _2015 + (_2044 >> 2);\n        int _2061 = (_2004 + 2) + (int(fa_light_texel(param_3)[_2044 & 3]) * 7);\n        int param_4 = _2061 + 6;\n        vec4 _2066 = fa_light_texel(param_4);\n        if (((int(_2066.w + 0.5) >> _2027) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2061;\n        vec4 _2081 = fa_light_texel(param_5);\n        int param_6 = _2061 + 1;\n        vec4 _2086 = fa_light_texel(param_6);\n        int param_7 = _2061 + 2;\n        vec4 _2091 = fa_light_texel(param_7);\n        vec3 _2094 = _2081.xyz;\n        float _2099 = dot(_2094, world_pos) + _2081.w;\n        vec3 _2101 = _2086.xyz;\n        float _2106 = dot(_2101, world_pos) + _2086.w;\n        vec3 _2108 = _2091.xyz;\n        float _2113 = dot(_2108, world_pos) + _2091.w;\n        bool _2118 = abs(_2099) > 0.5;\n        bool _2126;\n        if (!_2118)\n        {\n            _2126 = abs(_2106) > 0.5;\n        }\n        else\n        {\n            _2126 = _2118;\n        }\n        bool _2134;\n        if (!_2126)\n        {\n            _2134 = abs(_2113) > 0.5;\n        }\n        else\n        {\n            _2134 = _2126;\n        }\n        if (_2134)\n        {\n            continue;\n        }\n        float _2149 = clamp(dot(geo_normal, normalize(_2108)) * _2066.z, 0.0, 1.0);\n        if (_2149 <= 0.0)\n        {\n            continue;\n        }\n        float _2169 = (clamp((0.5 - abs(_2113)) * 10.0, 0.0, 1.0) * _2149) * _2066.x;\n        vec2 _2177 = vec2(_2099 + 0.5, 0.5 - _2106);\n        vec2 _2187 = vec2(dot(_2094, _1983), dot(_2101, _1983));\n        vec2 _2197 = vec2(dot(_2094, _1986), dot(_2101, _1986));\n        int param_8 = _2061 + 5;\n        vec4 _2202 = fa_light_texel(param_8);\n        int param_9 = _2061 + 3;\n        vec4 _2207 = fa_light_texel(param_9);\n        int param_10 = _2061 + 4;\n        vec4 _2212 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2202.xyz;\n        bool _2222 = _2207.z > _2207.x;\n        if (_2222)\n        {\n            vec4 param_11 = _2207;\n            vec2 param_12 = _2177;\n            vec2 param_13 = _2011;\n            vec2 param_14 = _2187;\n            vec2 param_15 = _2197;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2021 > 0.5) && (_2021 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2248 = fa_dc_to_linear(param_16);\n                vec4 _12776 = tx;\n                _12776.x = _2248.x;\n                _12776.y = _2248.y;\n                _12776.z = _2248.z;\n                tx = _12776;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2169 * tex_a) * _2202.w, 0.0, 1.0)));\n        if (_2212.z > _2212.x)\n        {\n            vec4 param_17 = _2212;\n            vec2 param_18 = _2177;\n            vec2 param_19 = _2011;\n            vec2 param_20 = _2187;\n            vec2 param_21 = _2197;\n            vec4 _2292 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2021 > 1.5)\n            {\n                vec3 param_22 = _2292.xyz;\n                vec3 _2302 = fa_dc_to_srgb(param_22);\n                _2296 = _2302;\n            }\n            else\n            {\n                _2296 = _2292.xyz;\n            }\n            vec3 _2311 = (_2296 * 2.0) - vec3(1.0);\n            vec2 _2316 = _2311.xy * _2066.y;\n            vec3 _2338 = (normalize(_2094) * _2316.x) + (normalize(_2101) * _2316.y);\n            vec3 _2341 = normalize(normal);\n            normal = normalize(mix(_2341, normalize((_2341 * max(_2311.z, 0.0500000007450580596923828125)) + (_2338 - (_2341 * dot(_2341, _2338)))), vec3(clamp(_2169 * (_2222 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _9268 = ix < org.x;\n    bool _9277;\n    if (!_9268)\n    {\n        _9277 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9277 = _9268;\n    }\n    bool _9285;\n    if (!_9277)\n    {\n        _9285 = iz < org.y;\n    }\n    else\n    {\n        _9285 = _9277;\n    }\n    bool _9294;\n    if (!_9285)\n    {\n        _9294 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9294 = _9285;\n    }\n    if (_9294)\n    {\n        return 0.0;\n    }\n    int _9304 = ((ix & 31) * 32) + (iz & 31);\n    int _9309 = base + (_9304 >> 2);\n    vec4 _9320 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9309 & 1023, _9309 >> 10), 0);\n    int _9323 = _9304 & 3;\n    float _9327;\n    if (_9323 == 0)\n    {\n        _9327 = _9320.x;\n    }\n    else\n    {\n        float _9335;\n        if (_9323 == 1)\n        {\n            _9335 = _9320.y;\n        }\n        else\n        {\n            float _9343;\n            if (_9323 == 2)\n            {\n                _9343 = _9320.z;\n            }\n            else\n            {\n                _9343 = _9320.w;\n            }\n            _9335 = _9343;\n        }\n        _9327 = _9335;\n    }\n    return float(y < (_9327 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9373 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9378 = _9373.xz - vec2(0.5);\n    vec2 _9381 = floor(_9378);\n    vec2 _9385 = _9378 - _9381;\n    int _9389 = int(_9381.x);\n    int _9393 = int(_9381.y);\n    int _9397 = int(fa_mesh_fs_params[68].x);\n    ivec2 _9405 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _9389;\n    int param_1 = _9393;\n    float _9413 = _9373.y;\n    float param_2 = _9413;\n    int param_3 = _9397;\n    ivec2 param_4 = _9405;\n    int _9421 = _9389 + 1;\n    int param_5 = _9421;\n    int param_6 = _9393;\n    float param_7 = _9413;\n    int param_8 = _9397;\n    ivec2 param_9 = _9405;\n    int _9435 = _9393 + 1;\n    int param_10 = _9389;\n    int param_11 = _9435;\n    float param_12 = _9413;\n    int param_13 = _9397;\n    ivec2 param_14 = _9405;\n    int param_15 = _9421;\n    int param_16 = _9435;\n    float param_17 = _9413;\n    int param_18 = _9397;\n    ivec2 param_19 = _9405;\n    float _9465 = _9385.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9465), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9465), _9385.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _9055 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _9065 = _9055 + vec3(dot(_9055, _9055.yzx + vec3(33.3300018310546875)));\n    return fract((_9065.x + _9065.y) * _9065.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _9079 = floor(p);\n    vec2 _9082 = fract(p);\n    vec2 _9090 = (_9082 * _9082) * (vec2(3.0) - (_9082 * 2.0));\n    vec2 _9095 = mod(_9079, vec2(period));\n    vec2 _9102 = mod(_9079 + vec2(1.0), vec2(period));\n    vec2 param = _9095;\n    vec2 param_1 = vec2(_9102.x, _9095.y);\n    float _9114 = _9090.x;\n    vec2 param_2 = vec2(_9095.x, _9102.y);\n    vec2 param_3 = _9102;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9114), mix(fa_hash21(param_2), fa_hash21(param_3), _9114), _9090.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _9157 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9157 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _9165 = xz * 3.0;\n    vec2 _9171 = mod(floor(_9165), vec2(3840.0));\n    vec2 param = _9171 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _9189 = fract(_9165) - vec2(0.5);\n    vec2 param_1 = _9171 + vec2(3.0);\n    vec2 param_2 = _9171 + vec2(29.0);\n    vec2 _9207 = _9189 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _9171 + vec2(17.0);\n    float _9219 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _9222 = length(_9207);\n    float _9227 = _9222 - (_9219 * 0.3499999940395355224609375);\n    return (_9207 / vec2(max(_9222, 9.9999997473787516355514526367188e-05))) * ((sin(_9227 * 70.0) * (((1.0 - _9219) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9227)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_9189.x), abs(_9189.y))))) * _9157);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9481 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _9481;\n    float _9485 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _9485;\n    float _9489 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _9489;\n    if (((_9481 <= 0.0) && (_9485 <= 0.0)) && (_9489 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9507 = 1.0 - fa_shelter(param);\n    float _9509 = wet;\n    float _9510 = _9509 * _9507;\n    wet = _9510;\n    float _9512 = snow;\n    float _9513 = _9512 * _9507;\n    snow = _9513;\n    float _9515 = pud;\n    float _9516 = _9515 * _9507;\n    pud = _9516;\n    if (((_9510 <= 0.0) && (_9513 <= 0.0)) && (_9516 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9531 = s.normal;\n    float _9535 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9531).y);\n    float _9538 = s.metallic;\n    float _9540 = 1.0 - clamp(_9538, 0.0, 1.0);\n    float _9544 = 1.0 - _9535;\n    float _9545 = wet * _9544;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9545) * _9540));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9545);\n    float _9568 = (0.300000011920928955078125 * _9545) * _9540;\n    if (_9568 > s.clearcoat)\n    {\n        s.clearcoat = _9568;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9581;\n    if (pud > 0.0)\n    {\n        _9581 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9581 = 0.0;\n    }\n    if (_9581 > 0.0)\n    {\n        vec2 _9599 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9599 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9599 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9633 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9581) * _9544;\n        if (_9633 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9633));\n            float _9648 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_9648 > 0.0)\n            {\n                vec2 param_5 = _9599;\n                float param_6 = _9648;\n                float param_7 = fa_footprint;\n                vec2 _9660 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9660.x, 0.0, _9660.y) * _9633);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9633));\n            s.metallic *= (1.0 - _9633);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9633);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9633);\n            s.clearcoat = max(s.clearcoat, _9633);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9535 * 0.949999988079071044921875));\n    s.metallic *= _9544;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9535);\n    s.clearcoat *= _9544;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _9749 = float(3 << rootLevel);\n    float span = _9749;\n    vec3 _9755 = floor(rel / vec3(_9749));\n    bool _9758 = any(lessThan(_9755, vec3(0.0)));\n    bool _9766;\n    if (!_9758)\n    {\n        _9766 = any(greaterThanEqual(_9755, dims));\n    }\n    else\n    {\n        _9766 = _9758;\n    }\n    if (_9766)\n    {\n        return 0;\n    }\n    int _9786 = int((_9755.x + (dims.x * (_9755.y + (dims.y * _9755.z)))) + 0.5);\n    int param = base + (_9786 / 4);\n    int code = int(fa_light_texel(param)[_9786 & 3]);\n    vec3 org = _9755 * span;\n    int _9804 = rootLevel + 2;\n    for (int k = 0; (k < _9804) && (code > 0); k++)\n    {\n        float _9817 = span;\n        float _9818 = _9817 * 0.5;\n        span = _9818;\n        vec3 _9820 = org;\n        vec3 _9825 = step(_9820 + vec3(_9818), rel);\n        org = _9820 + (_9825 * _9818);\n        int _9843 = int(((_9825.x + (2.0 * _9825.y)) + (4.0 * _9825.z)) + 0.5);\n        int param_1 = (base + code) + (_9843 / 4);\n        code = int(fa_light_texel(param_1)[_9843 & 3]);\n    }\n    int _9860;\n    if (code < 0)\n    {\n        _9860 = -code;\n    }\n    else\n    {\n        _9860 = 0;\n    }\n    return _9860;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5506 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5509 = _5506.x;\n    float _5511 = _5506.z;\n    vec2 e = vec2(_5509, _5511);\n    if (_5506.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5511)) * ((_5509 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5509)) * ((_5511 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _9875 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _9883 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _9891 = fa_light_texel(param_2);\n    float _9895 = max(_9875.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9903 = (fa_world_pos - _9875.xyz) / vec3(_9895);\n    int _9910 = region + int(_9891.x + 0.5);\n    int param_3 = _9910;\n    vec3 param_4 = _9903;\n    vec3 param_5 = _9883.xyz;\n    int param_6 = int(_9883.w + 0.5);\n    int _9924 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_9924 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _9938 = _9903 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _9942 = _9910 + _9924;\n    int param_7 = _9942;\n    vec4 _9944 = fa_light_texel(param_7);\n    bool _9948 = _9944.x < 0.0;\n    int _9951;\n    if (_9948)\n    {\n        _9951 = min(int(_9944.y + 0.5), 8);\n    }\n    else\n    {\n        _9951 = 1;\n    }\n    float _9967 = 0.3257350027561187744140625 * n.y;\n    float _9971 = 0.3257350027561187744140625 * n.z;\n    float _9975 = 0.3257350027561187744140625 * n.x;\n    float _9983 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9990 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10000 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10007 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10021 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _10031 = 8 + int(_9891.w);\n    int _10043;\n    float _10200;\n    float _10213;\n    float _10227;\n    for (int i = 0; i < _9951; i++)\n    {\n        if (_9948)\n        {\n            int param_8 = (_9942 + 1) + (i / 4);\n            _10043 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _10043 = _9924;\n        }\n        vec4 brick = _9944;\n        if (_9948)\n        {\n            int param_9 = _9910 + _10043;\n            brick = fa_light_texel(param_9);\n        }\n        int _10076 = int(brick.x + 0.5);\n        int _10079 = _10076 & 15;\n        float _10083 = float(1 << _10079);\n        bool _10086 = !_9948;\n        bool _10092;\n        if (_10086)\n        {\n            _10092 = (_10076 & 16) != 0;\n        }\n        else\n        {\n            _10092 = _10086;\n        }\n        bool _10096 = (_10076 & 32) != 0;\n        vec3 spot = _9903;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_9948)\n        {\n            vec3 _10105 = spot;\n            vec3 _10114 = clamp(_10105, brick.yzw, brick.yzw + vec3(3.0 * _10083));\n            float _10121 = 1.0 - (length(_10105 - _10114) / _10083);\n            within = _10121;\n            spot = _10114;\n            if (!(_10121 > 0.0))\n            {\n                continue;\n            }\n            float _10131 = 1.0 - within;\n            pull = within / max(_10131 * _10131, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _9895 * _10083;\n            info.x = float(_10079);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _10158 = (spot - brick.yzw) / vec3(_10083);\n        vec3 _10161 = floor(_10158);\n        vec3 _10163 = clamp(_10161, vec3(0.0), vec3(2.0));\n        vec3 _10168 = clamp(_10158 - _10163, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _10031; k++)\n        {\n            float _10186 = float(k & 1);\n            float _10190 = float((k >> 1) & 1);\n            float _10194 = float((k >> 2) & 1);\n            if (_10186 > 0.5)\n            {\n                _10200 = _10168.x;\n            }\n            else\n            {\n                _10200 = 1.0 - _10168.x;\n            }\n            if (_10190 > 0.5)\n            {\n                _10213 = _10168.y;\n            }\n            else\n            {\n                _10213 = 1.0 - _10168.y;\n            }\n            if (_10194 > 0.5)\n            {\n                _10227 = _10168.z;\n            }\n            else\n            {\n                _10227 = 1.0 - _10168.z;\n            }\n            float w = (_10200 * _10213) * _10227;\n            vec3 _10241 = _10163 + vec3(_10186, _10190, _10194);\n            int _10254 = int(((_10241.x + (4.0 * _10241.y)) + (16.0 * _10241.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_9910 + _10043) + 1) + (_10254 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _10274 = int(blocks[_10254 & 3]);\n            if (_10274 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_10274 < 0))\n            {\n                continue;\n            }\n            vec2 _10302 = vec2(float(_10274 % 102) * 10.0, 1024.0 + (float(_10274 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_10096)\n            {\n                vec2 param_11 = _10302 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _10328 = ((_9938 - (brick.yzw + (_10241 * _10083))) * _9895) - moved;\n            float _10331 = length(_10328);\n            if (_10331 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _10340 = _10328 / vec3(_10331);\n                float _10347 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_10340, n)) * 0.5);\n                w *= (_10347 * _10347);\n                if (!_10092)\n                {\n                    vec3 param_12 = _10340;\n                    vec2 param_13 = (_10302 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _10368 = fa_gi_fetch(param_13);\n                    float _10375 = min(_10331 / _9891.y, 1.0);\n                    float _10378 = _10368.x;\n                    if (_10375 > _10378)\n                    {\n                        float _10391 = max(_10368.y - (_10378 * _10378), 0.0);\n                        float _10396 = _10375 - _10378;\n                        float _10405 = _10391 / max(_10391 + (_10396 * _10396), 9.9999999600419720025001879548654e-13);\n                        w *= ((_10405 * _10405) * _10405);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _10302 + vec2(0.5, 10.5);\n            vec4 _10426 = fa_gi_fetch(param_14);\n            vec2 param_15 = _10302 + vec2(1.5, 10.5);\n            vec4 _10432 = fa_gi_fetch(param_15);\n            vec2 param_16 = _10302 + vec2(2.5, 10.5);\n            vec4 _10438 = fa_gi_fetch(param_16);\n            vec2 param_17 = _10302 + vec2(3.5, 10.5);\n            vec4 _10444 = fa_gi_fetch(param_17);\n            vec2 param_18 = _10302 + vec2(4.5, 10.5);\n            vec4 _10450 = fa_gi_fetch(param_18);\n            vec2 param_19 = _10302 + vec2(5.5, 10.5);\n            vec4 _10456 = fa_gi_fetch(param_19);\n            vec2 param_20 = _10302 + vec2(6.5, 10.5);\n            here += ((((((((((_10426.xyz * 0.2820948064327239990234375) + (vec3(_10426.w, _10432.xy) * _9967)) + (vec3(_10432.zw, _10438.x) * _9971)) + (_10438.yzw * _9975)) + (_10444.xyz * _9983)) + (vec3(_10444.w, _10450.xy) * _9990)) + (vec3(_10450.zw, _10456.x) * _10000)) + (_10456.yzw * _10007)) + (fa_gi_fetch(param_20).xyz * _10021)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _10548 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_10548 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_10548 / total));\n        weights += _10548;\n        if (_10086 || (_10548 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_10161, vec3(1.0)), 2.0);\n        }\n        if (_9948 && (_10548 > strongest))\n        {\n            strongest = _10548;\n            spacing = _9895 * _10083;\n            info.x = float(_10079);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _9891.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _10622 = !moving;\n    bool _10629;\n    if (_10622)\n    {\n        _10629 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _10629 = _10622;\n    }\n    if (_10629)\n    {\n        return;\n    }\n    vec4 _10634 = slot;\n    float _10636 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _10634;\n    spacing = _10636;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _10645 = left * layer.w;\n    bool _10648 = !(left > 0.001000000047497451305389404296875);\n    bool _10655;\n    if (!_10648)\n    {\n        _10655 = !(_10645 > 0.0);\n    }\n    else\n    {\n        _10655 = _10648;\n    }\n    if (_10655)\n    {\n        return;\n    }\n    acc += (layer.xyz * _10645);\n    left -= _10645;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _10673 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _10678 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _10678) && (i < 8); i++)\n    {\n        int param = _10673;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _10720 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _10720;\n        if (!(_10720.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_10678 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nint fa_light_count()\n{\n    return fa_cl_ndir + fa_cl_local;\n}\n\nLightSample fa_no_light()\n{\n    return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, 0);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7183;\n    if (fa_lm.z > 0.5)\n    {\n        _7183 = 0.0;\n    }\n    else\n    {\n        _7183 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _7199 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_7183 >= 1.0) && (!_7199))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _7214 = fa_light_texel(param_1);\n    bool _7229;\n    if (_7199)\n    {\n        _7229 = (int(_7214.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _7229 = _7199;\n    }\n    if (_7229)\n    {\n        return 0.0;\n    }\n    bool _7234 = _7183 < 1.0;\n    bool _7240;\n    if (_7234)\n    {\n        _7240 = _7214.w > 0.5;\n    }\n    else\n    {\n        _7240 = _7234;\n    }\n    return _7240 ? _7183 : 1.0;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _923 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _936 = (c - (ru * hx)) - p;\n        vec3 _942 = ru * (2.0 * hx);\n        float _948 = max(dot(_942, _942), 9.9999999392252902907785028219223e-09);\n        float _952 = dot(_936, _942);\n        float t = clamp((-_952) / _948, 0.0, 1.0);\n        if (_923)\n        {\n            float _967 = dot(r, _942);\n            float _973 = _948 - (_967 * _967);\n            if (abs(_973) > (9.9999997473787516355514526367188e-06 * _948))\n            {\n                t = clamp(((dot(r, _936) * _967) - _952) / _973, 0.0, 1.0);\n            }\n        }\n        return (p + _936) + (_942 * t);\n    }\n    vec3 q = p;\n    float _1005 = dot(r, axis);\n    bool _1013;\n    if (_923)\n    {\n        _1013 = abs(_1005) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1013 = _923;\n    }\n    if (_1013)\n    {\n        float _1023 = dot(c - p, axis) / _1005;\n        if (_1023 > 0.0)\n        {\n            q = p + (r * _1023);\n        }\n    }\n    vec3 _1036 = q - c;\n    vec2 xy = vec2(dot(_1036, ru), dot(_1036, uu));\n    if (shape > 0.5)\n    {\n        float _1051 = length(xy);\n        if (_1051 > hx)\n        {\n            xy *= (hx / _1051);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _628 = abs(d);\n    float _630 = _628.x;\n    float _632 = _628.y;\n    bool _633 = _630 >= _632;\n    bool _641;\n    if (_633)\n    {\n        _641 = _630 >= _628.z;\n    }\n    else\n    {\n        _641 = _633;\n    }\n    int _642;\n    if (_641)\n    {\n        _642 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _655;\n        if (_632 >= _628.z)\n        {\n            _655 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _655 = (d.z > 0.0) ? 4 : 5;\n        }\n        _642 = _655;\n    }\n    return _642;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _842 = dot(d, right);\n    float _846 = dot(d, up);\n    float _857;\n    if (((_842 * _842) + (_846 * _846)) > 1.0000000133514319600180897396058e-10)\n    {\n        _857 = atan(_846, _842) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _857 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_857 - floor(_857)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1089 = fa_light_base(param);\n    bool _1093 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1089;\n    vec4 _1097 = fa_light_texel(param_1);\n    int param_2 = _1089 + 1;\n    vec4 _1102 = fa_light_texel(param_2);\n    float _1105 = _1102.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1115 = _1093 && (_1105 > 2.5);\n    fa_light_is_area = _1115;\n    bool _1117 = _1105 < 0.5;\n    vec3 l;\n    if (_1117)\n    {\n        l = normalize(_1097.xyz);\n        if (_1093)\n        {\n            int param_3 = _1089 + 6;\n            vec4 _1131 = fa_light_texel(param_3);\n            if (_1131.z > 0.5)\n            {\n                int param_4 = _1089 + 4;\n                vec4 _1141 = fa_light_texel(param_4);\n                int param_5 = _1089 + 5;\n                vec4 _1146 = fa_light_texel(param_5);\n                vec2 param_6 = _1131.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1141.xyz) * _1141.w, (-dot(world_pos, _1146.xyz)) * _1146.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1176 = _1097.xyz;\n        vec3 _1178 = _1176 - world_pos;\n        vec3 to_light = _1178;\n        float _1181 = length(_1178);\n        float reach = _1181;\n        bool front = true;\n        if (_1115)\n        {\n            int param_8 = _1089 + 7;\n            reach = max(_1181 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1089 + 4;\n            vec4 _1205 = fa_light_texel(param_9);\n            int param_10 = _1089 + 5;\n            vec4 _1210 = fa_light_texel(param_10);\n            int param_11 = _1089 + 6;\n            vec4 _1215 = fa_light_texel(param_11);\n            float _1216 = _1215.w;\n            int param_12 = _1089 + 2;\n            vec3 _1223 = normalize(fa_light_texel(param_12).xyz);\n            bool _1225 = _1216 > 1.5;\n            bool _1233;\n            if (!_1225)\n            {\n                _1233 = dot(_1223, to_light) < 0.0;\n            }\n            else\n            {\n                _1233 = _1225;\n            }\n            front = _1233;\n            vec3 r = vec3(0.0);\n            bool _1239 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1250;\n            if (_1239)\n            {\n                _1250 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1250 = _1239;\n            }\n            vec4 _1251;\n            if (_1250)\n            {\n                _1251 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1251 = fa_mesh_fs_params[0];\n            }\n            vec3 _1264 = _1251.xyz - world_pos;\n            bool _1268 = dot(n, n) > 0.5;\n            bool _1276;\n            if (_1268)\n            {\n                _1276 = dot(_1264, _1264) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1276 = _1268;\n            }\n            if (_1276)\n            {\n                r = reflect(-normalize(_1264), normalize(n));\n            }\n            vec3 param_13 = _1176;\n            vec3 param_14 = _1223;\n            vec3 param_15 = _1205.xyz;\n            vec3 param_16 = _1210.xyz;\n            float param_17 = _1205.w;\n            float param_18 = _1210.w;\n            float param_19 = _1216;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1312 = length(to_light);\n        dist = _1312;\n        l = to_light / vec3(max(_1312, 9.9999997473787516355514526367188e-05));\n        float _1326 = reach / max(_1097.w, 0.001000000047497451305389404296875);\n        float _1332 = clamp(1.0 - (_1326 * _1326), 0.0, 1.0);\n        float _1334;\n        if (front)\n        {\n            _1334 = _1332 * _1332;\n        }\n        else\n        {\n            _1334 = 0.0;\n        }\n        atten = _1334;\n        bool _1345 = _1105 < 2.5;\n        if ((_1105 > 1.5) && _1345)\n        {\n            int param_22 = _1089 + 2;\n            vec4 _1353 = fa_light_texel(param_22);\n            float _1363 = _1353.w;\n            int param_23 = _1089 + 3;\n            vec4 _1368 = fa_light_texel(param_23);\n            float _1369 = _1368.x;\n            float cos_inner = _1369;\n            if (_1369 > 1.5)\n            {\n                cos_inner = mix(_1363, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1363, cos_inner, dot(-l, normalize(_1353.xyz)));\n        }\n        if (_1093 && (_1105 < 1.5))\n        {\n            int param_24 = _1089 + 6;\n            vec4 _1393 = fa_light_texel(param_24);\n            if (_1393.z > 0.5)\n            {\n                vec3 _1401 = -to_light;\n                int param_25 = _1089 + 4;\n                int param_26 = _1089 + 5;\n                vec3 _1415 = fa_light_texel(param_25).xyz;\n                vec3 _1419 = fa_light_texel(param_26).xyz;\n                vec3 _1428 = vec3(dot(_1401, _1415), dot(_1401, _1419), dot(_1401, cross(_1415, _1419)));\n                vec3 param_27 = _1428;\n                int _1432 = fa_cube_face(param_27);\n                int param_28 = _1432;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1459 = vec2(dot(_1428, cross(param_29, param_30)), dot(_1428, param_30)) / vec2(max(dot(_1428, param_29), 9.9999997473787516355514526367188e-05));\n                int _1463 = _1432 / 3;\n                vec2 param_31 = _1393.xy + (vec2(float(_1432 - (_1463 * 3)), float(_1463)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1459.x), 0.5 - (0.5 * _1459.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1089 + 7;\n            vec4 _1493 = fa_light_texel(param_33);\n            if (_1493.z > 0.5)\n            {\n                int param_34 = _1089 + 2;\n                int param_35 = _1089 + 4;\n                int param_36 = _1089 + 5;\n                vec2 param_37 = _1493.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1093 && _1345)\n            {\n                int param_42 = _1089 + 6;\n                vec4 _1540 = fa_light_texel(param_42);\n                int param_43 = _1089 + 7;\n                vec4 _1545 = fa_light_texel(param_43);\n                bool _1548 = _1540.z > 0.5;\n                bool _1555;\n                if (!_1548)\n                {\n                    _1555 = _1545.z > 0.5;\n                }\n                else\n                {\n                    _1555 = _1548;\n                }\n                if (_1555)\n                {\n                    int param_44 = _1089 + 2;\n                    vec4 _1562 = fa_light_texel(param_44);\n                    vec3 _1566 = normalize(_1562.xyz);\n                    int param_45 = _1089 + 4;\n                    vec4 _1571 = fa_light_texel(param_45);\n                    int param_46 = _1089 + 5;\n                    vec4 _1576 = fa_light_texel(param_46);\n                    if (_1548)\n                    {\n                        vec3 _1584 = -to_light;\n                        float _1591 = _1562.w;\n                        float _1607 = 0.5 / max(dot(_1584, _1566) * (sqrt(max(1.0 - (_1591 * _1591), 0.0)) / max(_1591, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1540.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1584, _1571.xyz) * _1607), 0.5 - (dot(_1584, _1576.xyz) * _1607));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1545.z > 0.5)\n                    {\n                        vec2 param_49 = _1545.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1566;\n                        vec3 param_52 = _1571.xyz;\n                        vec3 param_53 = _1576.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _12446 = _1102.xyz * atten;\n    if (_1093)\n    {\n        _12446 *= fa_light_tint;\n    }\n    int _1676;\n    if (_1117)\n    {\n        _1676 = 0;\n    }\n    else\n    {\n        _1676 = ((_1105 > 1.5) && (_1105 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _12446, atten, 1.0, dist, _1676);\n}\n\nLightSample fa_light_unshadowed(int n, SurfaceInput i)\n{\n    bool _7535 = n < 0;\n    bool _7542;\n    if (!_7535)\n    {\n        _7542 = n >= fa_light_count();\n    }\n    else\n    {\n        _7542 = _7535;\n    }\n    if (_7542)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int _7550 = fa_cl_light(param);\n    int param_1 = _7550;\n    float _7554 = fa_baked_keep(param_1);\n    if (_7554 <= 0.0)\n    {\n        return fa_no_light();\n    }\n    int param_2 = _7550;\n    vec3 param_3 = i.world_pos;\n    vec3 param_4 = i.world_normal;\n    LightSample _7570 = fa_light_sample_n(param_2, param_3, param_4);\n    return LightSample(_7570.direction, _7570.color * _7554, _7570.attenuation * _7554, _7570.shadow, _7570._distance, _7570.type);\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2420;\n    if (i == 0)\n    {\n        _2420 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2438;\n        if (i == 1)\n        {\n            _2438 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2446;\n            if (i == 2)\n            {\n                _2446 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2446 = fa_shadows[24].w;\n            }\n            _2438 = _2446;\n        }\n        _2420 = _2438;\n    }\n    return _2420;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2889 = fa_vsm_texel(param);\n    int _2892 = entry & 3;\n    float _2895;\n    if (_2892 == 0)\n    {\n        _2895 = _2889.x;\n    }\n    else\n    {\n        float _2903;\n        if (_2892 == 1)\n        {\n            _2903 = _2889.y;\n        }\n        else\n        {\n            float _2911;\n            if (_2892 == 2)\n            {\n                _2911 = _2889.z;\n            }\n            else\n            {\n                _2911 = _2889.w;\n            }\n            _2903 = _2911;\n        }\n        _2895 = _2903;\n    }\n    return _2895;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2938 = 0.125 * exp2(float(level));\n    float _2944 = exp2(float(got - level));\n    float _2967 = _2938 * _2944;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2938)) + vec2(0.5))) / vec2(_2944)) * _2967), _2967, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2986 = 0.125 * exp2(float(level));\n    vec2 _2995 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2986));\n    float _2997 = _2995.x;\n    bool _2998 = _2997 < 0.0;\n    bool _3005;\n    if (!_2998)\n    {\n        _3005 = _2995.y < 0.0;\n    }\n    else\n    {\n        _3005 = _2998;\n    }\n    bool _3012;\n    if (!_3005)\n    {\n        _3012 = _2997 >= 64.0;\n    }\n    else\n    {\n        _3012 = _3005;\n    }\n    bool _3019;\n    if (!_3012)\n    {\n        _3019 = _2995.y >= 64.0;\n    }\n    else\n    {\n        _3019 = _3012;\n    }\n    if (_3019)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3035 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2995)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3035.y * 64) + _3035.x;\n    float _3047 = fa_vsm_entry(param, param_1);\n    if (_3047 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3059 = (int(_3047 + 0.5) >> 14) & 15;\n    if (_3059 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3059;\n        vec2 param_4 = _2995;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3047);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2995 * _2986), _2986, _3047);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3096 = int(found.w + 0.5);\n    int _3104 = (_3096 & 16383) - 1;\n    int _3110 = int(fa_shadows[44].w + 0.5);\n    float _3114 = found.z * 0.0078125;\n    float _3119;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3119 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3119 = found.z * 0.01171875;\n    }\n    float _3132 = _3119 * b.z;\n    int _3158 = _3104 / _3110;\n    vec2 _3169 = vec2(float(_3104 - (_3158 * _3110)), float(_3158)) * 136.0;\n    uv = ((_3169 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3132)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3169 + vec2(0.5)) / fa_shadows[46].xy, (_3169 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3203 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3208;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3208 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3208 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3132)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3208 * (1.0 + (0.5 * b.w))) / _3203), _3114, _3203, ((_3114 * min(b.w, 3.0)) * 0.5) / _3203);\n    fa_vsm_fresh = float(_3096 >> 18);\n    return (_3096 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2736 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2741 = clamp(dot(n, l), 0.0, 1.0);\n    float _2747 = sqrt(1.0 - (_2741 * _2741));\n    float _2755 = min(_2747 / max(_2741, 0.20000000298023223876953125), 4.0);\n    float _2760;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2760 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2760 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2785 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2760 * _2747)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2785.xy;\n    z = vec4(0.0);\n    float _2793 = _2785.x;\n    bool _2796 = _2793 < rect.x;\n    bool _2805;\n    if (!_2796)\n    {\n        _2805 = _2793 > rect.z;\n    }\n    else\n    {\n        _2805 = _2796;\n    }\n    bool _2814;\n    if (!_2805)\n    {\n        _2814 = _2785.y < rect.y;\n    }\n    else\n    {\n        _2814 = _2805;\n    }\n    bool _2823;\n    if (!_2814)\n    {\n        _2823 = _2785.y > rect.w;\n    }\n    else\n    {\n        _2823 = _2814;\n    }\n    bool _2830;\n    if (!_2823)\n    {\n        _2830 = _2785.z > 1.0;\n    }\n    else\n    {\n        _2830 = _2823;\n    }\n    if (_2830)\n    {\n        return false;\n    }\n    float _2839;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2839 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2839 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2785.z - ((_2839 * (1.0 + (0.5 * _2755))) / _2736), fa_shadows[ci * 1 + 20].x, _2736, ((fa_shadows[ci * 1 + 20].x * min(_2755, 3.0)) * 0.5) / _2736);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2479 = fa_shadow_depth(param, param_1);\n    float _2483;\n    if (conv.x < 0.5)\n    {\n        _2483 = _2479;\n    }\n    else\n    {\n        _2483 = (conv.y * conv.z) / (conv.z - (_2479 * (conv.z - conv.y)));\n    }\n    return _2483;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2381;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2381 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2381 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2381, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2529 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2535 = vec2(cos(_2529), sin(_2529));\n    vec2 dir = _2535;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2544;\n        if (k < 0.0)\n        {\n            _2544 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2544 = k;\n        }\n        float _2567 = clamp((_2544 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2585 = sqrt((float(i) + 0.5) * 0.0625) * _2567;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2585));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2599 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2599 < (zr - (_2585 * plane)))\n            {\n                sum += _2599;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2627 = sum / cnt;\n        float _2637;\n        if (k < 0.0)\n        {\n            _2637 = (-k) / max(_2627, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2637 = k;\n        }\n        fa_shadow_want = ((max(zr - _2627, 0.0) * unit) * _2637) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2535;\n    }\n    float lit = 0.0;\n    int _2671 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2671; i_1++)\n    {\n        float _2690 = sqrt((float(i_1) + 0.5) / float(_2671)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2690));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2690 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2671);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4192 = int(fa_shadows[25].x + 0.5);\n    if (_4192 < 1)\n    {\n        return 1.0;\n    }\n    bool _4201 = fa_shadows[29].y > 0.5;\n    float _4211 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4214;\n    if (_4201)\n    {\n        _4214 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4192 - 1;\n        _4214 = fa_shadow_split_at(param);\n    }\n    if (_4211 > _4214)\n    {\n        return 1.0;\n    }\n    int _4236 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4201)\n    {\n        int _4253 = int(fa_shadows[45].w + 0.5);\n        float _4268 = log2(max(((fa_shadows[45].x * _4211) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4273 = clamp(int(floor(_4268)), 0, _4253);\n        own = _4273;\n        if (((fa_shadows[25].y > 0.0) && (_4268 > 0.0)) && (_4273 < _4253))\n        {\n            t = clamp((fract(_4268) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4298 = (_4236 == 2) && (own < _4253);\n        wide = _4298;\n        int _4300;\n        if (_4298)\n        {\n            _4300 = min((own + 2), _4253);\n        }\n        else\n        {\n            _4300 = own;\n        }\n        m = _4300;\n        end = _4253 + 1;\n        tries = _4253 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4316 = _4192 > 1;\n        bool _4323;\n        if (_4316)\n        {\n            _4323 = _4211 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4323 = _4316;\n        }\n        if (_4323)\n        {\n            m = 1;\n        }\n        bool _4327 = _4192 > 2;\n        bool _4334;\n        if (_4327)\n        {\n            _4334 = _4211 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4334 = _4327;\n        }\n        if (_4334)\n        {\n            m = 2;\n        }\n        bool _4338 = _4192 > 3;\n        bool _4345;\n        if (_4338)\n        {\n            _4345 = _4211 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4345 = _4338;\n        }\n        if (_4345)\n        {\n            m = 3;\n        }\n        int _4349 = min(_4192, 4);\n        end = _4349;\n        tries = _4349;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4201)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4385 = clamp(dot(n, l), 0.0, 1.0);\n        float _4391 = sqrt(1.0 - (_4385 * _4385));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4391, min(_4391 / max(_4385, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4484;\n    int _4555;\n    float _4583;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4201)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4438 = fa_vsm_page_at(param_1, param_2);\n            float _4440 = _4438.w;\n            bool _4441 = _4440 >= 0.0;\n            has = _4441;\n            none = (_4440 > (-1.5)) && (!_4441);\n            if (_4441)\n            {\n                vec4 param_3 = _4438;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4461 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4461;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4477 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4477;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4484 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4484 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4236;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4484;\n            float _4526 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4526;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4555 = end;\n            }\n            else\n            {\n                _4555 = m + 1;\n            }\n            m = _4555;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4201)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4583 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4583 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4602 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4583, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4211 - (fa_shadow_split_at(param_29) - _4602)) / _4602, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4201)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4201)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4651 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4211 - (fa_shadows[24].x - _4651)) / _4651, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4672;\n        if ((found + 1) < _4192)\n        {\n            _4672 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4672 = 1.0;\n        }\n        s = mix(s, _4672, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _4862 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4868;\n    if (_4862)\n    {\n        _4868 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4868 = _4862;\n    }\n    if (_4868)\n    {\n        float _4882 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4890 = vec4(fa_world_pos, 1.0);\n        float _4896 = dot(fa_mesh_fs_params[28], _4890);\n        if (_4896 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4915 = vec2(dot(fa_mesh_fs_params[26], _4890), dot(fa_mesh_fs_params[27], _4890)) / vec2(_4896);\n            float _4920 = (_4915.x * 0.5) + 0.5;\n            float _4924;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4924 = (_4915.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4924 = 0.5 - (_4915.y * 0.5);\n            }\n            bool _4940 = _4920 >= 0.0;\n            bool _4946;\n            if (_4940)\n            {\n                _4946 = _4920 < 1.0;\n            }\n            else\n            {\n                _4946 = _4940;\n            }\n            bool _4952;\n            if (_4946)\n            {\n                _4952 = _4924 >= 0.0;\n            }\n            else\n            {\n                _4952 = _4946;\n            }\n            bool _4958;\n            if (_4952)\n            {\n                _4958 = _4924 < 1.0;\n            }\n            else\n            {\n                _4958 = _4952;\n            }\n            if (_4958)\n            {\n                ivec2 _4974 = clamp(ivec2(vec2(_4920, _4924) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _4982 = texelFetch(fa_screen_tex_fa_shadow_smp, _4974, 0);\n                bool _4985 = _4982.w > 0.5;\n                bool _5001;\n                if (_4985)\n                {\n                    _5001 = abs(_4882 - _4982.x) <= (((0.00200000009499490261077880859375 * _4882) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5001 = _4985;\n                }\n                if (_5001)\n                {\n                    rt_hit = true;\n                    rt_vis = _4982.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5021 = texelFetch(fa_screen_tex_fa_shadow_smp, _4974 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5022 = _5021.x;\n                        if (_5022 < 16777214.0)\n                        {\n                            float param = _5022;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5035 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5035)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5048 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5048;\n    }\n    if (rt_hit)\n    {\n        float _5053;\n        if (_5035)\n        {\n            _5053 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5053 = rt_vis;\n        }\n        return _5053;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5071 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5078 = texelFetch(fa_screen_tex_fa_shadow_smp, _5071, 0);\n    bool _5081 = _5078.w > 0.5;\n    bool _5091;\n    if (_5081)\n    {\n        _5091 = abs(d - _5078.x) <= tol;\n    }\n    else\n    {\n        _5091 = _5081;\n    }\n    if (_5091)\n    {\n        best = min(best, mod(floor(_5078.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5071;\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3267 = int(face.y + 0.5);\n    int _3278 = 32 >> _3267;\n    int _3281 = 32 >> ((want < _3267) ? _3267 : want);\n    int n = _3281;\n    vec2 _3293 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3305 = ivec2(clamp(floor(_3293 * float(_3281)), vec2(0.0), vec2(float(_3281 - 1))));\n    ivec2 page = _3305;\n    int _3323 = (((((_3278 * _3278) - (_3281 * _3281)) * 4) / 3) + (_3305.y * _3281)) + _3305.x;\n    int param = int(face.x + 0.5) + (_3323 >> 2);\n    vec4 _3333 = fa_light_texel(param);\n    int _3336 = _3323 & 3;\n    float _3340;\n    if (_3336 == 0)\n    {\n        _3340 = _3333.x;\n    }\n    else\n    {\n        float _3348;\n        if (_3336 == 1)\n        {\n            _3348 = _3333.y;\n        }\n        else\n        {\n            float _3356;\n            if (_3336 == 2)\n            {\n                _3356 = _3333.z;\n            }\n            else\n            {\n                _3356 = _3333.w;\n            }\n            _3348 = _3356;\n        }\n        _3340 = _3348;\n    }\n    if (_3340 < 0.5)\n    {\n        return -1;\n    }\n    int _3375 = int(_3340 + 0.5);\n    int _3379 = (_3375 >> 14) & 15;\n    int _3381 = 32 >> _3379;\n    n = _3381;\n    float _3384 = float(_3381);\n    page = ivec2(clamp(floor(_3293 * _3384), vec2(0.0), vec2(float(_3381 - 1))));\n    int _3396 = (_3375 & 16383) - 1;\n    int _3401 = int(fa_shadows[44].w + 0.5);\n    float _3412 = ((2.0 * face.z) * q.z) / (_3384 * 128.0);\n    float _3417;\n    if (biases.y > 0.0)\n    {\n        _3417 = biases.y;\n    }\n    else\n    {\n        _3417 = 1.5 * _3412;\n    }\n    vec3 _3431 = q + (dq * _3417);\n    float _3439 = _3431.z;\n    int _3459 = _3396 / _3401;\n    vec2 _3469 = vec2(float(_3396 - (_3459 * _3401)), float(_3459)) * 136.0;\n    uv = ((_3469 + vec2(4.0)) + clamp(((((_3431.xy / vec2((2.0 * face.z) * max(_3439, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3469 + vec2(0.5)) / fa_shadows[46].xy, (_3469 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3499;\n    if (biases.x > 0.0)\n    {\n        _3499 = biases.x;\n    }\n    else\n    {\n        _3499 = 1.5 * _3412;\n    }\n    z = vec4(_3439 - (_3499 * (1.0 + (0.5 * biases.z))), _3412, (_3412 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3375 >> 18);\n    return _3379;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3533 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3540;\n    if (!_3533)\n    {\n        _3540 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3540 = _3533;\n    }\n    if (_3540)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3553 = fa_light_texel(param);\n    float _3554 = _3553.x;\n    if (_3554 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3563 = int(_3554 + 0.5);\n    int param_1 = _3563;\n    vec4 _3567 = fa_light_texel(param_1);\n    int param_2 = _3563 + 1;\n    vec4 _3572 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3575 = _3567.y;\n    if (_3575 > 0.0)\n    {\n        float _3592 = 1.0 - smoothstep(0.75 * _3575, _3575, length(world - fa_shadows[27].xyz));\n        fade = _3592;\n        if (_3592 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3600 = _3567.x;\n    bool _3601 = _3600 > 2.5;\n    int face = 0;\n    bool _3605 = _3600 > 3.5;\n    bool _3617;\n    if (!_3605)\n    {\n        bool _3610 = !_3601;\n        bool _3616;\n        if (_3610)\n        {\n            _3616 = _3600 > 1.5;\n        }\n        else\n        {\n            _3616 = _3610;\n        }\n        _3617 = _3616;\n    }\n    else\n    {\n        _3617 = _3605;\n    }\n    if (_3617)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3631 = clamp(dot(n, l), 0.0, 1.0);\n    float _3637 = sqrt(1.0 - (_3631 * _3631));\n    int _3642 = int(_3567.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3601)\n    {\n        int param_4 = _3563 + 2;\n        vec4 _3661 = fa_light_texel(param_4);\n        int param_5 = (_3563 + 3) + face;\n        vec4 _3668 = fa_light_texel(param_5);\n        if (_3668.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3679 = world - lpos;\n        vec3 axis;\n        if (_3605)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3679;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3637;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3563 + 4;\n            vec3 _3709 = fa_light_texel(param_12).xyz;\n            int param_13 = _3563 + 5;\n            vec3 _3715 = fa_light_texel(param_13).xyz;\n            int param_14 = _3563 + 6;\n            vec3 _3721 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3679, _3709), dot(_3679, _3715), dot(_3679, _3721));\n            vec3 _3741 = vec3(dot(n, _3709), dot(n, _3715), dot(n, _3721));\n            axis = _3741;\n            dq = _3741 * _3637;\n        }\n        planes = _3661.xy;\n        bool _3751 = q.z < _3661.x;\n        bool _3760;\n        if (!_3751)\n        {\n            _3760 = q.z > planes.y;\n        }\n        else\n        {\n            _3760 = _3751;\n        }\n        bool _3773;\n        if (!_3760)\n        {\n            _3773 = abs(q.x) > (_3661.w * q.z);\n        }\n        else\n        {\n            _3773 = _3760;\n        }\n        bool _3786;\n        if (!_3773)\n        {\n            _3786 = abs(q.y) > (_3661.w * q.z);\n        }\n        else\n        {\n            _3786 = _3773;\n        }\n        if (_3786)\n        {\n            return 1.0;\n        }\n        float _3793 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3572.xy, min(sqrt(1.0 - (_3793 * _3793)) / max(abs(dot(n, _3679)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3668.xy, _3661.w, 0.0);\n        int _3866 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3661.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3572.z)), int(_3668.z + 0.5), 5);\n        own = _3866;\n        bool _3871 = (_3642 == 2) && (_3866 < 5);\n        wide = _3871;\n        tries = _3871 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3880 = (_3563 + 2) + (face * 6);\n        int param_15 = _3880;\n        int param_16 = _3880 + 1;\n        int param_17 = _3880 + 3;\n        vec4 _3894 = fa_light_texel(param_17);\n        int param_18 = _3880 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3880 + 5;\n        vec4 _3903 = fa_light_texel(param_19);\n        float _3915 = _3903.x * max(dot(_3894, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3932 = clamp(dot(n, _3894.xyz), -1.0, 1.0);\n        float _3951 = min(sqrt(1.0 - (_3932 * _3932)) / max(abs(dot(n, world - lpos)) / max(dot(_3894, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3954 = _3572.y;\n        float _3956;\n        if (_3954 > 0.0)\n        {\n            _3956 = _3954;\n        }\n        else\n        {\n            _3956 = 1.5 * _3915;\n        }\n        vec4 _3976 = vec4(world + (n * (_3956 * _3637)), 1.0);\n        float _3980 = dot(_3894, _3976);\n        if (_3980 < _3903.y)\n        {\n            return 1.0;\n        }\n        vec2 _3997 = vec2(dot(fa_light_texel(param_15), _3976), dot(fa_light_texel(param_16), _3976)) / vec2(_3980);\n        uv = _3997;\n        bool _4002 = _3997.x < rect.x;\n        bool _4011;\n        if (!_4002)\n        {\n            _4011 = uv.x > rect.z;\n        }\n        else\n        {\n            _4011 = _4002;\n        }\n        bool _4020;\n        if (!_4011)\n        {\n            _4020 = uv.y < rect.y;\n        }\n        else\n        {\n            _4020 = _4011;\n        }\n        bool _4029;\n        if (!_4020)\n        {\n            _4029 = uv.y > rect.w;\n        }\n        else\n        {\n            _4029 = _4020;\n        }\n        if (_4029)\n        {\n            return 1.0;\n        }\n        float _4035 = _3572.x;\n        float _4037;\n        if (_4035 > 0.0)\n        {\n            _4037 = _4035;\n        }\n        else\n        {\n            _4037 = 1.5 * _3915;\n        }\n        z = vec4(_3980 - (_4037 * (1.0 + (0.5 * _3951))), _3915, (_3915 * min(_3951, 3.0)) * 0.5, 0.0);\n        planes = _3903.yz;\n    }\n    float s = -1.0;\n    int _4077;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4109;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3601)\n        {\n            if (wide)\n            {\n                _4077 = min((own + 2), 5);\n            }\n            else\n            {\n                _4077 = own;\n            }\n            int param_20 = _4077;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4098 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4098;\n            if (_4098 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4109 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4109 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3642;\n        float param_37 = _3567.w;\n        float param_38 = _4109;\n        float _4152 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4152 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4152;\n        if (_3601)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4172;\n    if (s < 0.0)\n    {\n        _4172 = 1.0;\n    }\n    else\n    {\n        _4172 = mix(1.0, s, fade);\n    }\n    return _4172;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5111 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5117;\n    if (_5111)\n    {\n        _5117 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5117 = _5111;\n    }\n    bool _5123;\n    if (_5117)\n    {\n        _5123 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5123 = _5117;\n    }\n    if (_5123)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5135 = fa_light_texel(param);\n        float _5136 = _5135.z;\n        if (_5136 > 0.5)\n        {\n            traced = true;\n            float _5149 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5154 = fa_rt_slope;\n            float _5155 = ((0.00200000009499490261077880859375 * _5149) + 0.00999999977648258209228515625) + _5154;\n            vec4 _5161 = vec4(world, 1.0);\n            float _5166 = dot(fa_mesh_fs_params[28], _5161);\n            if (_5166 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5183 = vec2(dot(fa_mesh_fs_params[26], _5161), dot(fa_mesh_fs_params[27], _5161)) / vec2(_5166);\n                float _5188 = (_5183.x * 0.5) + 0.5;\n                float _5192;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5192 = (_5183.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5192 = 0.5 - (_5183.y * 0.5);\n                }\n                bool _5208 = _5188 >= 0.0;\n                bool _5214;\n                if (_5208)\n                {\n                    _5214 = _5188 < 1.0;\n                }\n                else\n                {\n                    _5214 = _5208;\n                }\n                bool _5220;\n                if (_5214)\n                {\n                    _5220 = _5192 >= 0.0;\n                }\n                else\n                {\n                    _5220 = _5214;\n                }\n                bool _5226;\n                if (_5220)\n                {\n                    _5226 = _5192 < 1.0;\n                }\n                else\n                {\n                    _5226 = _5220;\n                }\n                if (_5226)\n                {\n                    ivec2 _5233 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5244 = clamp(ivec2(vec2(_5188, _5192) * fa_mesh_fs_params[24].zw), ivec2(0), _5233 - ivec2(1));\n                    bool _5247 = _5136 < 1.5;\n                    float _5248;\n                    if (_5247)\n                    {\n                        _5248 = 1.0;\n                    }\n                    else\n                    {\n                        _5248 = (_5136 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5262 = texelFetch(fa_screen_tex_fa_shadow_smp, _5244, 0);\n                    bool _5265 = _5262.w > 0.5;\n                    bool _5275;\n                    if (_5265)\n                    {\n                        _5275 = abs(_5149 - _5262.x) <= _5155;\n                    }\n                    else\n                    {\n                        _5275 = _5265;\n                    }\n                    if (_5275)\n                    {\n                        best = mod(floor(_5262.z / _5248), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5244;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5244 + ivec2(-1);\n                        ivec2 param_2 = _5233;\n                        float param_3 = _5149;\n                        float param_4 = _5155;\n                        float param_5 = _5248;\n                        float param_6 = best;\n                        float _5300 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5300;\n                        ivec2 param_7 = _5244 + ivec2(0, -1);\n                        ivec2 param_8 = _5233;\n                        float param_9 = _5149;\n                        float param_10 = _5155;\n                        float param_11 = _5248;\n                        float param_12 = _5300;\n                        float _5315 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5315;\n                        ivec2 param_13 = _5244 + ivec2(1, -1);\n                        ivec2 param_14 = _5233;\n                        float param_15 = _5149;\n                        float param_16 = _5155;\n                        float param_17 = _5248;\n                        float param_18 = _5315;\n                        float _5330 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5330;\n                        ivec2 param_19 = _5244 + ivec2(-1, 0);\n                        ivec2 param_20 = _5233;\n                        float param_21 = _5149;\n                        float param_22 = _5155;\n                        float param_23 = _5248;\n                        float param_24 = _5330;\n                        float _5345 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5345;\n                        ivec2 param_25 = _5244 + ivec2(1, 0);\n                        ivec2 param_26 = _5233;\n                        float param_27 = _5149;\n                        float param_28 = _5155;\n                        float param_29 = _5248;\n                        float param_30 = _5345;\n                        float _5360 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5360;\n                        ivec2 param_31 = _5244 + ivec2(-1, 1);\n                        ivec2 param_32 = _5233;\n                        float param_33 = _5149;\n                        float param_34 = _5155;\n                        float param_35 = _5248;\n                        float param_36 = _5360;\n                        float _5375 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5375;\n                        ivec2 param_37 = _5244 + ivec2(0, 1);\n                        ivec2 param_38 = _5233;\n                        float param_39 = _5149;\n                        float param_40 = _5155;\n                        float param_41 = _5248;\n                        float param_42 = _5375;\n                        float _5390 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5390;\n                        ivec2 param_43 = _5244 + ivec2(1);\n                        ivec2 param_44 = _5233;\n                        float param_45 = _5149;\n                        float param_46 = _5155;\n                        float param_47 = _5248;\n                        float param_48 = _5390;\n                        float _5405 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5405;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _5424 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_5233.x, 0), 0);\n                        float _5428;\n                        if (_5247)\n                        {\n                            _5428 = _5424.y;\n                        }\n                        else\n                        {\n                            float _5436;\n                            if (_5136 < 2.5)\n                            {\n                                _5436 = _5424.z;\n                            }\n                            else\n                            {\n                                _5436 = _5424.w;\n                            }\n                            _5428 = _5436;\n                        }\n                        if (_5428 < 16777214.0)\n                        {\n                            float param_49 = _5428;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5455 = !traced;\n    bool _5462;\n    if (!_5455)\n    {\n        _5462 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5462 = _5455;\n    }\n    if (_5462)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _5475 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _5475;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6910 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6917;\n    if (!_6910)\n    {\n        _6917 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6917 = _6910;\n    }\n    if (_6917)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6930 = fa_light_texel(param);\n    float _6931 = _6930.y;\n    float len = _6931;\n    if (_6931 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6941 = fa_mesh_fs_params[71].x > 0.0;\n    bool _6949;\n    if (_6941)\n    {\n        _6949 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _6949 = _6941;\n    }\n    vec4 _6950;\n    if (_6949)\n    {\n        _6950 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _6950 = fa_mesh_fs_params[0];\n    }\n    float _6961 = length(world - _6950.xyz);\n    float _6970 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6961);\n    if (_6970 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6976 = len;\n    float _6979 = min(_6976, 0.89999997615814208984375 * dist);\n    len = _6979;\n    float _6984 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6961);\n    float _6989 = _6984 + (0.5 * _6979);\n    vec3 _6995 = world + (gn * _6984);\n    float _6997 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7058;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7012 = (float(k) + _6997) * 0.083333335816860198974609375;\n        vec3 _7020 = _6995 + (l * (_7012 * len));\n        vec4 _7026 = vec4(_7020, 1.0);\n        float _7031 = dot(fa_mesh_fs_params[28], _7026);\n        if (_7031 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7049 = vec2(dot(fa_mesh_fs_params[26], _7026), dot(fa_mesh_fs_params[27], _7026)) / vec2(_7031);\n        float _7053 = _7049.x * 0.5;\n        float _7054 = _7053 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7058 = (_7049.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7058 = 0.5 - (_7049.y * 0.5);\n        }\n        bool _7074 = _7054 < 0.0;\n        bool _7081;\n        if (!_7074)\n        {\n            _7081 = _7054 >= 1.0;\n        }\n        else\n        {\n            _7081 = _7074;\n        }\n        bool _7088;\n        if (!_7081)\n        {\n            _7088 = _7058 < 0.0;\n        }\n        else\n        {\n            _7088 = _7081;\n        }\n        bool _7095;\n        if (!_7088)\n        {\n            _7095 = _7058 >= 1.0;\n        }\n        else\n        {\n            _7095 = _7088;\n        }\n        if (_7095)\n        {\n            break;\n        }\n        vec4 _7119 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7054, _7058) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7119.w < 0.5)\n        {\n            continue;\n        }\n        float _7137 = (dot(fa_mesh_fs_params[29].xyz, _7020) + fa_mesh_fs_params[29].w) - _7119.x;\n        if ((_7137 > _6984) && (_7137 < _6989))\n        {\n            occ = max(occ, (1.0 - (_7012 * _7012)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7054, 0.5 - _7053), min(_7058, 1.0 - _7058))));\n        }\n    }\n    return 1.0 - (occ * _6970);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7307 = fa_baked_keep(param);\n    if (_7307 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7333 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _12627 = _7333.color;\n    float _12628 = _7333.attenuation;\n    float _12629 = _7333.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _7337 = shadow_always || fa_light_is_area;\n    bool _7344;\n    if (!_7337)\n    {\n        _7344 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _7344 = _7337;\n    }\n    bool _7353;\n    if (!_7344)\n    {\n        _7353 = dot(seen, _7333.direction) > 0.0;\n    }\n    else\n    {\n        _7353 = _7344;\n    }\n    bool _7362;\n    if (!_7353)\n    {\n        _7362 = dot(coat, _7333.direction) > 0.0;\n    }\n    else\n    {\n        _7362 = _7353;\n    }\n    bool _7369;\n    if (_7362)\n    {\n        _7369 = _7333.type == 0;\n    }\n    else\n    {\n        _7369 = _7362;\n    }\n    if (_7369 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7333.direction;\n        float _7380 = fa_shadow_factor(param_5, param_6);\n        _12629 = _7380;\n        _12627 = (_12627 * _7380) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7397;\n        if (_7362)\n        {\n            _7397 = _7333.type != 0;\n        }\n        else\n        {\n            _7397 = _7362;\n        }\n        bool _7403;\n        if (_7397)\n        {\n            _7403 = _12628 > 0.0;\n        }\n        else\n        {\n            _7403 = _7397;\n        }\n        if (_7403)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7333.direction;\n            float _7422 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12629 = _7422;\n            _12627 = (_12627 * _7422) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7441;\n    if (_7362)\n    {\n        _7441 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _7441 = _7362;\n    }\n    bool _7447;\n    if (_7441)\n    {\n        _7447 = _12628 > 0.0;\n    }\n    else\n    {\n        _7447 = _7441;\n    }\n    if (_7447)\n    {\n        float _7454;\n        if (_7333.type == 0)\n        {\n            _7454 = 1000000000.0;\n        }\n        else\n        {\n            _7454 = _7333._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7333.direction;\n        float param_18 = _7454;\n        float _7472 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12629 *= _7472;\n        _12627 *= _7472;\n    }\n    float _7485 = _12628;\n    float _7486 = _7485 * _7307;\n    _12628 = _7486;\n    vec3 _7490 = _12627;\n    vec3 _7491 = _7490 * _7307;\n    _12627 = _7491;\n    return LightSample(_7333.direction, _7491, _7486, _12629, _7333._distance, _7333.type);\n}\n\nLightSample fa_light(int n, SurfaceInput i)\n{\n    bool _7502 = n < 0;\n    bool _7509;\n    if (!_7502)\n    {\n        _7509 = n >= fa_light_count();\n    }\n    else\n    {\n        _7509 = _7502;\n    }\n    if (_7509)\n    {\n        return fa_no_light();\n    }\n    int param = n;\n    int param_1 = fa_cl_light(param);\n    vec3 param_2 = i.world_pos;\n    vec3 param_3 = i.world_normal;\n    vec3 param_4 = i.world_normal;\n    vec3 param_5 = i.world_normal;\n    bool param_6 = true;\n    LightSample _7531 = fa_light_shadowed(param_1, param_2, param_3, param_4, param_5, param_6);\n    return _7531;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6147 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6155 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6158 = int(_6147);\n    int _6161 = int(_6155);\n    float _6171 = _6155 - float(_6161);\n    int _6226 = (_6158 * 9) + _6161;\n    int _6246 = ((_6158 + 1) * 9) + _6161;\n    return mix(mix(_6222[_6226], _6222[_6226 + 1], _6171), mix(_6222[_6246], _6222[_6246 + 1], _6171), _6147 - float(_6158));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _12458 = false;\n    float _12459 = 1.0;\n    float _12460 = 1.0;\n    float _12461 = 1.0;\n    float _12462 = 0.0;\n    float _12463 = 0.0;\n    float _12464 = 0.0;\n    float _12465 = 0.0;\n    float _12467 = 1.0;\n    bool _12468 = false;\n    vec3 _12469 = vec3(0.0);\n    float _12470 = 1.0;\n    float _12471 = 1.0;\n    float _12472 = 1.0;\n    float _12473 = 0.0;\n    float _12474 = 0.0;\n    vec3 _12475 = vec3(1.0, 0.0, 0.0);\n    vec3 _12476 = vec3(0.0, 0.0, 1.0);\n    float _12477 = 1.0;\n    float _12478 = 1.0;\n    bool _12479 = false;\n    float _12480 = 0.0;\n    vec3 _12481 = vec3(1.0, 0.0, 0.0);\n    float _12482 = 0.0;\n    float _12483 = 0.0;\n    vec3 _12484 = vec3(1.0);\n    float _12485 = 0.0;\n    float _6305 = clamp(s.specular, 0.0, 1.0);\n    float _6309 = clamp(s.ior, 1.0, 3.0);\n    bool _6314 = (_6305 != 1.0) || (_6309 != 1.5);\n    bool _6322;\n    if (!_6314)\n    {\n        _6322 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6322 = _6314;\n    }\n    if (_6322)\n    {\n        float _6330 = (_6309 - 1.0) / (_6309 + 1.0);\n        f0 = mix(min(vec3(_6330 * _6330) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6305, s.albedo, vec3(metallic));\n        _12459 = mix(_6305, 1.0, metallic);\n        _12458 = true;\n    }\n    float _6357 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6357 > 0.0)\n    {\n        float _6365 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _12462 = _6357;\n        _12463 = _6365;\n        float _6372 = _6365 * _6365;\n        _12464 = _6372;\n        _12465 = _6372 * _6372;\n        float _6384 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _12467 = _6384;\n        _12460 = 1.0 - (_6357 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6384, 0.0, 1.0), 5.0))));\n        _12458 = true;\n    }\n    vec3 _6403 = max(s.sheen_color, vec3(0.0));\n    float _6412 = max(_6403.x, max(_6403.y, _6403.z));\n    if (_6412 > 0.0)\n    {\n        float _6420 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _12468 = true;\n        _12469 = _6403;\n        _12470 = _6420;\n        _12471 = _6420 * _6420;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6420;\n        float _6437 = fa_sheen_albedo(param, param_1);\n        _12473 = _6437;\n        _12472 = 1.0 - min(_6412 * _6437, 1.0);\n        _12458 = true;\n    }\n    _12461 = _12460 * _12472;\n    float _6456 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6456 != 0.0)\n    {\n        vec3 _6471 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6471;\n        if (dot(_6471, _6471) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6483 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6483.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6483.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6483.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6487 = t;\n        vec3 _6488 = normalize(_6487);\n        t = _6488;\n        vec3 _6513 = normalize((_6488 * cos(s.anisotropy_rotation)) + ((cross(n, _6488) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _12475 = _6513;\n        _12476 = cross(n, _6513);\n        float _6523 = roughness * roughness;\n        float _6529 = mix(_6523, 1.0, _6456 * _6456);\n        bool _6531 = _6456 > 0.0;\n        _12477 = _6531 ? _6529 : _6523;\n        _12478 = _6531 ? _6523 : _6529;\n        _12474 = _6456;\n        _12458 = true;\n    }\n    float _6548 = clamp(s.hair, 0.0, 1.0);\n    if (_6548 > 0.0)\n    {\n        vec3 _6563 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6563;\n        if (dot(_6563, _6563) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6574 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6574.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6574.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6574.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6578 = t_1;\n        vec3 _6579 = normalize(_6578);\n        t_1 = _6579;\n        vec3 _6588 = cross(n, _6579) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _12481 = normalize((t_1 * s.hair_flow.x) + (_6588 * s.hair_flow.y));\n        }\n        else\n        {\n            _12481 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6588 * sin(s.anisotropy_rotation)));\n        }\n        _12479 = true;\n        _12480 = _6548;\n        _12482 = clamp(s.hair_shift, -1.0, 1.0);\n        _12483 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _12484 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _12485 = clamp(s.hair_wrap, 0.0, 1.0) * _6548;\n        _12458 = true;\n    }\n    return FaLayers(_12458, _12459, _12460, _12461, _12462, _12463, _12464, _12465, i.world_normal, _12467, _12468, _12469, _12470, _12471, _12472, _12473, _12474, _12475, _12476, _12477, _12478, _12479, _12480, _12481, _12482, _12483, _12484, _12485);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6111 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6114 = _6111.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6114 * _6114, exp2((-9.27999973297119140625) * ndv)) * _6114) + _6111.y)) + _6111.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5692 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5699 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5706 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5712 = dot(bx.xyz, d);\n    float _5716 = dot(by.xyz, d);\n    float _5720 = dot(bz.xyz, d);\n    float _5726;\n    if (_5712 > 9.9999999747524270787835121154785e-07)\n    {\n        _5726 = (1.0 - _5692) / _5712;\n    }\n    else\n    {\n        float _5740;\n        if (_5712 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5740 = ((-1.0) - _5692) / _5712;\n        }\n        else\n        {\n            _5740 = 1000000015047466219876688855040.0;\n        }\n        _5726 = _5740;\n    }\n    float tx = _5726;\n    float _5757;\n    if (_5716 > 9.9999999747524270787835121154785e-07)\n    {\n        _5757 = (1.0 - _5699) / _5716;\n    }\n    else\n    {\n        float _5770;\n        if (_5716 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5770 = ((-1.0) - _5699) / _5716;\n        }\n        else\n        {\n            _5770 = 1000000015047466219876688855040.0;\n        }\n        _5757 = _5770;\n    }\n    float ty = _5757;\n    float _5786;\n    if (_5720 > 9.9999999747524270787835121154785e-07)\n    {\n        _5786 = (1.0 - _5706) / _5720;\n    }\n    else\n    {\n        float _5799;\n        if (_5720 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5799 = ((-1.0) - _5706) / _5720;\n        }\n        else\n        {\n            _5799 = 1000000015047466219876688855040.0;\n        }\n        _5786 = _5799;\n    }\n    float _5811 = tx;\n    float _5814 = (_5811 > 0.0) ? _5811 : 1000000015047466219876688855040.0;\n    tx = _5814;\n    float _5815 = ty;\n    float _5818 = (_5815 > 0.0) ? _5815 : 1000000015047466219876688855040.0;\n    ty = _5818;\n    float _5828 = min(_5814, min(_5818, (_5786 > 0.0) ? _5786 : 1000000015047466219876688855040.0));\n    if (_5828 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5844 = (fa_world_pos + (d * _5828)) - posw.xyz;\n    vec3 _5849;\n    if (dot(_5844, _5844) > 1.0000000133514319600180897396058e-10)\n    {\n        _5849 = normalize(_5844);\n    }\n    else\n    {\n        _5849 = d;\n    }\n    return _5849;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5558;\n    if (lv == 0)\n    {\n        _5558 = 0.0;\n    }\n    else\n    {\n        _5558 = res + 2.0;\n    }\n    float _5568;\n    if (lv == 0)\n    {\n        _5568 = 0.0;\n    }\n    else\n    {\n        _5568 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5558, _5568)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5614;\n    if (res > 64.5)\n    {\n        _5614 = 5.0;\n    }\n    else\n    {\n        _5614 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5629 = clamp(rough, 0.0, 1.0) * (_5614 - 1.0);\n    int _5636 = int(min(floor(_5629), _5614 - 2.0));\n    float _5641 = _5629 - float(_5636);\n    vec3 param = d;\n    vec2 _5645 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5636;\n    vec2 param_4 = _5645;\n    vec3 _5655 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5641 < 0.00200000009499490261077880859375)\n    {\n        return _5655;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5636 + 1;\n    vec2 param_8 = _5645;\n    return mix(_5655, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5641));\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _5875 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _5879 = _5875 > 0.0005000000237487256526947021484375;\n    bool _5885;\n    if (_5879)\n    {\n        _5885 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _5885 = _5879;\n    }\n    if (_5885)\n    {\n        float _5891 = rough * rough;\n        float _5920 = 0.60000002384185791015625 * _5891;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _5891)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _5920, 0.0500000007450580596923828125 + _5920, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_5891 * 0.60000002384185791015625)) * _5875;\n    }\n    vec4 _5985;\n    vec4 _6006;\n    vec4 _6020;\n    vec4 _6034;\n    vec4 _6048;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _5875;\n        bool _5975;\n        if (_5879)\n        {\n            _5975 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5975 = _5879;\n        }\n        bool run = _5975;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5985 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _5985 = fa_mesh_fs_params[47];\n            }\n            origin = _5985.xy;\n            res = _5985.z;\n            wgt = _5985.w;\n            run = _5985.w > 0.0;\n            if (t == 1)\n            {\n                _6006 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6006 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6020 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6020 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6034 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6034 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6048 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6048 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6006;\n                vec4 param_2 = _6020;\n                vec4 param_3 = _6034;\n                vec4 param_4 = _6048;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6667 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6667, _6667) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6667), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6695;\n            if (L.aniso >= 0.0)\n            {\n                _6695 = L.b;\n            }\n            else\n            {\n                _6695 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6695, v), _6695), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6726 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _6726.x) + (vec3(L.f90) * _6726.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6796 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6796.x) + _6796.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _6857 = clamp(s.metallic, 0.0, 1.0);\n    float _6861 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _6872 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _6872;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _6857;\n    float param_5 = _6861;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_6857));\n    FaLayers _6889 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _6889;\n    vec3 param_8 = _6872;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _6861;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 lighting(SurfaceInput i, Surface s)\n{\n    int best = -1;\n    float bestPower = 0.0;\n    for (int n = 0; n < fa_light_count(); n++)\n    {\n        int param = n;\n        SurfaceInput param_1 = i;\n        LightSample _7600 = fa_light_unshadowed(param, param_1);\n        float _7608 = dot(_7600.color, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625));\n        if (_7608 > bestPower)\n        {\n            bestPower = _7608;\n            best = n;\n        }\n    }\n    vec3 lit = (fa_mesh_fs_params[1].xyz * s.albedo) * s.occlusion;\n    if (best >= 0)\n    {\n        int param_2 = best;\n        SurfaceInput param_3 = i;\n        LightSample _7637 = fa_light(param_2, param_3);\n        float _7645;\n        if (dot(s.normal, _7637.direction) > 0.5)\n        {\n            _7645 = 1.0;\n        }\n        else\n        {\n            _7645 = fa_material[0].x;\n        }\n        lit += ((s.albedo * _7637.color) * _7645);\n    }\n    SurfaceInput param_4 = i;\n    Surface param_5 = s;\n    return lit + (fa_sky_light(param_4, param_5) * fa_material[1].x);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4716 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4719;\n            if (_4716 == 0)\n            {\n                _4719 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4727;\n                if (_4716 == 1)\n                {\n                    _4727 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4735;\n                    if (_4716 == 2)\n                    {\n                        _4735 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4743;\n                        if (_4716 == 3)\n                        {\n                            _4743 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4753 = bvec3(_4716 == 4);\n                            _4743 = vec3(_4753.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4753.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4753.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4735 = _4743;\n                    }\n                    _4727 = _4735;\n                }\n                _4719 = _4727;\n            }\n            paint = mix(_4719, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4775 = int(fa_shadows[25].x + 0.5);\n    float _4785 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4788 = _4775 > 0;\n    bool _4797;\n    if (_4788)\n    {\n        int param = _4775 - 1;\n        _4797 = _4785 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4797 = _4788;\n    }\n    if (_4797)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4801 = _4775 > 1;\n        bool _4808;\n        if (_4801)\n        {\n            _4808 = _4785 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4808 = _4801;\n        }\n        if (_4808)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4812 = _4775 > 2;\n        bool _4819;\n        if (_4812)\n        {\n            _4819 = _4785 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4819 = _4812;\n        }\n        if (_4819)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4823 = _4775 > 3;\n        bool _4830;\n        if (_4823)\n        {\n            _4830 = _4785 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4830 = _4823;\n        }\n        if (_4830)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _10969 = int(fa_pv_info.x + 0.5);\n    vec3 _10973;\n    if (_10969 == 0)\n    {\n        _10973 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _10980;\n        if (_10969 == 1)\n        {\n            _10980 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _10990 = bvec3(_10969 == 2);\n            _10980 = vec3(_10990.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _10990.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _10990.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _10973 = _10980;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _10973 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8139 = ivec2(frag) & ivec2(3);\n    int _8142 = _8139.x;\n    int _8145 = _8139.y;\n    int _8146 = _8145 & 1;\n    int _8159 = _8145 >> 1;\n    return (float((4 * ((2 * ((_8142 & 1) ^ _8146)) + _8146)) + ((2 * ((_8142 >> 1) ^ _8159)) + _8159)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8182 = fa_mesh_fs_params[55].z > 0.5;\n    if (_8182)\n    {\n        vec3 param = c;\n        vec3 _8187 = fa_linear_to_srgb(param);\n        c = _8187;\n    }\n    float _8192 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _8197;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _8207;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _8207 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _8207 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8207, 0.0);\n        _8197 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8197 = 0.5;\n    }\n    c = floor((c * _8192) + vec3(_8197)) / vec3(_8192);\n    if (_8182)\n    {\n        vec3 param_2 = c;\n        vec3 _8237 = fa_srgb_to_linear(param_2);\n        c = _8237;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_water_see = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _12176 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12176 = -_12176;\n    }\n    vec2 param = fa_uv;\n    vec2 _11708 = fa_retro_uv(param);\n    bool _11715 = fa_mesh_fs_params[71].x > 0.0;\n    bool _11723;\n    if (_11715)\n    {\n        _11723 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _11723 = _11715;\n    }\n    vec4 _11724;\n    if (_11723)\n    {\n        _11724 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _11724 = fa_mesh_fs_params[0];\n    }\n    vec3 _11736 = normalize(_11724.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _12176, fa_world_tangent, _11708, fa_vertex_color, _11736, gl_FrontFacing);\n    Surface _11744 = fa_standard_surface(param_2);\n    vec3 _12207 = _11744.albedo;\n    float _12208 = _11744.alpha;\n    vec3 _12209 = _11744.normal;\n    float _12210 = _11744.metallic;\n    float _12211 = _11744.roughness;\n    float _12212 = _11744.occlusion;\n    vec3 _12213 = _11744.emission;\n    float _12214 = _11744.clearcoat;\n    float _12215 = _11744.clearcoat_roughness;\n    vec3 _12216 = _11744.sheen_color;\n    float _12217 = _11744.sheen_roughness;\n    float _12218 = _11744.anisotropy;\n    float _12219 = _11744.anisotropy_rotation;\n    float _12220 = _11744.specular;\n    float _12221 = _11744.ior;\n    vec3 _12222 = _11744.specular_color;\n    float _12223 = _11744.transmission;\n    float _12224 = _11744.thickness;\n    vec3 _12225 = _11744.attenuation_color;\n    float _12226 = _11744.attenuation_distance;\n    float _12227 = _11744.hair;\n    float _12228 = _11744.hair_shift;\n    float _12229 = _11744.hair_secondary_shift;\n    vec3 _12230 = _11744.hair_secondary_color;\n    float _12231 = _11744.hair_wrap;\n    vec2 _12232 = _11744.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _12176, fa_world_tangent, _11708, fa_vertex_color, _11736, gl_FrontFacing);\n    Surface param_4 = _11744;\n    surface(param_3, param_4);\n    _12207 = param_4.albedo;\n    _12208 = param_4.alpha;\n    _12209 = param_4.normal;\n    _12210 = param_4.metallic;\n    _12211 = param_4.roughness;\n    _12212 = param_4.occlusion;\n    _12213 = param_4.emission;\n    _12214 = param_4.clearcoat;\n    _12215 = param_4.clearcoat_roughness;\n    _12216 = param_4.sheen_color;\n    _12217 = param_4.sheen_roughness;\n    _12218 = param_4.anisotropy;\n    _12219 = param_4.anisotropy_rotation;\n    _12220 = param_4.specular;\n    _12221 = param_4.ior;\n    _12222 = param_4.specular_color;\n    _12223 = param_4.transmission;\n    _12224 = param_4.thickness;\n    _12225 = param_4.attenuation_color;\n    _12226 = param_4.attenuation_distance;\n    _12227 = param_4.hair;\n    _12228 = param_4.hair_shift;\n    _12229 = param_4.hair_secondary_shift;\n    _12230 = param_4.hair_secondary_color;\n    _12231 = param_4.hair_wrap;\n    _12232 = param_4.hair_flow;\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        vec3 param_5 = fa_world_pos;\n        Surface param_6 = Surface(_12207, _12208, _12209, _12210, _12211, _12212, _12213, _12214, _12215, _12216, _12217, _12218, _12219, _12220, _12221, _12222, _12223, _12224, _12225, _12226, _12227, _12228, _12229, _12230, _12231, _12232);\n        fa_ground_blend(param_5, param_6);\n        _12207 = param_6.albedo;\n        _12208 = param_6.alpha;\n        _12209 = param_6.normal;\n        _12210 = param_6.metallic;\n        _12211 = param_6.roughness;\n        _12212 = param_6.occlusion;\n        _12213 = param_6.emission;\n        _12214 = param_6.clearcoat;\n        _12215 = param_6.clearcoat_roughness;\n        _12216 = param_6.sheen_color;\n        _12217 = param_6.sheen_roughness;\n        _12218 = param_6.anisotropy;\n        _12219 = param_6.anisotropy_rotation;\n        _12220 = param_6.specular;\n        _12221 = param_6.ior;\n        _12222 = param_6.specular_color;\n        _12223 = param_6.transmission;\n        _12224 = param_6.thickness;\n        _12225 = param_6.attenuation_color;\n        _12226 = param_6.attenuation_distance;\n        _12227 = param_6.hair;\n        _12228 = param_6.hair_shift;\n        _12229 = param_6.hair_secondary_shift;\n        _12230 = param_6.hair_secondary_color;\n        _12231 = param_6.hair_wrap;\n        _12232 = param_6.hair_flow;\n    }\n    vec3 param_7 = fa_world_pos;\n    vec3 param_8 = _12176;\n    vec3 param_9 = _12207;\n    vec3 param_10 = _12209;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _12207 = param_9;\n    _12209 = param_10;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_11 = Surface(_12207, _12208, _12209, _12210, _12211, _12212, _12213, _12214, _12215, _12216, _12217, _12218, _12219, _12220, _12221, _12222, _12223, _12224, _12225, _12226, _12227, _12228, _12229, _12230, _12231, _12232);\n        vec3 param_12 = _12176;\n        fa_apply_weather(param_11, param_12);\n        _12207 = param_11.albedo;\n        _12208 = param_11.alpha;\n        _12209 = param_11.normal;\n        _12210 = param_11.metallic;\n        _12211 = param_11.roughness;\n        _12212 = param_11.occlusion;\n        _12213 = param_11.emission;\n        _12214 = param_11.clearcoat;\n        _12215 = param_11.clearcoat_roughness;\n        _12216 = param_11.sheen_color;\n        _12217 = param_11.sheen_roughness;\n        _12218 = param_11.anisotropy;\n        _12219 = param_11.anisotropy_rotation;\n        _12220 = param_11.specular;\n        _12221 = param_11.ior;\n        _12222 = param_11.specular_color;\n        _12223 = param_11.transmission;\n        _12224 = param_11.thickness;\n        _12225 = param_11.attenuation_color;\n        _12226 = param_11.attenuation_distance;\n        _12227 = param_11.hair;\n        _12228 = param_11.hair_shift;\n        _12229 = param_11.hair_secondary_shift;\n        _12230 = param_11.hair_secondary_color;\n        _12231 = param_11.hair_wrap;\n        _12232 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _12207;\n    }\n    else\n    {\n        vec3 _11807 = _12209;\n        vec3 _11808 = normalize(_11807);\n        bool _11814 = fa_mesh_fs_params[54].y > 0.5;\n        bool _11820;\n        if (_11814)\n        {\n            _11820 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _11820 = _11814;\n        }\n        if (_11820)\n        {\n            vec3 param_13 = _11808;\n            vec3 param_14 = _11736;\n            fa_pv_apply(param_13, param_14);\n        }\n        _12209 = _11808;\n        SurfaceInput param_15 = SurfaceInput(fa_world_pos, _12176, fa_world_tangent, _11708, fa_vertex_color, _11736, gl_FrontFacing);\n        Surface param_16 = Surface(_12207, _12208, _11808, _12210, _12211, _12212, _12213, _12214, _12215, _12216, _12217, _12218, _12219, _12220, _12221, _12222, _12223, _12224, _12225, _12226, _12227, _12228, _12229, _12230, _12231, _12232);\n        vec3 _11835 = lighting(param_15, param_16);\n        result = _11835;\n    }\n    vec3 _11839 = result;\n    vec3 _11840 = _11839 + _12213;\n    result = _11840;\n    vec3 param_17 = _11840;\n    vec3 param_18 = fa_world_pos;\n    vec3 _11846 = fa_shadow_debug(param_17, param_18);\n    result = _11846;\n    vec3 param_19 = _11846;\n    result = fa_pv_debug(param_19);\n    bool _11852 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11859;\n    if (!_11852)\n    {\n        _11859 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11859 = _11852;\n    }\n    if (_11859)\n    {\n        bool _11875;\n        if (_11715)\n        {\n            _11875 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _11875 = _11715;\n        }\n        vec4 _11876;\n        if (_11875)\n        {\n            _11876 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _11876 = fa_mesh_fs_params[0];\n        }\n        vec3 _11886 = fa_world_pos - _11876.xyz;\n        float _11892 = dot(_11886, fa_mesh_fs_params[9].xyz);\n        bool _11896 = fa_mesh_fs_params[9].w > 0.5;\n        float _11897;\n        if (_11896)\n        {\n            _11897 = _11892;\n        }\n        else\n        {\n            _11897 = length(_11886);\n        }\n        float _11909 = _11897 - fa_mesh_fs_params[8].x;\n        if (_11909 > 0.0)\n        {\n            float _11918 = fa_mesh_fs_params[7].w * _11909;\n            float tau = _11918 * _11918;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11934;\n                if (_11896)\n                {\n                    _11934 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11892);\n                }\n                else\n                {\n                    bool _11954;\n                    if (_11715)\n                    {\n                        _11954 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _11954 = _11715;\n                    }\n                    vec4 _11955;\n                    if (_11954)\n                    {\n                        _11955 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _11955 = fa_mesh_fs_params[0];\n                    }\n                    _11934 = _11955.y;\n                }\n                float _11974 = mix(_11934, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11897, 0.0, 1.0));\n                float _11978 = fa_world_pos.y - _11974;\n                float _11983 = _11974 - fa_mesh_fs_params[8].z;\n                float _11988 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11991 = _11983 <= 0.0;\n                bool _11992 = !_11991;\n                bool _11998;\n                if (_11992)\n                {\n                    _11998 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11998 = _11991;\n                }\n                float _11999;\n                if (_11998)\n                {\n                    _11999 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11999 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11983, 80.0));\n                }\n                bool _12026;\n                if (_11992)\n                {\n                    _12026 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12026 = _11991;\n                }\n                float _12027;\n                if (_12026)\n                {\n                    _12027 = fa_mesh_fs_params[8].y * _11983;\n                }\n                else\n                {\n                    _12027 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11983, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _12052 = _11988 <= 0.0;\n                bool _12059;\n                if (!_12052)\n                {\n                    _12059 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12059 = _12052;\n                }\n                float _12060;\n                if (_12059)\n                {\n                    _12060 = fa_mesh_fs_params[8].y * _11988;\n                }\n                else\n                {\n                    _12060 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11988, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _12087;\n                if (abs(_11978) < 0.001000000047497451305389404296875)\n                {\n                    _12087 = _11999;\n                }\n                else\n                {\n                    _12087 = (_12060 - _12027) / _11978;\n                }\n                tau += (_11909 * max(_12087, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_11897 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    float _12135 = fa_tr_blend;\n    float _12139 = max(_12135, min(fa_water_see, 0.980000019073486328125));\n    fa_tr_blend = _12139;\n    if (_12139 > 0.0)\n    {\n        float _12145 = 1.0 - fa_tr_blend;\n        result /= vec3(_12145);\n        _12208 *= _12145;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_20 = result;\n        vec3 _12162 = fa_retro_depth(param_20);\n        result = _12162;\n    }\n    fa_frag_color = vec4(result, _12208);\n}\n\n",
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
            "inst_name": "_756",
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
            "inst_name": "_2432",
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
            "inst_name": "_7651",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_756",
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
            "inst_name": "_2432",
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
            "inst_name": "_7651",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_756",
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
            "inst_name": "_2432",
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
            "inst_name": "_7651",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_756",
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
            "inst_name": "_2432",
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
            "inst_name": "_7651",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_water_see;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _669;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _669 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _669 = uv;\n    }\n    return _669;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _201;\n    if (info.x < 0.0)\n    {\n        _201 = (-1.0) - info.x;\n    }\n    else\n    {\n        _201 = info.x;\n    }\n    int _213 = int(_201);\n    int param = _213 + (level >> 1);\n    vec4 _220 = fa_vt_texel(param);\n    vec2 _225;\n    if ((level & 1) == 0)\n    {\n        _225 = _220.xy;\n    }\n    else\n    {\n        _225 = _220.zw;\n    }\n    vec2 _246 = vec2(max((ivec2(info.yz + vec2(0.5)) >> ivec2(level)), ivec2(1)));\n    vec2 _249 = fract(uv);\n    vec2 _264 = min(floor((_249 * _246) * vec2(0.0078125)), ceil(_246 * vec2(0.0078125)) - vec2(1.0));\n    int _280 = (int(_225.x) + (int(_264.y) * int(_225.y))) + int(_264.x);\n    int param_1 = (_213 + 8) + (_280 >> 2);\n    vec4 _289 = fa_vt_texel(param_1);\n    int _293 = _280 & 3;\n    float _297;\n    if (_293 == 0)\n    {\n        _297 = _289.x;\n    }\n    else\n    {\n        float _305;\n        if (_293 == 1)\n        {\n            _305 = _289.y;\n        }\n        else\n        {\n            float _313;\n            if (_293 == 2)\n            {\n                _313 = _289.z;\n            }\n            else\n            {\n                _313 = _289.w;\n            }\n            _305 = _313;\n        }\n        _297 = _305;\n    }\n    float _327 = max(_297 - 1.0, 0.0);\n    float _332 = floor(_327 * 0.000244140625);\n    float _337 = _327 - (_332 * 4096.0);\n    float _342 = floor(_337 * 0.015625);\n    int _352 = int(_332);\n    vec2 _363 = vec2(max((ivec2(info.yz + vec2(0.5)) >> ivec2(_352)), ivec2(1)));\n    return vec4((((vec2(_337 - (_342 * 64.0), _342) * 136.0) + vec2(4.0)) + clamp((_249 * _363) - (min(vec2(ivec2(_264 + vec2(0.5)) >> ivec2(max((_352 - level), 0))), ceil(_363 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _363 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _423 = dx * info.yz;\n    vec2 _428 = dy * info.yz;\n    float _432 = dot(_423, _423);\n    float _436 = dot(_428, _428);\n    float _458 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _468 = clamp((0.5 * log2(max(max(min(_432, _436), max(_432, _436) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _458);\n    float _471 = floor(_468);\n    weight = _468 - _471;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_471);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_471 + 1.0, _458));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _498 = dx * tap.zw;\n    vec2 _503 = dy * tap.zw;\n    float _511 = max(length(_498), length(_503)) * side;\n    float _515;\n    if (_511 > 4.0)\n    {\n        _515 = 4.0 / _511;\n    }\n    else\n    {\n        _515 = 1.0;\n    }\n    return vec4(_498 * _515, _503 * _515);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _557 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _563 = min(_557, vec2(128.0) - _557);\n    vec3 _578 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _588 = bvec3(min(_563.x, _563.y) < 2.0);\n    return vec4(vec3(_588.x ? vec3(0.0).x : _578.x, _588.y ? vec3(0.0).y : _578.y, _588.z ? vec3(0.0).z : _578.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _645 = fa_linear_to_srgb(param);\n        c = _645;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _653 = fa_srgb_to_linear(param_1);\n            c = _653;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _109;\n    if (i.front_facing)\n    {\n        _109 = i.world_normal;\n    }\n    else\n    {\n        _109 = -i.world_normal;\n    }\n    vec3 _133 = normalize(i.world_tangent.xyz - (_109 * dot(_109, i.world_tangent.xyz)));\n    vec3 _161 = normalize(((_133 * m.x) + ((cross(_109, _133) * i.world_tangent.w) * m.y)) + (_109 * m.z));\n    vec3 _164;\n    if (i.front_facing)\n    {\n        _164 = _161;\n    }\n    else\n    {\n        _164 = -_161;\n    }\n    return _164;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _696 = dFdx(i.uv);\n    vec2 _700 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _696;\n        vec2 param_3 = _700;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _696;\n        vec2 param_9 = _700;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _742 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _696;\n        vec2 param_13 = _700;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _753 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _742.xy, _742.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _753.xy, _753.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _812 = fa_tex_fix(param_21, param_22);\n    vec4 _1972 = base_t;\n    _1972.x = _812.x;\n    _1972.y = _812.y;\n    _1972.z = _812.z;\n    base_t = _1972;\n    vec4 _827 = (_1972 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1904 = i.world_normal;\n    vec2 _1927 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _849 = dFdx(i.uv);\n        vec2 _853 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _849;\n            vec2 param_26 = _853;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _849;\n            vec2 param_32 = _853;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _892 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _849;\n            vec2 param_36 = _853;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _903 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _892.xy, _892.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _903.xy, _903.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _962 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_962 * 2.0) - vec3(1.0);\n        bool _969 = fa_mesh_fs_params[58].w > 0.5;\n        bool _976;\n        if (_969)\n        {\n            _976 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _976 = _969;\n        }\n        if (_976)\n        {\n            _1927 = m.xy;\n        }\n        else\n        {\n            vec3 _985 = m;\n            vec2 _987 = _985.xy * fa_mesh_fs_params[6].x;\n            vec3 _1981 = _985;\n            _1981.x = _987.x;\n            _1981.y = _987.y;\n            m = _1981;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1981;\n            _1904 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _1001 = dFdx(i.uv);\n    vec2 _1005 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _1001;\n        vec2 param_51 = _1005;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _1001;\n        vec2 param_57 = _1005;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1044 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _1001;\n        vec2 param_61 = _1005;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1055 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1044.xy, _1044.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1055.xy, _1055.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1113 = fa_tex_fix(param_69, param_70);\n    vec4 _1985 = mrt;\n    _1985.x = _1113.x;\n    _1985.y = _1113.y;\n    _1985.z = _1113.z;\n    mrt = _1985;\n    vec2 _1139 = dFdx(i.uv);\n    vec2 _1143 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1139;\n        vec2 param_74 = _1143;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1139;\n        vec2 param_80 = _1143;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1182 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1139;\n        vec2 param_84 = _1143;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1193 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1182.xy, _1182.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1193.xy, _1193.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1253 = fa_tex_fix(param_92, param_93);\n    vec2 _1265 = dFdx(i.uv);\n    vec2 _1269 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1265;\n        vec2 param_97 = _1269;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1265;\n        vec2 param_103 = _1269;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1308 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1265;\n        vec2 param_107 = _1269;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1319 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1308.xy, _1308.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1319.xy, _1319.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1389 = fa_tex_fix(param_115, param_116);\n    float _1909 = fa_mesh_fs_params[20].x;\n    float _1910 = fa_mesh_fs_params[20].y;\n    float _1913 = fa_mesh_fs_params[20].z;\n    float _1912 = fa_mesh_fs_params[21].w;\n    float _1915 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1909 *= _1253.y;\n            _1910 *= _1253.z;\n            _1912 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1913 *= mrt.x;\n            _1915 *= mrt.w;\n        }\n    }\n    return Surface(_827.xyz, _827.w, _1904, clamp(fa_mesh_fs_params[5].x * _1113.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1113.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1253.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1389), _1909, _1910, fa_mesh_fs_params[21].xyz, _1912, _1913, fa_mesh_fs_params[20].w, _1915, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1927);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_water_see = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1775 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1775 = -_1775;\n    }\n    vec2 param = fa_uv;\n    vec2 _1557 = fa_retro_uv(param);\n    bool _1565 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1573;\n    if (_1565)\n    {\n        _1573 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1573 = _1565;\n    }\n    vec4 _1574;\n    if (_1573)\n    {\n        _1574 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1574 = fa_mesh_fs_params[0];\n    }\n    vec3 _1587 = normalize(_1574.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1775, fa_world_tangent, _1557, fa_vertex_color, _1587, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1775, fa_world_tangent, _1557, fa_vertex_color, _1587, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1602 = normalize(param_3.normal);\n    vec3 _1617 = normalize(vec3(dot(fa_pre_r0, _1602), dot(fa_pre_r1, _1602), dot(fa_pre_r2, _1602)));\n    float _1629 = _1617.z;\n    vec2 e = _1617.xy / vec2((abs(_1617.x) + abs(_1617.y)) + abs(_1629));\n    if (_1629 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1672 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1679;\n    if (_1672)\n    {\n        _1679 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1679 = _1672;\n    }\n    if (_1679)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_663",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_663",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_663",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_663",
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
