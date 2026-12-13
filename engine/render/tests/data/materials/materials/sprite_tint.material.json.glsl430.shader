{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "0f54529f7289284eac8dc4c0e6a5a488a17b7dde99e3d96f6d02e2dfbcb98e20",
  "slang": "glsl430",
  "params": [
    "tint"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nuniform vec4 vs_params[6];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _174 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _174;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nint fa_fx_mask;\nfloat fa_fx_grain;\nfloat fa_fx_time;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1085 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1095 = _1085 + vec3(dot(_1085, _1085.yzx + vec3(33.3300018310546875)));\n    return fract((_1095.x + _1095.y) * _1095.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1180 = int(fa_fx_v + 0.5);\n    int t = _1180;\n    int param = _1180;\n    vec4 _1184 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    vec4 _1189 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    vec4 _1194 = fa_fx_texel(param_2);\n    t += 3;\n    int _1201 = int(_1184.x + 0.5);\n    fa_fx_mask = _1201;\n    fa_fx_grain = _1184.z;\n    fa_fx_time = _1184.w;\n    fa_fx_upp = _1194.xy;\n    vec2 cell = vec2(0.0);\n    vec2 _1220 = _1189.xy;\n    vec2 lo = _1220;\n    vec2 _1223 = _1189.zw;\n    vec2 hi = _1223;\n    if (_1184.y > 0.5)\n    {\n        vec2 _1238 = floor(((uv - _1220) / _1223) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1238;\n        vec2 _1245 = _1220 + (_1238 * _1223);\n        lo = _1245;\n        hi = _1245 + _1194.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1201 & 1) != 0)\n    {\n        int param_3 = t;\n        fa_fx_outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    if ((_1201 & 2) != 0)\n    {\n        int param_5 = t;\n        fa_fx_inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1201 & 4) != 0)\n    {\n        int param_7 = t;\n        fa_fx_flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    if ((_1201 & 8) != 0)\n    {\n        int param_8 = t;\n        fa_fx_shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    if ((_1201 & 16) != 0)\n    {\n        int param_10 = t;\n        fa_fx_glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1201 & 32) != 0)\n    {\n        int param_12 = t;\n        fa_fx_dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1201 & 64) != 0)\n    {\n        int param_14 = t;\n        fa_fx_burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    if ((_1201 & 128) != 0)\n    {\n        int param_17 = t;\n        fa_fx_shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1393 = (_1201 & 256) != 0;\n    if (_1393)\n    {\n        int param_19 = t;\n        fa_fx_glitch = fa_fx_texel(param_19);\n        t++;\n    }\n    if ((_1201 & 512) != 0)\n    {\n        int param_20 = t;\n        fa_fx_split = fa_fx_texel(param_20);\n        t++;\n    }\n    bool _1417 = (_1201 & 1024) != 0;\n    if (_1417)\n    {\n        int param_21 = t;\n        fa_fx_wave = fa_fx_texel(param_21);\n        t++;\n    }\n    bool _1429 = (_1201 & 2048) != 0;\n    if (_1429)\n    {\n        int param_22 = t;\n        fa_fx_wob = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1441 = (_1201 & 4096) != 0;\n    if (_1441)\n    {\n        int param_23 = t;\n        fa_fx_pix = fa_fx_texel(param_23);\n        t++;\n    }\n    if ((_1201 & 8192) != 0)\n    {\n        int param_24 = t;\n        fa_fx_hue = fa_fx_texel(param_24);\n        t++;\n    }\n    if ((_1201 & 16384) != 0)\n    {\n        int param_25 = t;\n        fa_fx_pal_h = fa_fx_texel(param_25);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1201 & 32768) != 0)\n    {\n        int param_26 = t;\n        fa_fx_holo_a = fa_fx_texel(param_26);\n        int param_27 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_27);\n        t += 2;\n    }\n    if ((_1201 & 65536) != 0)\n    {\n        int param_28 = t;\n        fa_fx_grad_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    bool _1520 = (_1201 & 131072) != 0;\n    if (_1520)\n    {\n        int param_30 = t;\n        fa_fx_wind = fa_fx_texel(param_30);\n        t++;\n    }\n    if ((_1201 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1549 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1429)\n        {\n            float _1567 = 1.0 + (fa_fx_wob.x * sin((6.283185482025146484375 * fa_fx_wob.y) * fa_fx_time));\n            vec2 _1572 = (lo + hi) * 0.5;\n            p = _1572 + ((p - _1572) * vec2(1.0 / _1567, _1567));\n        }\n        if (_1520)\n        {\n            float _1592;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1592 = 1.0 - _1549.y;\n            }\n            else\n            {\n                _1592 = _1549.y;\n            }\n            float _1602 = clamp(_1592, 0.0, 1.0);\n            vec2 _4440 = p;\n            _4440.x = _4440.x - (((((fa_fx_wind.x * sin(((6.283185482025146484375 * fa_fx_wind.y) * fa_fx_time) + (world_xy.x * 0.0500000007450580596923828125))) + fa_fx_wind.z) * _1602) * _1602) * fa_fx_upp.x);\n            p = _4440;\n        }\n        if (_1417)\n        {\n            vec2 _1643 = (p - lo) / fa_fx_upp;\n            float _1648 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1654 = (6.283185482025146484375 * fa_fx_wave.w) * fa_fx_time;\n            p += (vec2(fa_fx_wave.x * sin((_1643.y * _1648) + _1654), fa_fx_wave.y * sin((_1643.x * _1648) + _1654)) * fa_fx_upp);\n        }\n        if (_1393)\n        {\n            float _1699 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            float _1706 = mod(floor(fa_fx_time * fa_fx_glitch.w), 1024.0);\n            vec2 param_31 = vec2(_1699, _1706);\n            vec2 param_32 = vec2(_1699 + 37.0, _1706 + 11.0);\n            if (fa_fx_hash(param_31) < fa_fx_glitch.x)\n            {\n                vec2 _4449 = p;\n                _4449.x = _4449.x + ((((fa_fx_hash(param_32) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4449;\n            }\n        }\n        if (_1441)\n        {\n            vec2 _1752 = (p - lo) / fa_fx_upp;\n            vec2 _1758 = (hi - lo) / fa_fx_upp;\n            vec2 _1777 = lo + ((floor((floor(_1752 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1780 = _1752.x;\n            bool _1781 = _1780 >= 0.0;\n            bool _1787;\n            if (_1781)\n            {\n                _1787 = _1752.y >= 0.0;\n            }\n            else\n            {\n                _1787 = _1781;\n            }\n            bool _1795;\n            if (_1787)\n            {\n                _1795 = _1780 <= _1758.x;\n            }\n            else\n            {\n                _1795 = _1787;\n            }\n            bool _1803;\n            if (_1795)\n            {\n                _1803 = _1752.y <= _1758.y;\n            }\n            else\n            {\n                _1803 = _1795;\n            }\n            vec2 _1805;\n            if (_1803)\n            {\n                vec2 _1811 = fa_fx_upp * 0.5;\n                _1805 = clamp(_1777, lo + _1811, hi - _1811);\n            }\n            else\n            {\n                _1805 = _1777;\n            }\n            p = _1805;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _690 = fa_linear_to_srgb(param);\n        c = _690;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _698 = fa_srgb_to_linear(param_1);\n            c = _698;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1827 = textureLod(tex_smp, p, 0.0);\n    vec3 param = _1827.xyz;\n    float param_1 = xform.y;\n    vec3 _1834 = fa_tex_fix(param, param_1);\n    return vec4(_1834, _1827.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1846 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1852 = _1846.x;\n    bool _1854 = p.x >= (fa_fx_lo.x - _1852);\n    bool _1865;\n    if (_1854)\n    {\n        _1865 = p.y >= (fa_fx_lo.y - _1846.y);\n    }\n    else\n    {\n        _1865 = _1854;\n    }\n    bool _1876;\n    if (_1865)\n    {\n        _1876 = p.x <= (fa_fx_hi.x + _1852);\n    }\n    else\n    {\n        _1876 = _1865;\n    }\n    bool _1887;\n    if (_1876)\n    {\n        _1887 = p.y <= (fa_fx_hi.y + _1846.y);\n    }\n    else\n    {\n        _1887 = _1876;\n    }\n    return _1887;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _735 = fa_srgb_to_linear(param);\n        c = _735;\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4463 = t;\n        _4463.w = 0.0;\n        t = _4463;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _1914 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _1918 = fa_fx_p - _1914;\n        vec2 param_2 = _1918;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _1924 = fa_fx_p + _1914;\n        vec2 param_3 = _1924;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _1918;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4465 = tr;\n            _4465.w = 0.0;\n            tr = _4465;\n        }\n        vec2 param_5 = _1924;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4467 = tb;\n            _4467.w = 0.0;\n            tb = _4467;\n        }\n        float _1953 = max(t.w, max(tr.w, tb.w));\n        vec3 _1974;\n        if (_1953 > 9.9999997473787516355514526367188e-06)\n        {\n            _1974 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_1953);\n        }\n        else\n        {\n            _1974 = t.xyz;\n        }\n        t = vec4(_1974, _1953);\n    }\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _1999;\n        if (xform.x > 0.5)\n        {\n            vec3 param_6 = max(t.xyz, vec3(0.0));\n            vec3 _2006 = fa_linear_to_srgb(param_6);\n            _1999 = _2006;\n        }\n        else\n        {\n            _1999 = t.xyz;\n        }\n        vec3 res = t.xyz;\n        int _2021 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2021; i++)\n        {\n            int param_7 = fa_fx_pal_t + (2 * i);\n            int param_8 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2045 = fa_fx_texel(param_8);\n            vec3 param_9 = _2045.xyz;\n            vec3 _2060 = scene_rgb(param_9);\n            res = mix(res, _2060, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1999, fa_fx_texel(param_7).xyz))) * _2045.w) * fa_fx_pal_h.x));\n        }\n        vec4 _4479 = t;\n        _4479.x = res.x;\n        _4479.y = res.y;\n        _4479.z = res.z;\n        t = _4479;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        vec4 _2087 = t;\n        vec3 _2110 = ((_2087.xyz * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), _2087.xyz) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), _2087.xyz) * (1.0 - fa_fx_hue.x)));\n        vec4 _4486 = _2087;\n        _4486.x = _2110.x;\n        _4486.y = _2110.y;\n        _4486.z = _2110.z;\n        t = _4486;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _709 = texture(tex_smp, p);\n    vec3 param = _709.xyz;\n    float param_1 = xform.y;\n    vec3 _719 = fa_tex_fix(param, param_1);\n    return vec4(_719, _709.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2122;\n    if (fa_fx_v > 0.5)\n    {\n        _2122 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2122 = tex_color(param);\n    }\n    return _2122;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _2941 = (world_xy * quad_fs_params[99].xy) + quad_fs_params[99].zw;\n    vec4 _2948 = textureLod(fx_gi_tex_light_smp, _2941, 0.0);\n    float _2951 = _2941.x;\n    bool _2952 = _2951 >= 0.0;\n    bool _2958;\n    if (_2952)\n    {\n        _2958 = _2941.y >= 0.0;\n    }\n    else\n    {\n        _2958 = _2952;\n    }\n    bool _2964;\n    if (_2958)\n    {\n        _2964 = _2951 <= 1.0;\n    }\n    else\n    {\n        _2964 = _2958;\n    }\n    bool _2970;\n    if (_2964)\n    {\n        _2970 = _2941.y <= 1.0;\n    }\n    else\n    {\n        _2970 = _2964;\n    }\n    bool _2977;\n    if (_2970)\n    {\n        _2977 = _2948.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _2977 = _2970;\n    }\n    vec3 _2978;\n    if (_2977)\n    {\n        _2978 = (_2948.xyz / vec3(_2948.w)) * quad_fs_params[100].x;\n    }\n    else\n    {\n        _2978 = vec3(0.0);\n    }\n    return _2978;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _200 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_200.x * 255.0) + 0.5) * 256.0) + floor((_200.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _302 = floor(tt);\n    float _312 = _302 - (1024.0 * floor(_302 * 0.0009765625));\n    float _315 = _312 + 1.0;\n    float i1 = _315;\n    if (_315 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _312;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _302);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _352 = length(d);\n    float result = 1.0;\n    if (_352 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _363 = atan(d.y, d.x);\n        float a = _363;\n        float _366;\n        if (_363 < 0.0)\n        {\n            _366 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _366 = a;\n        }\n        a = _366;\n        float _376 = _366 * 162.9746551513671875;\n        float _385 = min((size * 10.0) / _352, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _411 = floor(_376 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _385));\n            float param = v;\n            float param_1 = _411 - (1024.0 * floor(_411 * 0.0009765625));\n            float _425 = shadow_texel(param, param_1) * radius;\n            if (_425 < _352)\n            {\n                sum += _425;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _457 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _352)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _475 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _481 = 1.0 - (0.800000011920928955078125 * abs(_475));\n                float param_2 = v;\n                float param_3 = _376 + (_475 * _457);\n                float param_4 = _352;\n                float param_5 = radius;\n                acc += (_481 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _481;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _224 = length(d);\n    if (_224 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _237 = atan(d.y, d.x);\n    float a = _237;\n    float _240;\n    if (_237 < 0.0)\n    {\n        _240 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _240 = a;\n    }\n    a = _240;\n    float _252 = _240 * 162.9746551513671875;\n    float _257 = min(floor(_252), 1023.0);\n    float _264 = _257 + 1.0;\n    float i1 = _264;\n    if (_264 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _257;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _224) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _224) + 0.5, 0.0, 1.0), _252 - _257);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _562 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _566 = _562.x + 0.5;\n    vec2 c = vec2(_566, 0.5 - _562.y);\n    bool _574 = _566 >= 0.0;\n    bool _580;\n    if (_574)\n    {\n        _580 = c.x <= 1.0;\n    }\n    else\n    {\n        _580 = _574;\n    }\n    bool _586;\n    if (_580)\n    {\n        _586 = c.y >= 0.0;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y <= 1.0;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    vec2 _594 = c;\n    vec2 _599 = clamp(_594, vec2(0.001953125), vec2(0.998046875));\n    c = _599;\n    return vec3(cell.x + (_599.x * cell.w), cell.y + (_599.y * cell.z), float(_592));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 63].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 63];\n    vec4 param_1 = quad_fs_params[i * 1 + 79];\n    vec2 param_2 = d;\n    vec3 _2915 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _2915.xy, 0.0);\n    return cookie_value(param_3) * _2915.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3000 = quad_fs_params[0].y > 0.5;\n    if (_3000)\n    {\n        vec3 param = texture(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw).xyz;\n        float param_1 = xform.z;\n        vec3 _3024 = fa_tex_fix(param, param_1);\n        vec3 _3027 = (_3024 * 2.0) - vec3(1.0);\n        float _3034 = cos(params.y);\n        float _3036 = sin(params.y);\n        n = normalize(vec3((vec2(_3034, _3036) * _3027.x) + ((vec2(-_3036, _3034) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3027.y), max(_3027.z, 0.0500000007450580596923828125)));\n    }\n    bool _3069 = !_3000;\n    bool _3075;\n    if (_3069)\n    {\n        _3075 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3075 = _3069;\n    }\n    vec3 _3078;\n    if (_3075)\n    {\n        _3078 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3078 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3078;\n    if (quad_fs_params[100].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3103;\n    if (_3075)\n    {\n        _3103 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3103 = _3075;\n    }\n    if (_3103)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3229;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3140;\n        if (!_3075)\n        {\n            _3140 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3140 = _3075;\n        }\n        if (_3140)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3166 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3166) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3185 = vec3(_3166, quad_fs_params[i * 1 + 5].z);\n            l = _3185 / vec3(max(length(_3185), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3166;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3166;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3000)\n        {\n            _3229 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3229 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3229));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3479 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3483 = uv * _3479;\n    float _3489 = _3479.x;\n    float _3491 = _3479.y;\n    float _3493 = clamp(shape_rs.x, 0.0, min(_3489, _3491));\n    vec2 _3504 = (abs(_3483) - _3479) + vec2(_3493);\n    float d = (length(max(_3504, vec2(0.0))) + min(max(_3504.x, _3504.y), 0.0)) - _3493;\n    float ax = params.y;\n    bool _3525 = params.y > 15.0;\n    if (_3525)\n    {\n        ax -= 20.0;\n    }\n    float _3536;\n    if (ax <= (-1.5))\n    {\n        _3536 = (-2.0) - ax;\n    }\n    else\n    {\n        _3536 = 0.0;\n    }\n    if (_3536 > 0.0)\n    {\n        float _3550 = _3536 * 0.5;\n        d = abs(d + _3550) - _3550;\n    }\n    float _3558 = fwidth(d);\n    float _3559 = max(_3558, 9.9999997473787516355514526367188e-05);\n    float _3569 = clamp(0.5 - (d / max(shape_rs.y, _3559)), 0.0, 1.0);\n    float _3574;\n    if (shape_rs.y > _3559)\n    {\n        _3574 = (_3569 * _3569) * (3.0 - (2.0 * _3569));\n    }\n    else\n    {\n        _3574 = _3569;\n    }\n    vec4 c = color;\n    bool _3594 = (_3536 <= 0.0) && (ax > (-0.5));\n    if (_3594)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3608 = cos(ax);\n            float _3610 = sin(ax);\n            g = ((dot(_3483, vec2(_3608, _3610)) / max((abs(_3608) * _3489) + (abs(_3610) * _3491), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3525)\n        {\n            vec4 _3653 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3653;\n            vec3 param = _3653.xyz;\n            float param_1 = xform.y;\n            vec3 _3660 = fa_tex_fix(param, param_1);\n            vec4 _4550 = c;\n            _4550.x = _3660.x;\n            _4550.y = _3660.y;\n            _4550.z = _3660.z;\n            c = _4550;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3672 = scene_rgb(param_2);\n            vec4 _3697 = mix(vec4(color.xyz * color.w, color.w), vec4(_3672 * color2.w, color2.w), vec4(g));\n            float _3699 = _3697.w;\n            vec3 _3701;\n            if (_3699 > 9.9999997473787516355514526367188e-06)\n            {\n                _3701 = _3697.xyz / vec3(_3699);\n            }\n            else\n            {\n                _3701 = color.xyz;\n            }\n            c = vec4(_3701, _3699);\n        }\n    }\n    vec4 _4559 = c;\n    _4559.w = _4559.w * _3574;\n    c = _4559;\n    if (_3594 || (shape_rs.y > 0.0))\n    {\n        float _3742 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3751 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3751 + vec3(_3742 * 0.0039215688593685626983642578125);\n            vec3 _3757 = fa_srgb_to_linear(param_4);\n            vec4 _4562 = c;\n            _4562.x = _3757.x;\n            _4562.y = _3757.y;\n            _4562.z = _3757.z;\n            c = _4562;\n        }\n        else\n        {\n            vec4 _3767 = c;\n            vec3 _3770 = _3767.xyz + vec3(_3742 * 0.0039215688593685626983642578125);\n            vec4 _4569 = _3767;\n            _4569.x = _3770.x;\n            _4569.y = _3770.y;\n            _4569.z = _3770.z;\n            c = _4569;\n        }\n        vec4 _4574 = c;\n        _4574.w = clamp(_4574.w + ((_3742 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4574.w)), 0.0, 1.0);\n        c = _4574;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3266 = vec2(quad_fs_params[62].x, 0.0);\n    vec4 _3268 = texture(tex_smp, fa_fx_p - _3266);\n    float _3269 = _3268.w;\n    vec4 _3279 = texture(tex_smp, fa_fx_p + _3266);\n    float _3280 = _3279.w;\n    vec2 _3288 = vec2(0.0, quad_fs_params[62].y);\n    vec4 _3290 = texture(tex_smp, fa_fx_p - _3288);\n    float _3291 = _3290.w;\n    vec4 _3301 = texture(tex_smp, fa_fx_p + _3288);\n    float _3302 = _3301.w;\n    float _3317 = _3269 - _3280;\n    float _3320 = _3302 - _3291;\n    float _3330 = cos(params.y);\n    float _3332 = sin(params.y);\n    vec2 _3358 = ((vec2(_3330, _3332) * _3317) + ((vec2(-_3332, _3330) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3320)) / vec2(max(length(vec2(_3317, _3320)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3404 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3407 = length(_3404);\n            att = pow(clamp(1.0 - (_3407 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3404 / vec2(max(_3407, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3404;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3404;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3358, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[61].xyz) * (a0 * (1.0 - min(min(_3269, _3280), min(_3291, _3302))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _764 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _768 = _764.y;\n    return vec2(_764.x, mix(_768, 1.0 - _768, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _806 = base_mode < 0.5;\n    bool _817;\n    if (!_806)\n    {\n        _817 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _817 = _806;\n    }\n    float _818;\n    if (_817)\n    {\n        _818 = shape_half.x;\n    }\n    else\n    {\n        _818 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _818);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec3 fa_scene_rgb(vec3 c)\n{\n    vec3 param = c;\n    vec3 _741 = scene_rgb(param);\n    return _741;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec3 param = fa_material[0].xyz;\n    vec4 _839 = s.color;\n    vec3 _841 = _839.xyz * fa_scene_rgb(param);\n    s.color.x = _841.x;\n    s.color.y = _841.y;\n    s.color.z = _841.z;\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    bool _879 = p.x >= lo.x;\n    bool _887;\n    if (_879)\n    {\n        _887 = p.y >= lo.y;\n    }\n    else\n    {\n        _887 = _879;\n    }\n    bool _895;\n    if (_887)\n    {\n        _895 = p.x <= hi.x;\n    }\n    else\n    {\n        _895 = _887;\n    }\n    bool _903;\n    if (_895)\n    {\n        _903 = p.y <= hi.y;\n    }\n    else\n    {\n        _903 = _895;\n    }\n    return _903 ? textureLod(tex_smp, clamp(p, lo, hi), 0.0).w : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1109 = floor(p);\n    vec2 _1112 = fract(p);\n    vec2 _1121 = (_1112 * _1112) * (vec2(3.0) - (_1112 * 2.0));\n    vec2 param = _1109;\n    vec2 param_1 = _1109 + vec2(1.0, 0.0);\n    float _1132 = _1121.x;\n    vec2 param_2 = _1109 + vec2(0.0, 1.0);\n    vec2 param_3 = _1109 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1132), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1132), _1121.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _912 = float((i % 3) - 1);\n    vec2 d = vec2(_912, float((i / 3) - 1));\n    bool _920 = _912 != 0.0;\n    bool _926;\n    if (_920)\n    {\n        _926 = d.y != 0.0;\n    }\n    else\n    {\n        _926 = _920;\n    }\n    if (_926 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _989;\n    for (int k = 1; k <= rings; k++)\n    {\n        float _957 = (w * float(k)) / float(rings);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _957;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _957) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _987 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _989 = min(m, _987);\n            }\n            else\n            {\n                _989 = max(m, _987);\n            }\n            m = _989;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1010 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1026 = (radius * float(k)) / _1010;\n        float _1033 = 1.0 - (float(k - 1) / _1010);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1026) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1033 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1010 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2146 = fa_fx_p - fa_fx_lo;\n    vec2 _2151 = _2146 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2155 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2156 = fa_fx_lo - _2155;\n    vec2 _2161 = fa_fx_hi + _2155;\n    bool _2169 = fa_fx_p.x >= _2156.x;\n    bool _2177;\n    if (_2169)\n    {\n        _2177 = fa_fx_p.y >= _2156.y;\n    }\n    else\n    {\n        _2177 = _2169;\n    }\n    bool _2185;\n    if (_2177)\n    {\n        _2185 = fa_fx_p.x <= _2161.x;\n    }\n    else\n    {\n        _2185 = _2177;\n    }\n    bool _2193;\n    if (_2185)\n    {\n        _2193 = fa_fx_p.y <= _2161.y;\n    }\n    else\n    {\n        _2193 = _2185;\n    }\n    bool inside = _2193;\n    bool _2195 = !_2193;\n    bool _2201;\n    if (_2195)\n    {\n        _2201 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2201 = _2195;\n    }\n    if (_2201)\n    {\n        vec2 _2208 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2208;\n        bool _2213 = fa_fx_in(param);\n        bool _2222;\n        if (!_2213)\n        {\n            vec2 param_1 = fa_fx_p + _2208;\n            _2222 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2222 = _2213;\n        }\n        inside = _2222;\n    }\n    float _2225;\n    if (inside)\n    {\n        _2225 = c.w;\n    }\n    else\n    {\n        _2225 = 0.0;\n    }\n    float alpha = _2225;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2156;\n    vec2 param_4 = _2161;\n    float _2242 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2146) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2285 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2292 = smoothstep(_2285, _2285 + 0.0199999995529651641845703125, n);\n        float _2296 = _2285 + fa_fx_dis_b.x;\n        alpha *= _2292;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2316 = scene_rgb(param_6);\n        rgb = mix(rgb, _2316, vec3(((1.0 - smoothstep(_2296, _2296 + 0.0199999995529651641845703125, n)) * _2292) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2355 = ((dot(_2151 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2366 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2372 = smoothstep(_2366, _2366 + 0.0199999995529651641845703125, _2355);\n        float _2376 = _2366 + fa_fx_burn_c.x;\n        alpha *= _2372;\n        vec3 _2415 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2419 = scene_rgb(param_7);\n        vec3 _2422 = mix(_2415, _2419, vec3((((1.0 - smoothstep(_2376, _2376 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2355)) * _2372) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2422;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2427 = scene_rgb(param_8);\n        rgb = mix(_2422, _2427, vec3(((1.0 - smoothstep(_2376, _2376 + 0.0199999995529651641845703125, _2355)) * _2372) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if ((fa_fx_mask & 65536) != 0)\n    {\n        float _2444 = cos(fa_fx_grad_b.w);\n        float _2447 = sin(fa_fx_grad_b.w);\n        vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2151 - vec2(0.5), vec2(_2444, _2447)) / ((abs(_2444) + abs(_2447)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n        vec3 _2475 = scene_rgb(param_9);\n        rgb = mix(rgb, _2475, vec3(fa_fx_grad_a.w));\n    }\n    if ((fa_fx_mask & 32768) != 0)\n    {\n        float _2512 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + (fa_fx_holo_b.z * fa_fx_time)));\n        vec2 param_10 = vec2(mod(floor(fa_fx_time * 24.0), 1024.0), 7.0);\n        vec3 param_11 = fa_fx_holo_a.xyz;\n        vec3 _2531 = scene_rgb(param_11);\n        rgb = mix(rgb, ((_2531 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2512))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n        alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2512), fa_fx_holo_a.w);\n    }\n    if ((fa_fx_mask & 2) != 0)\n    {\n        vec2 param_12 = fa_fx_p;\n        vec2 param_13 = _2156;\n        vec2 param_14 = _2161;\n        vec2 param_15 = fa_fx_upp;\n        float param_16 = fa_fx_inner_b.x;\n        int param_17 = int(fa_fx_inner_b.y + 0.5);\n        bool param_18 = true;\n        vec3 param_19 = fa_fx_inner_a.xyz;\n        vec3 _2590 = scene_rgb(param_19);\n        rgb = mix(rgb, _2590, vec3((_2242 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n    }\n    if ((fa_fx_mask & 4) != 0)\n    {\n        vec3 param_20 = fa_fx_flash_a.xyz;\n        vec3 _2609 = scene_rgb(param_20);\n        rgb = mix(rgb, _2609, vec3(fa_fx_flash_a.w));\n    }\n    if ((fa_fx_mask & 8) != 0)\n    {\n        float _2642 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n        float _2648 = 0.5 * _2642;\n        vec3 param_21 = fa_fx_shine_a.xyz;\n        vec3 _2666 = scene_rgb(param_21);\n        rgb = mix(rgb, _2666, vec3((1.0 - smoothstep(0.0, _2648, abs(((dot(_2151 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2642, 1.0 + _2648, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n    }\n    float _2677 = color.w * fade;\n    vec4 acc = vec4(0.0);\n    if ((fa_fx_mask & 128) != 0)\n    {\n        int _2696 = int(fa_fx_shad_b.w + 0.5);\n        vec2 _2700 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n        vec2 param_22 = _2700;\n        vec2 param_23 = _2156;\n        vec2 param_24 = _2161;\n        float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n        for (int i = 0; i < _2696; i++)\n        {\n            int param_25 = i + (i / 4);\n            float param_26 = 99.0;\n            vec2 param_27 = _2700 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n            vec2 param_28 = _2156;\n            vec2 param_29 = _2161;\n            s += fa_fx_a(param_27, param_28, param_29);\n        }\n        float _2752 = ((s / (2.0 + float(_2696))) * fa_fx_shad_a.w) * _2677;\n        vec3 param_30 = fa_fx_shad_a.xyz;\n        vec3 _2756 = scene_rgb(param_30);\n        acc = vec4(_2756 * _2752, _2752);\n    }\n    if ((fa_fx_mask & 16) != 0)\n    {\n        vec2 param_31 = fa_fx_p;\n        vec2 param_32 = _2156;\n        vec2 param_33 = _2161;\n        vec2 param_34 = fa_fx_upp;\n        float param_35 = fa_fx_glow_b.x;\n        int param_36 = int(fa_fx_glow_b.y + 0.5);\n        float _2792 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2677;\n        vec3 param_37 = fa_fx_glow_a.xyz;\n        vec3 _2796 = scene_rgb(param_37);\n        acc = vec4(_2796 * _2792, _2792) + (acc * (1.0 - _2792));\n    }\n    if ((fa_fx_mask & 1) != 0)\n    {\n        vec2 param_38 = fa_fx_p;\n        vec2 param_39 = _2156;\n        vec2 param_40 = _2161;\n        vec2 param_41 = fa_fx_upp;\n        float param_42 = fa_fx_outl_b.x;\n        int param_43 = int(fa_fx_outl_b.y + 0.5);\n        bool param_44 = false;\n        float _2841 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2242)) * fa_fx_outl_a.w) * _2677;\n        vec3 param_45 = fa_fx_outl_a.xyz;\n        vec3 _2845 = scene_rgb(param_45);\n        acc = vec4(_2845 * _2841, _2841) + (acc * (1.0 - _2841));\n    }\n    vec4 _2866 = acc;\n    vec4 _2870 = vec4(rgb * alpha, alpha) + (_2866 * (1.0 - alpha));\n    acc = _2870;\n    vec3 _2874;\n    if (_2870.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2874 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _2874 = rgb;\n    }\n    return vec4(_2874, acc.w);\n}\n\nvoid main()\n{\n    bool _3792 = fa_fx_v > 0.5;\n    if (_3792)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3804 = params.x > 31.5;\n    if (_3804)\n    {\n        mode -= 32.0;\n    }\n    float _3812 = mode;\n    bool _3814 = _3812 > 15.5;\n    if (_3814)\n    {\n        mode -= 16.0;\n    }\n    float _3822 = mode;\n    bool _3824 = _3822 > 7.5;\n    if (_3824)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3814)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3814)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _3882 = fa_fx_color();\n                vec4 _3884 = _3882 * color;\n                vec4 param_4 = _3884;\n                float param_5 = mode;\n                float _3891 = _3884.w;\n                frag_color = vec4(lit_color(param_4, param_5), _3891);\n                if (quad_fs_params[61].w > 0.5)\n                {\n                    float param_6 = _3891;\n                    float param_7 = mode;\n                    vec4 _3907 = frag_color;\n                    vec3 _3909 = _3907.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _3909.x;\n                    frag_color.y = _3909.y;\n                    frag_color.z = _3909.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                }\n                else\n                {\n                    float _3939 = length(uv);\n                    float _3942 = fwidth(_3939);\n                    float _3943 = max(_3942, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _3939) / _3943) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _3939) / _3943) + 0.5, 0.0, 1.0) * clamp(((_3939 - params.y) / _3943) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _3983 = clamp(1.0 - _3939, 0.0, 1.0);\n                            cov = (_3983 * _3983) * (3.0 - (2.0 * _3983));\n                        }\n                    }\n                    vec3 _3992;\n                    if (_3814)\n                    {\n                        vec4 param_8 = color;\n                        float param_9 = 5.0;\n                        _3992 = lit_color(param_8, param_9);\n                    }\n                    else\n                    {\n                        _3992 = color.xyz;\n                    }\n                    frag_color = vec4(_3992, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[59].w > 0.5)\n    {\n        vec3 e = quad_fs_params[59].xyz;\n        if (quad_fs_params[59].w > 1.5)\n        {\n            vec3 param_10 = texture(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[60].xy) + quad_fs_params[60].zw).xyz;\n            float param_11 = quad_fs_params[59].w - 2.0;\n            vec3 _4047 = fa_tex_fix(param_10, param_11);\n            e *= _4047;\n        }\n        vec4 _4051 = frag_color;\n        vec3 _4053 = _4051.xyz + e;\n        frag_color.x = _4053.x;\n        frag_color.y = _4053.y;\n        frag_color.z = _4053.z;\n    }\n    float param_12 = mode;\n    QuadInput _4063 = fa_quad_input(param_12);\n    vec4 _4388 = frag_color;\n    fa_inst_load();\n    QuadInput param_13 = QuadInput(fa_fx_p, _4063.color, _4063.world_pos, _4063.screen_uv, _4063.time, _4063.mode, _4063.custom, _4063.life);\n    QuadSurface param_14 = QuadSurface(_4388);\n    fragment(param_13, param_14);\n    _4388 = param_14.color;\n    frag_color = param_14.color;\n    if (_3792)\n    {\n        vec4 param_15 = frag_color;\n        frag_color = fa_fx_apply(param_15);\n    }\n    if (_3804)\n    {\n        vec4 _4088 = frag_color;\n        vec3 param_16 = color2.xyz;\n        vec3 _4093 = scene_rgb(param_16);\n        vec3 _4097 = mix(_4088.xyz, _4093, vec3(color2.w));\n        frag_color.x = _4097.x;\n        frag_color.y = _4097.y;\n        frag_color.z = _4097.z;\n    }\n    if (_3824)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4120 = quad_fs_params[53].w > 0.0;\n    bool _4128;\n    if (!_4120)\n    {\n        _4128 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4128 = _4120;\n    }\n    if (_4128)\n    {\n        vec3 _4142 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4148 = dot(_4142, quad_fs_params[55].xyz);\n        bool _4152 = quad_fs_params[55].w > 0.5;\n        float _4153;\n        if (_4152)\n        {\n            _4153 = _4148;\n        }\n        else\n        {\n            _4153 = length(_4142);\n        }\n        float _4165 = _4153 - quad_fs_params[54].x;\n        if (_4165 > 0.0)\n        {\n            float _4174 = quad_fs_params[53].w * _4165;\n            float tau = _4174 * _4174;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4190;\n                if (_4152)\n                {\n                    _4190 = world_xy.y - (quad_fs_params[55].y * _4148);\n                }\n                else\n                {\n                    _4190 = quad_fs_params[56].y;\n                }\n                float _4211 = mix(_4190, world_xy.y, clamp(quad_fs_params[54].x / _4153, 0.0, 1.0));\n                float _4215 = world_xy.y - _4211;\n                float _4220 = _4211 - quad_fs_params[54].z;\n                float _4225 = world_xy.y - quad_fs_params[54].z;\n                bool _4228 = _4220 <= 0.0;\n                bool _4229 = !_4228;\n                bool _4235;\n                if (_4229)\n                {\n                    _4235 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4235 = _4228;\n                }\n                float _4236;\n                if (_4235)\n                {\n                    _4236 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4236 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4220, 80.0));\n                }\n                bool _4263;\n                if (_4229)\n                {\n                    _4263 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4263 = _4228;\n                }\n                float _4264;\n                if (_4263)\n                {\n                    _4264 = quad_fs_params[54].y * _4220;\n                }\n                else\n                {\n                    _4264 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4220, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4289 = _4225 <= 0.0;\n                bool _4296;\n                if (!_4289)\n                {\n                    _4296 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4296 = _4289;\n                }\n                float _4297;\n                if (_4296)\n                {\n                    _4297 = quad_fs_params[54].y * _4225;\n                }\n                else\n                {\n                    _4297 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4225, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4324;\n                if (abs(_4215) < 0.001000000047497451305389404296875)\n                {\n                    _4324 = _4236;\n                }\n                else\n                {\n                    _4324 = (_4297 - _4264) / _4215;\n                }\n                tau += (_4165 * max(_4324, 0.0));\n            }\n            vec4 _4347 = frag_color;\n            vec3 _4355 = mix(_4347.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4355.x;\n            frag_color.y = _4355.y;\n            frag_color.z = _4355.z;\n        }\n    }\n}\n\n",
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
            "inst_name": "_758",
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
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_832",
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
            "slot": 11,
            "stage": "fragment",
            "name": "fa_fx_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "light_smp",
            "sampler_type": "filtering"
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
          }
        ]
      }
    },
    "quad_plain": {
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D tex_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _107 = fa_linear_to_srgb(param);\n        c = _107;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _116 = fa_srgb_to_linear(param_1);\n            c = _116;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _164 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _169 = _164.y;\n    return vec2(_164.x, mix(_169, 1.0 - _169, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _213 = base_mode < 0.5;\n    bool _224;\n    if (!_213)\n    {\n        _224 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _224 = _213;\n    }\n    float _225;\n    if (_224)\n    {\n        _225 = shape_half.x;\n    }\n    else\n    {\n        _225 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _225);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _132 = fa_srgb_to_linear(param);\n        c = _132;\n    }\n    return c;\n}\n\nvec3 fa_scene_rgb(vec3 c)\n{\n    vec3 param = c;\n    vec3 _138 = scene_rgb(param);\n    return _138;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec3 param = fa_material[0].xyz;\n    vec4 _246 = s.color;\n    vec3 _248 = _246.xyz * fa_scene_rgb(param);\n    s.color.x = _248.x;\n    s.color.y = _248.y;\n    s.color.z = _248.z;\n}\n\nvoid main()\n{\n    vec4 _267 = texture(tex_smp, uv);\n    vec3 param = _267.xyz;\n    float param_1 = xform.y;\n    vec3 _276 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_276, _267.w) * color;\n    float param_2 = 0.0;\n    vec4 _332 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_332);\n    fragment(param_3, param_4);\n    _332 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "inst_name": "_157",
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
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_239",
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
              "name": "tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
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
          }
        ]
      },
      "vsFrom": "quad"
    }
  }
}
