{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "0f54529f7289284eac8dc4c0e6a5a488a17b7dde99e3d96f6d02e2dfbcb98e20",
  "slang": "glsl430",
  "params": [
    "amount",
    "dx",
    "dy"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nuniform vec4 vs_params[6];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _174 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _174;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nuniform vec4 fa_material[3];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 8) uniform sampler2D fa_scene_tex_light_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nint fa_fx_mask;\nfloat fa_fx_grain;\nfloat fa_fx_time;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1130 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1140 = _1130 + vec3(dot(_1130, _1130.yzx + vec3(33.3300018310546875)));\n    return fract((_1140.x + _1140.y) * _1140.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1224 = int(fa_fx_v + 0.5);\n    int t = _1224;\n    int param = _1224;\n    vec4 _1228 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    vec4 _1233 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    vec4 _1238 = fa_fx_texel(param_2);\n    t += 3;\n    int _1245 = int(_1228.x + 0.5);\n    fa_fx_mask = _1245;\n    fa_fx_grain = _1228.z;\n    fa_fx_time = _1228.w;\n    fa_fx_upp = _1238.xy;\n    vec2 cell = vec2(0.0);\n    vec2 _1263 = _1233.xy;\n    vec2 lo = _1263;\n    vec2 _1266 = _1233.zw;\n    vec2 hi = _1266;\n    if (_1228.y > 0.5)\n    {\n        vec2 _1281 = floor(((uv - _1263) / _1266) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1281;\n        vec2 _1288 = _1263 + (_1281 * _1266);\n        lo = _1288;\n        hi = _1288 + _1238.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1245 & 1) != 0)\n    {\n        int param_3 = t;\n        fa_fx_outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    if ((_1245 & 2) != 0)\n    {\n        int param_5 = t;\n        fa_fx_inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1245 & 4) != 0)\n    {\n        int param_7 = t;\n        fa_fx_flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    if ((_1245 & 8) != 0)\n    {\n        int param_8 = t;\n        fa_fx_shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    if ((_1245 & 16) != 0)\n    {\n        int param_10 = t;\n        fa_fx_glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1245 & 32) != 0)\n    {\n        int param_12 = t;\n        fa_fx_dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1245 & 64) != 0)\n    {\n        int param_14 = t;\n        fa_fx_burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    if ((_1245 & 128) != 0)\n    {\n        int param_17 = t;\n        fa_fx_shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1436 = (_1245 & 256) != 0;\n    if (_1436)\n    {\n        int param_19 = t;\n        fa_fx_glitch = fa_fx_texel(param_19);\n        t++;\n    }\n    if ((_1245 & 512) != 0)\n    {\n        int param_20 = t;\n        fa_fx_split = fa_fx_texel(param_20);\n        t++;\n    }\n    bool _1460 = (_1245 & 1024) != 0;\n    if (_1460)\n    {\n        int param_21 = t;\n        fa_fx_wave = fa_fx_texel(param_21);\n        t++;\n    }\n    bool _1472 = (_1245 & 2048) != 0;\n    if (_1472)\n    {\n        int param_22 = t;\n        fa_fx_wob = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1484 = (_1245 & 4096) != 0;\n    if (_1484)\n    {\n        int param_23 = t;\n        fa_fx_pix = fa_fx_texel(param_23);\n        t++;\n    }\n    if ((_1245 & 8192) != 0)\n    {\n        int param_24 = t;\n        fa_fx_hue = fa_fx_texel(param_24);\n        t++;\n    }\n    if ((_1245 & 16384) != 0)\n    {\n        int param_25 = t;\n        fa_fx_pal_h = fa_fx_texel(param_25);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1245 & 32768) != 0)\n    {\n        int param_26 = t;\n        fa_fx_holo_a = fa_fx_texel(param_26);\n        int param_27 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_27);\n        t += 2;\n    }\n    if ((_1245 & 65536) != 0)\n    {\n        int param_28 = t;\n        fa_fx_grad_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    bool _1563 = (_1245 & 131072) != 0;\n    if (_1563)\n    {\n        int param_30 = t;\n        fa_fx_wind = fa_fx_texel(param_30);\n        t++;\n    }\n    if ((_1245 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1592 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1472)\n        {\n            float _1610 = 1.0 + (fa_fx_wob.x * sin((6.283185482025146484375 * fa_fx_wob.y) * fa_fx_time));\n            vec2 _1615 = (lo + hi) * 0.5;\n            p = _1615 + ((p - _1615) * vec2(1.0 / _1610, _1610));\n        }\n        if (_1563)\n        {\n            float _1635;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1635 = 1.0 - _1592.y;\n            }\n            else\n            {\n                _1635 = _1592.y;\n            }\n            float _1645 = clamp(_1635, 0.0, 1.0);\n            vec2 _4485 = p;\n            _4485.x = _4485.x - (((((fa_fx_wind.x * sin(((6.283185482025146484375 * fa_fx_wind.y) * fa_fx_time) + (world_xy.x * 0.0500000007450580596923828125))) + fa_fx_wind.z) * _1645) * _1645) * fa_fx_upp.x);\n            p = _4485;\n        }\n        if (_1460)\n        {\n            vec2 _1686 = (p - lo) / fa_fx_upp;\n            float _1691 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1697 = (6.283185482025146484375 * fa_fx_wave.w) * fa_fx_time;\n            p += (vec2(fa_fx_wave.x * sin((_1686.y * _1691) + _1697), fa_fx_wave.y * sin((_1686.x * _1691) + _1697)) * fa_fx_upp);\n        }\n        if (_1436)\n        {\n            float _1742 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            float _1749 = mod(floor(fa_fx_time * fa_fx_glitch.w), 1024.0);\n            vec2 param_31 = vec2(_1742, _1749);\n            vec2 param_32 = vec2(_1742 + 37.0, _1749 + 11.0);\n            if (fa_fx_hash(param_31) < fa_fx_glitch.x)\n            {\n                vec2 _4494 = p;\n                _4494.x = _4494.x + ((((fa_fx_hash(param_32) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4494;\n            }\n        }\n        if (_1484)\n        {\n            vec2 _1795 = (p - lo) / fa_fx_upp;\n            vec2 _1801 = (hi - lo) / fa_fx_upp;\n            vec2 _1820 = lo + ((floor((floor(_1795 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1823 = _1795.x;\n            bool _1824 = _1823 >= 0.0;\n            bool _1830;\n            if (_1824)\n            {\n                _1830 = _1795.y >= 0.0;\n            }\n            else\n            {\n                _1830 = _1824;\n            }\n            bool _1838;\n            if (_1830)\n            {\n                _1838 = _1823 <= _1801.x;\n            }\n            else\n            {\n                _1838 = _1830;\n            }\n            bool _1846;\n            if (_1838)\n            {\n                _1846 = _1795.y <= _1801.y;\n            }\n            else\n            {\n                _1846 = _1838;\n            }\n            vec2 _1848;\n            if (_1846)\n            {\n                vec2 _1854 = fa_fx_upp * 0.5;\n                _1848 = clamp(_1820, lo + _1854, hi - _1854);\n            }\n            else\n            {\n                _1848 = _1820;\n            }\n            p = _1848;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _690 = fa_linear_to_srgb(param);\n        c = _690;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _698 = fa_srgb_to_linear(param_1);\n            c = _698;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1870 = textureLod(tex_smp, p, 0.0);\n    vec3 param = _1870.xyz;\n    float param_1 = xform.y;\n    vec3 _1877 = fa_tex_fix(param, param_1);\n    return vec4(_1877, _1870.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1889 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1895 = _1889.x;\n    bool _1897 = p.x >= (fa_fx_lo.x - _1895);\n    bool _1908;\n    if (_1897)\n    {\n        _1908 = p.y >= (fa_fx_lo.y - _1889.y);\n    }\n    else\n    {\n        _1908 = _1897;\n    }\n    bool _1919;\n    if (_1908)\n    {\n        _1919 = p.x <= (fa_fx_hi.x + _1895);\n    }\n    else\n    {\n        _1919 = _1908;\n    }\n    bool _1930;\n    if (_1919)\n    {\n        _1930 = p.y <= (fa_fx_hi.y + _1889.y);\n    }\n    else\n    {\n        _1930 = _1919;\n    }\n    return _1930;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _735 = fa_srgb_to_linear(param);\n        c = _735;\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4508 = t;\n        _4508.w = 0.0;\n        t = _4508;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _1957 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _1961 = fa_fx_p - _1957;\n        vec2 param_2 = _1961;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _1967 = fa_fx_p + _1957;\n        vec2 param_3 = _1967;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _1961;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4510 = tr;\n            _4510.w = 0.0;\n            tr = _4510;\n        }\n        vec2 param_5 = _1967;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4512 = tb;\n            _4512.w = 0.0;\n            tb = _4512;\n        }\n        float _1996 = max(t.w, max(tr.w, tb.w));\n        vec3 _2017;\n        if (_1996 > 9.9999997473787516355514526367188e-06)\n        {\n            _2017 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_1996);\n        }\n        else\n        {\n            _2017 = t.xyz;\n        }\n        t = vec4(_2017, _1996);\n    }\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _2042;\n        if (xform.x > 0.5)\n        {\n            vec3 param_6 = max(t.xyz, vec3(0.0));\n            vec3 _2049 = fa_linear_to_srgb(param_6);\n            _2042 = _2049;\n        }\n        else\n        {\n            _2042 = t.xyz;\n        }\n        vec3 res = t.xyz;\n        int _2064 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2064; i++)\n        {\n            int param_7 = fa_fx_pal_t + (2 * i);\n            int param_8 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2088 = fa_fx_texel(param_8);\n            vec3 param_9 = _2088.xyz;\n            vec3 _2103 = scene_rgb(param_9);\n            res = mix(res, _2103, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2042, fa_fx_texel(param_7).xyz))) * _2088.w) * fa_fx_pal_h.x));\n        }\n        vec4 _4524 = t;\n        _4524.x = res.x;\n        _4524.y = res.y;\n        _4524.z = res.z;\n        t = _4524;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        vec4 _2130 = t;\n        vec3 _2153 = ((_2130.xyz * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), _2130.xyz) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), _2130.xyz) * (1.0 - fa_fx_hue.x)));\n        vec4 _4531 = _2130;\n        _4531.x = _2153.x;\n        _4531.y = _2153.y;\n        _4531.z = _2153.z;\n        t = _4531;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _709 = texture(tex_smp, p);\n    vec3 param = _709.xyz;\n    float param_1 = xform.y;\n    vec3 _719 = fa_tex_fix(param, param_1);\n    return vec4(_719, _709.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2165;\n    if (fa_fx_v > 0.5)\n    {\n        _2165 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2165 = tex_color(param);\n    }\n    return _2165;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _2983 = (world_xy * quad_fs_params[99].xy) + quad_fs_params[99].zw;\n    vec4 _2990 = textureLod(fx_gi_tex_light_smp, _2983, 0.0);\n    float _2993 = _2983.x;\n    bool _2994 = _2993 >= 0.0;\n    bool _3000;\n    if (_2994)\n    {\n        _3000 = _2983.y >= 0.0;\n    }\n    else\n    {\n        _3000 = _2994;\n    }\n    bool _3006;\n    if (_3000)\n    {\n        _3006 = _2993 <= 1.0;\n    }\n    else\n    {\n        _3006 = _3000;\n    }\n    bool _3012;\n    if (_3006)\n    {\n        _3012 = _2983.y <= 1.0;\n    }\n    else\n    {\n        _3012 = _3006;\n    }\n    bool _3019;\n    if (_3012)\n    {\n        _3019 = _2990.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3019 = _3012;\n    }\n    vec3 _3020;\n    if (_3019)\n    {\n        _3020 = (_2990.xyz / vec3(_2990.w)) * quad_fs_params[100].x;\n    }\n    else\n    {\n        _3020 = vec3(0.0);\n    }\n    return _3020;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _200 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_200.x * 255.0) + 0.5) * 256.0) + floor((_200.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _302 = floor(tt);\n    float _312 = _302 - (1024.0 * floor(_302 * 0.0009765625));\n    float _315 = _312 + 1.0;\n    float i1 = _315;\n    if (_315 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _312;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _302);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _352 = length(d);\n    float result = 1.0;\n    if (_352 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _363 = atan(d.y, d.x);\n        float a = _363;\n        float _366;\n        if (_363 < 0.0)\n        {\n            _366 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _366 = a;\n        }\n        a = _366;\n        float _376 = _366 * 162.9746551513671875;\n        float _385 = min((size * 10.0) / _352, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _411 = floor(_376 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _385));\n            float param = v;\n            float param_1 = _411 - (1024.0 * floor(_411 * 0.0009765625));\n            float _425 = shadow_texel(param, param_1) * radius;\n            if (_425 < _352)\n            {\n                sum += _425;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _457 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _352)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _475 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _481 = 1.0 - (0.800000011920928955078125 * abs(_475));\n                float param_2 = v;\n                float param_3 = _376 + (_475 * _457);\n                float param_4 = _352;\n                float param_5 = radius;\n                acc += (_481 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _481;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _224 = length(d);\n    if (_224 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _237 = atan(d.y, d.x);\n    float a = _237;\n    float _240;\n    if (_237 < 0.0)\n    {\n        _240 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _240 = a;\n    }\n    a = _240;\n    float _252 = _240 * 162.9746551513671875;\n    float _257 = min(floor(_252), 1023.0);\n    float _264 = _257 + 1.0;\n    float i1 = _264;\n    if (_264 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _257;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _224) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _224) + 0.5, 0.0, 1.0), _252 - _257);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _562 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _566 = _562.x + 0.5;\n    vec2 c = vec2(_566, 0.5 - _562.y);\n    bool _574 = _566 >= 0.0;\n    bool _580;\n    if (_574)\n    {\n        _580 = c.x <= 1.0;\n    }\n    else\n    {\n        _580 = _574;\n    }\n    bool _586;\n    if (_580)\n    {\n        _586 = c.y >= 0.0;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y <= 1.0;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    vec2 _594 = c;\n    vec2 _599 = clamp(_594, vec2(0.001953125), vec2(0.998046875));\n    c = _599;\n    return vec3(cell.x + (_599.x * cell.w), cell.y + (_599.y * cell.z), float(_592));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 63].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 63];\n    vec4 param_1 = quad_fs_params[i * 1 + 79];\n    vec2 param_2 = d;\n    vec3 _2958 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _2958.xy, 0.0);\n    return cookie_value(param_3) * _2958.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3042 = quad_fs_params[0].y > 0.5;\n    if (_3042)\n    {\n        vec3 param = texture(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw).xyz;\n        float param_1 = xform.z;\n        vec3 _3066 = fa_tex_fix(param, param_1);\n        vec3 _3069 = (_3066 * 2.0) - vec3(1.0);\n        float _3076 = cos(params.y);\n        float _3078 = sin(params.y);\n        n = normalize(vec3((vec2(_3076, _3078) * _3069.x) + ((vec2(-_3078, _3076) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3069.y), max(_3069.z, 0.0500000007450580596923828125)));\n    }\n    bool _3111 = !_3042;\n    bool _3117;\n    if (_3111)\n    {\n        _3117 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3117 = _3111;\n    }\n    vec3 _3120;\n    if (_3117)\n    {\n        _3120 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3120 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3120;\n    if (quad_fs_params[100].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3145;\n    if (_3117)\n    {\n        _3145 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3145 = _3117;\n    }\n    if (_3145)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3271;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3182;\n        if (!_3117)\n        {\n            _3182 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3182 = _3117;\n        }\n        if (_3182)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3208 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3208) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3227 = vec3(_3208, quad_fs_params[i * 1 + 5].z);\n            l = _3227 / vec3(max(length(_3227), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3208;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3208;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3042)\n        {\n            _3271 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3271 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3271));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3521 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3525 = uv * _3521;\n    float _3531 = _3521.x;\n    float _3533 = _3521.y;\n    float _3535 = clamp(shape_rs.x, 0.0, min(_3531, _3533));\n    vec2 _3546 = (abs(_3525) - _3521) + vec2(_3535);\n    float d = (length(max(_3546, vec2(0.0))) + min(max(_3546.x, _3546.y), 0.0)) - _3535;\n    float ax = params.y;\n    bool _3567 = params.y > 15.0;\n    if (_3567)\n    {\n        ax -= 20.0;\n    }\n    float _3578;\n    if (ax <= (-1.5))\n    {\n        _3578 = (-2.0) - ax;\n    }\n    else\n    {\n        _3578 = 0.0;\n    }\n    if (_3578 > 0.0)\n    {\n        float _3592 = _3578 * 0.5;\n        d = abs(d + _3592) - _3592;\n    }\n    float _3600 = fwidth(d);\n    float _3601 = max(_3600, 9.9999997473787516355514526367188e-05);\n    float _3611 = clamp(0.5 - (d / max(shape_rs.y, _3601)), 0.0, 1.0);\n    float _3616;\n    if (shape_rs.y > _3601)\n    {\n        _3616 = (_3611 * _3611) * (3.0 - (2.0 * _3611));\n    }\n    else\n    {\n        _3616 = _3611;\n    }\n    vec4 c = color;\n    bool _3636 = (_3578 <= 0.0) && (ax > (-0.5));\n    if (_3636)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3650 = cos(ax);\n            float _3652 = sin(ax);\n            g = ((dot(_3525, vec2(_3650, _3652)) / max((abs(_3650) * _3531) + (abs(_3652) * _3533), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3567)\n        {\n            vec4 _3695 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3695;\n            vec3 param = _3695.xyz;\n            float param_1 = xform.y;\n            vec3 _3702 = fa_tex_fix(param, param_1);\n            vec4 _4595 = c;\n            _4595.x = _3702.x;\n            _4595.y = _3702.y;\n            _4595.z = _3702.z;\n            c = _4595;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3714 = scene_rgb(param_2);\n            vec4 _3739 = mix(vec4(color.xyz * color.w, color.w), vec4(_3714 * color2.w, color2.w), vec4(g));\n            float _3741 = _3739.w;\n            vec3 _3743;\n            if (_3741 > 9.9999997473787516355514526367188e-06)\n            {\n                _3743 = _3739.xyz / vec3(_3741);\n            }\n            else\n            {\n                _3743 = color.xyz;\n            }\n            c = vec4(_3743, _3741);\n        }\n    }\n    vec4 _4604 = c;\n    _4604.w = _4604.w * _3616;\n    c = _4604;\n    if (_3636 || (shape_rs.y > 0.0))\n    {\n        float _3784 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3793 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3793 + vec3(_3784 * 0.0039215688593685626983642578125);\n            vec3 _3799 = fa_srgb_to_linear(param_4);\n            vec4 _4607 = c;\n            _4607.x = _3799.x;\n            _4607.y = _3799.y;\n            _4607.z = _3799.z;\n            c = _4607;\n        }\n        else\n        {\n            vec4 _3809 = c;\n            vec3 _3812 = _3809.xyz + vec3(_3784 * 0.0039215688593685626983642578125);\n            vec4 _4614 = _3809;\n            _4614.x = _3812.x;\n            _4614.y = _3812.y;\n            _4614.z = _3812.z;\n            c = _4614;\n        }\n        vec4 _4619 = c;\n        _4619.w = clamp(_4619.w + ((_3784 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4619.w)), 0.0, 1.0);\n        c = _4619;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3308 = vec2(quad_fs_params[62].x, 0.0);\n    vec4 _3310 = texture(tex_smp, fa_fx_p - _3308);\n    float _3311 = _3310.w;\n    vec4 _3321 = texture(tex_smp, fa_fx_p + _3308);\n    float _3322 = _3321.w;\n    vec2 _3330 = vec2(0.0, quad_fs_params[62].y);\n    vec4 _3332 = texture(tex_smp, fa_fx_p - _3330);\n    float _3333 = _3332.w;\n    vec4 _3343 = texture(tex_smp, fa_fx_p + _3330);\n    float _3344 = _3343.w;\n    float _3359 = _3311 - _3322;\n    float _3362 = _3344 - _3333;\n    float _3372 = cos(params.y);\n    float _3374 = sin(params.y);\n    vec2 _3400 = ((vec2(_3372, _3374) * _3359) + ((vec2(-_3374, _3372) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3362)) / vec2(max(length(vec2(_3359, _3362)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3446 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3449 = length(_3446);\n            att = pow(clamp(1.0 - (_3449 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3446 / vec2(max(_3449, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3446;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3446;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3400, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[61].xyz) * (a0 * (1.0 - min(min(_3311, _3322), min(_3333, _3344))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _799 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _803 = _799.y;\n    return vec2(_799.x, mix(_803, 1.0 - _803, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _839 = base_mode < 0.5;\n    bool _850;\n    if (!_839)\n    {\n        _850 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _850 = _839;\n    }\n    float _851;\n    if (_850)\n    {\n        _851 = shape_half.x;\n    }\n    else\n    {\n        _851 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _851);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_scene_color(vec2 uv_1)\n{\n    if (quad_fs_params[95].x <= 0.0)\n    {\n        return vec4(0.0);\n    }\n    vec2 _768 = (uv_1 * quad_fs_params[95].xy) + quad_fs_params[95].zw;\n    float _770 = _768.y;\n    _768.y = mix(_770, 1.0 - _770, quad_fs_params[58].z);\n    return textureLod(fa_scene_tex_light_smp, clamp(_768, vec2(0.0), vec2(1.0)), 0.0);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec2 param = i.screen_uv + vec2(fa_material[1].x, fa_material[2].x);\n    s.color = vec4(mix(s.color.xyz, fa_scene_color(param).xyz, vec3(fa_material[0].x)), s.color.w);\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    bool _925 = p.x >= lo.x;\n    bool _933;\n    if (_925)\n    {\n        _933 = p.y >= lo.y;\n    }\n    else\n    {\n        _933 = _925;\n    }\n    bool _941;\n    if (_933)\n    {\n        _941 = p.x <= hi.x;\n    }\n    else\n    {\n        _941 = _933;\n    }\n    bool _949;\n    if (_941)\n    {\n        _949 = p.y <= hi.y;\n    }\n    else\n    {\n        _949 = _941;\n    }\n    return _949 ? textureLod(tex_smp, clamp(p, lo, hi), 0.0).w : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1154 = floor(p);\n    vec2 _1157 = fract(p);\n    vec2 _1166 = (_1157 * _1157) * (vec2(3.0) - (_1157 * 2.0));\n    vec2 param = _1154;\n    vec2 param_1 = _1154 + vec2(1.0, 0.0);\n    float _1177 = _1166.x;\n    vec2 param_2 = _1154 + vec2(0.0, 1.0);\n    vec2 param_3 = _1154 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1177), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1177), _1166.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _958 = float((i % 3) - 1);\n    vec2 d = vec2(_958, float((i / 3) - 1));\n    bool _966 = _958 != 0.0;\n    bool _972;\n    if (_966)\n    {\n        _972 = d.y != 0.0;\n    }\n    else\n    {\n        _972 = _966;\n    }\n    if (_972 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1034;\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1003 = (w * float(k)) / float(rings);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1003;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1003) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1032 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1034 = min(m, _1032);\n            }\n            else\n            {\n                _1034 = max(m, _1032);\n            }\n            m = _1034;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1055 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1071 = (radius * float(k)) / _1055;\n        float _1078 = 1.0 - (float(k - 1) / _1055);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1071) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1078 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1055 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2189 = fa_fx_p - fa_fx_lo;\n    vec2 _2194 = _2189 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2198 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2199 = fa_fx_lo - _2198;\n    vec2 _2204 = fa_fx_hi + _2198;\n    bool _2212 = fa_fx_p.x >= _2199.x;\n    bool _2220;\n    if (_2212)\n    {\n        _2220 = fa_fx_p.y >= _2199.y;\n    }\n    else\n    {\n        _2220 = _2212;\n    }\n    bool _2228;\n    if (_2220)\n    {\n        _2228 = fa_fx_p.x <= _2204.x;\n    }\n    else\n    {\n        _2228 = _2220;\n    }\n    bool _2236;\n    if (_2228)\n    {\n        _2236 = fa_fx_p.y <= _2204.y;\n    }\n    else\n    {\n        _2236 = _2228;\n    }\n    bool inside = _2236;\n    bool _2238 = !_2236;\n    bool _2244;\n    if (_2238)\n    {\n        _2244 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2244 = _2238;\n    }\n    if (_2244)\n    {\n        vec2 _2251 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2251;\n        bool _2256 = fa_fx_in(param);\n        bool _2265;\n        if (!_2256)\n        {\n            vec2 param_1 = fa_fx_p + _2251;\n            _2265 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2265 = _2256;\n        }\n        inside = _2265;\n    }\n    float _2268;\n    if (inside)\n    {\n        _2268 = c.w;\n    }\n    else\n    {\n        _2268 = 0.0;\n    }\n    float alpha = _2268;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2199;\n    vec2 param_4 = _2204;\n    float _2285 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2189) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2328 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2335 = smoothstep(_2328, _2328 + 0.0199999995529651641845703125, n);\n        float _2339 = _2328 + fa_fx_dis_b.x;\n        alpha *= _2335;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2359 = scene_rgb(param_6);\n        rgb = mix(rgb, _2359, vec3(((1.0 - smoothstep(_2339, _2339 + 0.0199999995529651641845703125, n)) * _2335) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2398 = ((dot(_2194 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2409 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2415 = smoothstep(_2409, _2409 + 0.0199999995529651641845703125, _2398);\n        float _2419 = _2409 + fa_fx_burn_c.x;\n        alpha *= _2415;\n        vec3 _2458 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2462 = scene_rgb(param_7);\n        vec3 _2465 = mix(_2458, _2462, vec3((((1.0 - smoothstep(_2419, _2419 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2398)) * _2415) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2465;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2470 = scene_rgb(param_8);\n        rgb = mix(_2465, _2470, vec3(((1.0 - smoothstep(_2419, _2419 + 0.0199999995529651641845703125, _2398)) * _2415) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if ((fa_fx_mask & 65536) != 0)\n    {\n        float _2487 = cos(fa_fx_grad_b.w);\n        float _2490 = sin(fa_fx_grad_b.w);\n        vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2194 - vec2(0.5), vec2(_2487, _2490)) / ((abs(_2487) + abs(_2490)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n        vec3 _2518 = scene_rgb(param_9);\n        rgb = mix(rgb, _2518, vec3(fa_fx_grad_a.w));\n    }\n    if ((fa_fx_mask & 32768) != 0)\n    {\n        float _2555 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + (fa_fx_holo_b.z * fa_fx_time)));\n        vec2 param_10 = vec2(mod(floor(fa_fx_time * 24.0), 1024.0), 7.0);\n        vec3 param_11 = fa_fx_holo_a.xyz;\n        vec3 _2574 = scene_rgb(param_11);\n        rgb = mix(rgb, ((_2574 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2555))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n        alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2555), fa_fx_holo_a.w);\n    }\n    if ((fa_fx_mask & 2) != 0)\n    {\n        vec2 param_12 = fa_fx_p;\n        vec2 param_13 = _2199;\n        vec2 param_14 = _2204;\n        vec2 param_15 = fa_fx_upp;\n        float param_16 = fa_fx_inner_b.x;\n        int param_17 = int(fa_fx_inner_b.y + 0.5);\n        bool param_18 = true;\n        vec3 param_19 = fa_fx_inner_a.xyz;\n        vec3 _2633 = scene_rgb(param_19);\n        rgb = mix(rgb, _2633, vec3((_2285 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n    }\n    if ((fa_fx_mask & 4) != 0)\n    {\n        vec3 param_20 = fa_fx_flash_a.xyz;\n        vec3 _2652 = scene_rgb(param_20);\n        rgb = mix(rgb, _2652, vec3(fa_fx_flash_a.w));\n    }\n    if ((fa_fx_mask & 8) != 0)\n    {\n        float _2685 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n        float _2691 = 0.5 * _2685;\n        vec3 param_21 = fa_fx_shine_a.xyz;\n        vec3 _2709 = scene_rgb(param_21);\n        rgb = mix(rgb, _2709, vec3((1.0 - smoothstep(0.0, _2691, abs(((dot(_2194 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2685, 1.0 + _2691, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n    }\n    float _2720 = color.w * fade;\n    vec4 acc = vec4(0.0);\n    if ((fa_fx_mask & 128) != 0)\n    {\n        int _2739 = int(fa_fx_shad_b.w + 0.5);\n        vec2 _2743 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n        vec2 param_22 = _2743;\n        vec2 param_23 = _2199;\n        vec2 param_24 = _2204;\n        float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n        for (int i = 0; i < _2739; i++)\n        {\n            int param_25 = i + (i / 4);\n            float param_26 = 99.0;\n            vec2 param_27 = _2743 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n            vec2 param_28 = _2199;\n            vec2 param_29 = _2204;\n            s += fa_fx_a(param_27, param_28, param_29);\n        }\n        float _2795 = ((s / (2.0 + float(_2739))) * fa_fx_shad_a.w) * _2720;\n        vec3 param_30 = fa_fx_shad_a.xyz;\n        vec3 _2799 = scene_rgb(param_30);\n        acc = vec4(_2799 * _2795, _2795);\n    }\n    if ((fa_fx_mask & 16) != 0)\n    {\n        vec2 param_31 = fa_fx_p;\n        vec2 param_32 = _2199;\n        vec2 param_33 = _2204;\n        vec2 param_34 = fa_fx_upp;\n        float param_35 = fa_fx_glow_b.x;\n        int param_36 = int(fa_fx_glow_b.y + 0.5);\n        float _2835 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2720;\n        vec3 param_37 = fa_fx_glow_a.xyz;\n        vec3 _2839 = scene_rgb(param_37);\n        acc = vec4(_2839 * _2835, _2835) + (acc * (1.0 - _2835));\n    }\n    if ((fa_fx_mask & 1) != 0)\n    {\n        vec2 param_38 = fa_fx_p;\n        vec2 param_39 = _2199;\n        vec2 param_40 = _2204;\n        vec2 param_41 = fa_fx_upp;\n        float param_42 = fa_fx_outl_b.x;\n        int param_43 = int(fa_fx_outl_b.y + 0.5);\n        bool param_44 = false;\n        float _2884 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2285)) * fa_fx_outl_a.w) * _2720;\n        vec3 param_45 = fa_fx_outl_a.xyz;\n        vec3 _2888 = scene_rgb(param_45);\n        acc = vec4(_2888 * _2884, _2884) + (acc * (1.0 - _2884));\n    }\n    vec4 _2909 = acc;\n    vec4 _2913 = vec4(rgb * alpha, alpha) + (_2909 * (1.0 - alpha));\n    acc = _2913;\n    vec3 _2917;\n    if (_2913.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2917 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _2917 = rgb;\n    }\n    return vec4(_2917, acc.w);\n}\n\nvoid main()\n{\n    bool _3834 = fa_fx_v > 0.5;\n    if (_3834)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3846 = params.x > 31.5;\n    if (_3846)\n    {\n        mode -= 32.0;\n    }\n    float _3854 = mode;\n    bool _3856 = _3854 > 15.5;\n    if (_3856)\n    {\n        mode -= 16.0;\n    }\n    float _3864 = mode;\n    bool _3866 = _3864 > 7.5;\n    if (_3866)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3856)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3856)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _3924 = fa_fx_color();\n                vec4 _3926 = _3924 * color;\n                vec4 param_4 = _3926;\n                float param_5 = mode;\n                float _3933 = _3926.w;\n                frag_color = vec4(lit_color(param_4, param_5), _3933);\n                if (quad_fs_params[61].w > 0.5)\n                {\n                    float param_6 = _3933;\n                    float param_7 = mode;\n                    vec4 _3949 = frag_color;\n                    vec3 _3951 = _3949.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _3951.x;\n                    frag_color.y = _3951.y;\n                    frag_color.z = _3951.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                }\n                else\n                {\n                    float _3981 = length(uv);\n                    float _3984 = fwidth(_3981);\n                    float _3985 = max(_3984, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _3981) / _3985) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _3981) / _3985) + 0.5, 0.0, 1.0) * clamp(((_3981 - params.y) / _3985) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4025 = clamp(1.0 - _3981, 0.0, 1.0);\n                            cov = (_4025 * _4025) * (3.0 - (2.0 * _4025));\n                        }\n                    }\n                    vec3 _4034;\n                    if (_3856)\n                    {\n                        vec4 param_8 = color;\n                        float param_9 = 5.0;\n                        _4034 = lit_color(param_8, param_9);\n                    }\n                    else\n                    {\n                        _4034 = color.xyz;\n                    }\n                    frag_color = vec4(_4034, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[59].w > 0.5)\n    {\n        vec3 e = quad_fs_params[59].xyz;\n        if (quad_fs_params[59].w > 1.5)\n        {\n            vec3 param_10 = texture(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[60].xy) + quad_fs_params[60].zw).xyz;\n            float param_11 = quad_fs_params[59].w - 2.0;\n            vec3 _4089 = fa_tex_fix(param_10, param_11);\n            e *= _4089;\n        }\n        vec4 _4093 = frag_color;\n        vec3 _4095 = _4093.xyz + e;\n        frag_color.x = _4095.x;\n        frag_color.y = _4095.y;\n        frag_color.z = _4095.z;\n    }\n    float param_12 = mode;\n    QuadInput _4105 = fa_quad_input(param_12);\n    vec4 _4429 = frag_color;\n    fa_inst_load();\n    QuadInput param_13 = QuadInput(fa_fx_p, _4105.color, _4105.world_pos, _4105.screen_uv, _4105.time, _4105.mode, _4105.custom, _4105.life);\n    QuadSurface param_14 = QuadSurface(_4429);\n    fragment(param_13, param_14);\n    _4429 = param_14.color;\n    frag_color = param_14.color;\n    if (_3834)\n    {\n        vec4 param_15 = frag_color;\n        frag_color = fa_fx_apply(param_15);\n    }\n    if (_3846)\n    {\n        vec4 _4130 = frag_color;\n        vec3 param_16 = color2.xyz;\n        vec3 _4135 = scene_rgb(param_16);\n        vec3 _4139 = mix(_4130.xyz, _4135, vec3(color2.w));\n        frag_color.x = _4139.x;\n        frag_color.y = _4139.y;\n        frag_color.z = _4139.z;\n    }\n    if (_3866)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4162 = quad_fs_params[53].w > 0.0;\n    bool _4170;\n    if (!_4162)\n    {\n        _4170 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4170 = _4162;\n    }\n    if (_4170)\n    {\n        vec3 _4184 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4190 = dot(_4184, quad_fs_params[55].xyz);\n        bool _4194 = quad_fs_params[55].w > 0.5;\n        float _4195;\n        if (_4194)\n        {\n            _4195 = _4190;\n        }\n        else\n        {\n            _4195 = length(_4184);\n        }\n        float _4207 = _4195 - quad_fs_params[54].x;\n        if (_4207 > 0.0)\n        {\n            float _4216 = quad_fs_params[53].w * _4207;\n            float tau = _4216 * _4216;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4232;\n                if (_4194)\n                {\n                    _4232 = world_xy.y - (quad_fs_params[55].y * _4190);\n                }\n                else\n                {\n                    _4232 = quad_fs_params[56].y;\n                }\n                float _4253 = mix(_4232, world_xy.y, clamp(quad_fs_params[54].x / _4195, 0.0, 1.0));\n                float _4257 = world_xy.y - _4253;\n                float _4262 = _4253 - quad_fs_params[54].z;\n                float _4267 = world_xy.y - quad_fs_params[54].z;\n                bool _4270 = _4262 <= 0.0;\n                bool _4271 = !_4270;\n                bool _4277;\n                if (_4271)\n                {\n                    _4277 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4277 = _4270;\n                }\n                float _4278;\n                if (_4277)\n                {\n                    _4278 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4278 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4262, 80.0));\n                }\n                bool _4305;\n                if (_4271)\n                {\n                    _4305 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4305 = _4270;\n                }\n                float _4306;\n                if (_4305)\n                {\n                    _4306 = quad_fs_params[54].y * _4262;\n                }\n                else\n                {\n                    _4306 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4262, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4331 = _4267 <= 0.0;\n                bool _4338;\n                if (!_4331)\n                {\n                    _4338 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4338 = _4331;\n                }\n                float _4339;\n                if (_4338)\n                {\n                    _4339 = quad_fs_params[54].y * _4267;\n                }\n                else\n                {\n                    _4339 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4267, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4366;\n                if (abs(_4257) < 0.001000000047497451305389404296875)\n                {\n                    _4366 = _4278;\n                }\n                else\n                {\n                    _4366 = (_4339 - _4306) / _4257;\n                }\n                tau += (_4207 * max(_4366, 0.0));\n            }\n            vec4 _4389 = frag_color;\n            vec3 _4397 = mix(_4389.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4397.x;\n            frag_color.y = _4397.y;\n            frag_color.z = _4397.z;\n        }\n    }\n}\n\n",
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
            "glsl_name": "position"
          },
          {
            "slot": 1,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "texcoord0"
          },
          {
            "slot": 2,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "color0"
          },
          {
            "slot": 3,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "params0"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "color2_0"
          },
          {
            "slot": 5,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "shape_half0"
          },
          {
            "slot": 6,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "shape_rs0"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 96,
            "struct_name": "vs_params",
            "inst_name": "_68",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 6,
                "offset": 0,
                "glsl_name": "vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1616,
            "struct_name": "quad_fs_params",
            "inst_name": "_748",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 101,
                "offset": 0,
                "glsl_name": "quad_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 48,
            "struct_name": "fa_material",
            "inst_name": "_868",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 3,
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
              "name": "tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 1,
              "stage": "fragment",
              "name": "normal_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 2,
              "stage": "fragment",
              "name": "light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 3,
              "stage": "fragment",
              "name": "shadow_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 12,
              "stage": "fragment",
              "name": "fx_emissive_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 13,
              "stage": "fragment",
              "name": "fx_cookie_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 14,
              "stage": "fragment",
              "name": "fx_gi_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 15,
              "stage": "fragment",
              "name": "fa_scene_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 30,
              "stage": "fragment",
              "name": "fa_fx_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "shadow_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "light_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_fx_smp",
            "sampler_type": "nonfiltering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "fragment",
            "name": "fa_fx_tex_fa_fx_smp",
            "view_name": "fa_fx_tex",
            "sampler_name": "fa_fx_smp",
            "view_slot": 30,
            "sampler_slot": 11,
            "glsl_name": "fa_fx_tex_fa_fx_smp"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "tex_smp",
            "view_name": "tex",
            "sampler_name": "smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "tex_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "normal_tex_smp",
            "view_name": "normal_tex",
            "sampler_name": "smp",
            "view_slot": 1,
            "sampler_slot": 0,
            "glsl_name": "normal_tex_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fx_gi_tex_light_smp",
            "view_name": "fx_gi_tex",
            "sampler_name": "light_smp",
            "view_slot": 14,
            "sampler_slot": 1,
            "glsl_name": "fx_gi_tex_light_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "light_tex_light_smp",
            "view_name": "light_tex",
            "sampler_name": "light_smp",
            "view_slot": 2,
            "sampler_slot": 1,
            "glsl_name": "light_tex_light_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "shadow_tex_shadow_smp",
            "view_name": "shadow_tex",
            "sampler_name": "shadow_smp",
            "view_slot": 3,
            "sampler_slot": 2,
            "glsl_name": "shadow_tex_shadow_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fx_cookie_tex_light_smp",
            "view_name": "fx_cookie_tex",
            "sampler_name": "light_smp",
            "view_slot": 13,
            "sampler_slot": 1,
            "glsl_name": "fx_cookie_tex_light_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fx_emissive_tex_smp",
            "view_name": "fx_emissive_tex",
            "sampler_name": "smp",
            "view_slot": 12,
            "sampler_slot": 0,
            "glsl_name": "fx_emissive_tex_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_scene_tex_light_smp",
            "view_name": "fa_scene_tex",
            "sampler_name": "light_smp",
            "view_slot": 15,
            "sampler_slot": 1,
            "glsl_name": "fa_scene_tex_light_smp"
          }
        ]
      }
    },
    "quad_plain": {
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nuniform vec4 fa_material[3];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D fa_scene_tex_light_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _106 = fa_linear_to_srgb(param);\n        c = _106;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _115 = fa_srgb_to_linear(param_1);\n            c = _115;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _191 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _195 = _191.y;\n    return vec2(_191.x, mix(_195, 1.0 - _195, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _235 = base_mode < 0.5;\n    bool _246;\n    if (!_235)\n    {\n        _246 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _246 = _235;\n    }\n    float _247;\n    if (_246)\n    {\n        _247 = shape_half.x;\n    }\n    else\n    {\n        _247 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _247);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_scene_color(vec2 uv_1)\n{\n    if (quad_fs_params[95].x <= 0.0)\n    {\n        return vec4(0.0);\n    }\n    vec2 _152 = (uv_1 * quad_fs_params[95].xy) + quad_fs_params[95].zw;\n    float _155 = _152.y;\n    _152.y = mix(_155, 1.0 - _155, quad_fs_params[58].z);\n    return textureLod(fa_scene_tex_light_smp, clamp(_152, vec2(0.0), vec2(1.0)), 0.0);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec2 param = i.screen_uv + vec2(fa_material[1].x, fa_material[2].x);\n    s.color = vec4(mix(s.color.xyz, fa_scene_color(param).xyz, vec3(fa_material[0].x)), s.color.w);\n}\n\nvoid main()\n{\n    vec4 _298 = texture(tex_smp, uv);\n    vec3 param = _298.xyz;\n    float param_1 = xform.y;\n    vec3 _309 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_309, _298.w) * color;\n    float param_2 = 0.0;\n    vec4 _363 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_363);\n    fragment(param_3, param_4);\n    _363 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "glsl_name": "position"
          },
          {
            "slot": 1,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "texcoord0"
          },
          {
            "slot": 2,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "color0"
          },
          {
            "slot": 3,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "params0"
          },
          {
            "slot": 4,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "color2_0"
          },
          {
            "slot": 5,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "shape_half0"
          },
          {
            "slot": 6,
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "shape_rs0"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 96,
            "struct_name": "vs_params",
            "inst_name": "_68",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 6,
                "offset": 0,
                "glsl_name": "vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1616,
            "struct_name": "quad_fs_params",
            "inst_name": "_130",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 101,
                "offset": 0,
                "glsl_name": "quad_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 48,
            "struct_name": "fa_material",
            "inst_name": "_265",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 3,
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
              "name": "tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 15,
              "stage": "fragment",
              "name": "fa_scene_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 1,
            "stage": "fragment",
            "name": "light_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 0,
            "stage": "fragment",
            "name": "smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "fragment",
            "name": "tex_smp",
            "view_name": "tex",
            "sampler_name": "smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "tex_smp"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_scene_tex_light_smp",
            "view_name": "fa_scene_tex",
            "sampler_name": "light_smp",
            "view_slot": 15,
            "sampler_slot": 1,
            "glsl_name": "fa_scene_tex_light_smp"
          }
        ]
      },
      "vsFrom": "quad"
    }
  }
}
