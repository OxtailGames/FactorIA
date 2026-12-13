{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "0f54529f7289284eac8dc4c0e6a5a488a17b7dde99e3d96f6d02e2dfbcb98e20",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nuniform vec4 vs_params[6];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _171 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _176 = _171;\n        _176.x = _82.x;\n        _176.y = _82.y;\n        _176.z = _82.z;\n        _171 = _176;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _171;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 4.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nint fa_fx_mask;\nfloat fa_fx_grain;\nfloat fa_fx_time;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1068 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1078 = _1068 + vec3(dot(_1068, _1068.yzx + vec3(33.3300018310546875)));\n    return fract((_1078.x + _1078.y) * _1078.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1163 = int(fa_fx_v + 0.5);\n    int t = _1163;\n    int param = _1163;\n    vec4 _1167 = fa_fx_texel(param);\n    int param_1 = t + 1;\n    vec4 _1172 = fa_fx_texel(param_1);\n    int param_2 = t + 2;\n    vec4 _1177 = fa_fx_texel(param_2);\n    t += 3;\n    int _1184 = int(_1167.x + 0.5);\n    fa_fx_mask = _1184;\n    fa_fx_grain = _1167.z;\n    fa_fx_time = _1167.w;\n    fa_fx_upp = _1177.xy;\n    vec2 cell = vec2(0.0);\n    vec2 _1203 = _1172.xy;\n    vec2 lo = _1203;\n    vec2 _1206 = _1172.zw;\n    vec2 hi = _1206;\n    if (_1167.y > 0.5)\n    {\n        vec2 _1221 = floor(((uv - _1203) / _1206) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1221;\n        vec2 _1228 = _1203 + (_1221 * _1206);\n        lo = _1228;\n        hi = _1228 + _1177.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1184 & 1) != 0)\n    {\n        int param_3 = t;\n        fa_fx_outl_a = fa_fx_texel(param_3);\n        int param_4 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_4);\n        t += 2;\n    }\n    if ((_1184 & 2) != 0)\n    {\n        int param_5 = t;\n        fa_fx_inner_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1184 & 4) != 0)\n    {\n        int param_7 = t;\n        fa_fx_flash_a = fa_fx_texel(param_7);\n        t++;\n    }\n    if ((_1184 & 8) != 0)\n    {\n        int param_8 = t;\n        fa_fx_shine_a = fa_fx_texel(param_8);\n        int param_9 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_9);\n        t += 2;\n    }\n    if ((_1184 & 16) != 0)\n    {\n        int param_10 = t;\n        fa_fx_glow_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1184 & 32) != 0)\n    {\n        int param_12 = t;\n        fa_fx_dis_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1184 & 64) != 0)\n    {\n        int param_14 = t;\n        fa_fx_burn_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_15);\n        int param_16 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_16);\n        t += 3;\n    }\n    if ((_1184 & 128) != 0)\n    {\n        int param_17 = t;\n        fa_fx_shad_a = fa_fx_texel(param_17);\n        int param_18 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_18);\n        t += 2;\n    }\n    bool _1376 = (_1184 & 256) != 0;\n    if (_1376)\n    {\n        int param_19 = t;\n        fa_fx_glitch = fa_fx_texel(param_19);\n        t++;\n    }\n    if ((_1184 & 512) != 0)\n    {\n        int param_20 = t;\n        fa_fx_split = fa_fx_texel(param_20);\n        t++;\n    }\n    bool _1400 = (_1184 & 1024) != 0;\n    if (_1400)\n    {\n        int param_21 = t;\n        fa_fx_wave = fa_fx_texel(param_21);\n        t++;\n    }\n    bool _1412 = (_1184 & 2048) != 0;\n    if (_1412)\n    {\n        int param_22 = t;\n        fa_fx_wob = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1424 = (_1184 & 4096) != 0;\n    if (_1424)\n    {\n        int param_23 = t;\n        fa_fx_pix = fa_fx_texel(param_23);\n        t++;\n    }\n    if ((_1184 & 8192) != 0)\n    {\n        int param_24 = t;\n        fa_fx_hue = fa_fx_texel(param_24);\n        t++;\n    }\n    if ((_1184 & 16384) != 0)\n    {\n        int param_25 = t;\n        fa_fx_pal_h = fa_fx_texel(param_25);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1184 & 32768) != 0)\n    {\n        int param_26 = t;\n        fa_fx_holo_a = fa_fx_texel(param_26);\n        int param_27 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_27);\n        t += 2;\n    }\n    if ((_1184 & 65536) != 0)\n    {\n        int param_28 = t;\n        fa_fx_grad_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    bool _1503 = (_1184 & 131072) != 0;\n    if (_1503)\n    {\n        int param_30 = t;\n        fa_fx_wind = fa_fx_texel(param_30);\n        t++;\n    }\n    if ((_1184 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1532 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1412)\n        {\n            float _1550 = 1.0 + (fa_fx_wob.x * sin((6.283185482025146484375 * fa_fx_wob.y) * fa_fx_time));\n            vec2 _1555 = (lo + hi) * 0.5;\n            p = _1555 + ((p - _1555) * vec2(1.0 / _1550, _1550));\n        }\n        if (_1503)\n        {\n            float _1575;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1575 = 1.0 - _1532.y;\n            }\n            else\n            {\n                _1575 = _1532.y;\n            }\n            float _1585 = clamp(_1575, 0.0, 1.0);\n            vec2 _4423 = p;\n            _4423.x = _4423.x - (((((fa_fx_wind.x * sin(((6.283185482025146484375 * fa_fx_wind.y) * fa_fx_time) + (world_xy.x * 0.0500000007450580596923828125))) + fa_fx_wind.z) * _1585) * _1585) * fa_fx_upp.x);\n            p = _4423;\n        }\n        if (_1400)\n        {\n            vec2 _1626 = (p - lo) / fa_fx_upp;\n            float _1631 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1637 = (6.283185482025146484375 * fa_fx_wave.w) * fa_fx_time;\n            p += (vec2(fa_fx_wave.x * sin((_1626.y * _1631) + _1637), fa_fx_wave.y * sin((_1626.x * _1631) + _1637)) * fa_fx_upp);\n        }\n        if (_1376)\n        {\n            float _1682 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            float _1689 = mod(floor(fa_fx_time * fa_fx_glitch.w), 1024.0);\n            vec2 param_31 = vec2(_1682, _1689);\n            vec2 param_32 = vec2(_1682 + 37.0, _1689 + 11.0);\n            if (fa_fx_hash(param_31) < fa_fx_glitch.x)\n            {\n                vec2 _4432 = p;\n                _4432.x = _4432.x + ((((fa_fx_hash(param_32) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4432;\n            }\n        }\n        if (_1424)\n        {\n            vec2 _1735 = (p - lo) / fa_fx_upp;\n            vec2 _1741 = (hi - lo) / fa_fx_upp;\n            vec2 _1760 = lo + ((floor((floor(_1735 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1763 = _1735.x;\n            bool _1764 = _1763 >= 0.0;\n            bool _1770;\n            if (_1764)\n            {\n                _1770 = _1735.y >= 0.0;\n            }\n            else\n            {\n                _1770 = _1764;\n            }\n            bool _1778;\n            if (_1770)\n            {\n                _1778 = _1763 <= _1741.x;\n            }\n            else\n            {\n                _1778 = _1770;\n            }\n            bool _1786;\n            if (_1778)\n            {\n                _1786 = _1735.y <= _1741.y;\n            }\n            else\n            {\n                _1786 = _1778;\n            }\n            vec2 _1788;\n            if (_1786)\n            {\n                vec2 _1794 = fa_fx_upp * 0.5;\n                _1788 = clamp(_1760, lo + _1794, hi - _1794);\n            }\n            else\n            {\n                _1788 = _1760;\n            }\n            p = _1788;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _687 = fa_linear_to_srgb(param);\n        c = _687;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _695 = fa_srgb_to_linear(param_1);\n            c = _695;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1810 = textureLod(tex_smp, p, 0.0);\n    vec3 param = _1810.xyz;\n    float param_1 = xform.y;\n    vec3 _1817 = fa_tex_fix(param, param_1);\n    return vec4(_1817, _1810.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1829 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1835 = _1829.x;\n    bool _1837 = p.x >= (fa_fx_lo.x - _1835);\n    bool _1848;\n    if (_1837)\n    {\n        _1848 = p.y >= (fa_fx_lo.y - _1829.y);\n    }\n    else\n    {\n        _1848 = _1837;\n    }\n    bool _1859;\n    if (_1848)\n    {\n        _1859 = p.x <= (fa_fx_hi.x + _1835);\n    }\n    else\n    {\n        _1859 = _1848;\n    }\n    bool _1870;\n    if (_1859)\n    {\n        _1870 = p.y <= (fa_fx_hi.y + _1829.y);\n    }\n    else\n    {\n        _1870 = _1859;\n    }\n    return _1870;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _732 = fa_srgb_to_linear(param);\n        c = _732;\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4446 = t;\n        _4446.w = 0.0;\n        t = _4446;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _1897 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _1901 = fa_fx_p - _1897;\n        vec2 param_2 = _1901;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _1907 = fa_fx_p + _1897;\n        vec2 param_3 = _1907;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _1901;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4448 = tr;\n            _4448.w = 0.0;\n            tr = _4448;\n        }\n        vec2 param_5 = _1907;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4450 = tb;\n            _4450.w = 0.0;\n            tb = _4450;\n        }\n        float _1936 = max(t.w, max(tr.w, tb.w));\n        vec3 _1957;\n        if (_1936 > 9.9999997473787516355514526367188e-06)\n        {\n            _1957 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_1936);\n        }\n        else\n        {\n            _1957 = t.xyz;\n        }\n        t = vec4(_1957, _1936);\n    }\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _1982;\n        if (xform.x > 0.5)\n        {\n            vec3 param_6 = max(t.xyz, vec3(0.0));\n            vec3 _1989 = fa_linear_to_srgb(param_6);\n            _1982 = _1989;\n        }\n        else\n        {\n            _1982 = t.xyz;\n        }\n        vec3 res = t.xyz;\n        int _2004 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2004; i++)\n        {\n            int param_7 = fa_fx_pal_t + (2 * i);\n            int param_8 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2028 = fa_fx_texel(param_8);\n            vec3 param_9 = _2028.xyz;\n            vec3 _2043 = scene_rgb(param_9);\n            res = mix(res, _2043, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1982, fa_fx_texel(param_7).xyz))) * _2028.w) * fa_fx_pal_h.x));\n        }\n        vec4 _4462 = t;\n        _4462.x = res.x;\n        _4462.y = res.y;\n        _4462.z = res.z;\n        t = _4462;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        vec4 _2070 = t;\n        vec3 _2093 = ((_2070.xyz * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), _2070.xyz) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), _2070.xyz) * (1.0 - fa_fx_hue.x)));\n        vec4 _4469 = _2070;\n        _4469.x = _2093.x;\n        _4469.y = _2093.y;\n        _4469.z = _2093.z;\n        t = _4469;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _706 = texture(tex_smp, p);\n    vec3 param = _706.xyz;\n    float param_1 = xform.y;\n    vec3 _716 = fa_tex_fix(param, param_1);\n    return vec4(_716, _706.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2105;\n    if (fa_fx_v > 0.5)\n    {\n        _2105 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2105 = tex_color(param);\n    }\n    return _2105;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _2924 = (world_xy * quad_fs_params[99].xy) + quad_fs_params[99].zw;\n    vec4 _2931 = textureLod(fx_gi_tex_light_smp, _2924, 0.0);\n    float _2934 = _2924.x;\n    bool _2935 = _2934 >= 0.0;\n    bool _2941;\n    if (_2935)\n    {\n        _2941 = _2924.y >= 0.0;\n    }\n    else\n    {\n        _2941 = _2935;\n    }\n    bool _2947;\n    if (_2941)\n    {\n        _2947 = _2934 <= 1.0;\n    }\n    else\n    {\n        _2947 = _2941;\n    }\n    bool _2953;\n    if (_2947)\n    {\n        _2953 = _2924.y <= 1.0;\n    }\n    else\n    {\n        _2953 = _2947;\n    }\n    bool _2960;\n    if (_2953)\n    {\n        _2960 = _2931.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _2960 = _2953;\n    }\n    vec3 _2961;\n    if (_2960)\n    {\n        _2961 = (_2931.xyz / vec3(_2931.w)) * quad_fs_params[100].x;\n    }\n    else\n    {\n        _2961 = vec3(0.0);\n    }\n    return _2961;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _197 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_197.x * 255.0) + 0.5) * 256.0) + floor((_197.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _299 = floor(tt);\n    float _309 = _299 - (1024.0 * floor(_299 * 0.0009765625));\n    float _312 = _309 + 1.0;\n    float i1 = _312;\n    if (_312 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _309;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _299);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _349 = length(d);\n    float result = 1.0;\n    if (_349 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _360 = atan(d.y, d.x);\n        float a = _360;\n        float _363;\n        if (_360 < 0.0)\n        {\n            _363 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _363 = a;\n        }\n        a = _363;\n        float _373 = _363 * 162.9746551513671875;\n        float _382 = min((size * 10.0) / _349, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _408 = floor(_373 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _382));\n            float param = v;\n            float param_1 = _408 - (1024.0 * floor(_408 * 0.0009765625));\n            float _422 = shadow_texel(param, param_1) * radius;\n            if (_422 < _349)\n            {\n                sum += _422;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _454 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _349)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _472 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _478 = 1.0 - (0.800000011920928955078125 * abs(_472));\n                float param_2 = v;\n                float param_3 = _373 + (_472 * _454);\n                float param_4 = _349;\n                float param_5 = radius;\n                acc += (_478 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _478;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _221 = length(d);\n    if (_221 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _234 = atan(d.y, d.x);\n    float a = _234;\n    float _237;\n    if (_234 < 0.0)\n    {\n        _237 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _237 = a;\n    }\n    a = _237;\n    float _249 = _237 * 162.9746551513671875;\n    float _254 = min(floor(_249), 1023.0);\n    float _261 = _254 + 1.0;\n    float i1 = _261;\n    if (_261 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _254;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _221) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _221) + 0.5, 0.0, 1.0), _249 - _254);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _559 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _563 = _559.x + 0.5;\n    vec2 c = vec2(_563, 0.5 - _559.y);\n    bool _571 = _563 >= 0.0;\n    bool _577;\n    if (_571)\n    {\n        _577 = c.x <= 1.0;\n    }\n    else\n    {\n        _577 = _571;\n    }\n    bool _583;\n    if (_577)\n    {\n        _583 = c.y >= 0.0;\n    }\n    else\n    {\n        _583 = _577;\n    }\n    bool _589;\n    if (_583)\n    {\n        _589 = c.y <= 1.0;\n    }\n    else\n    {\n        _589 = _583;\n    }\n    vec2 _591 = c;\n    vec2 _596 = clamp(_591, vec2(0.001953125), vec2(0.998046875));\n    c = _596;\n    return vec3(cell.x + (_596.x * cell.w), cell.y + (_596.y * cell.z), float(_589));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 63].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 63];\n    vec4 param_1 = quad_fs_params[i * 1 + 79];\n    vec2 param_2 = d;\n    vec3 _2898 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _2898.xy, 0.0);\n    return cookie_value(param_3) * _2898.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _2983 = quad_fs_params[0].y > 0.5;\n    if (_2983)\n    {\n        vec3 param = texture(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw).xyz;\n        float param_1 = xform.z;\n        vec3 _3007 = fa_tex_fix(param, param_1);\n        vec3 _3010 = (_3007 * 2.0) - vec3(1.0);\n        float _3017 = cos(params.y);\n        float _3019 = sin(params.y);\n        n = normalize(vec3((vec2(_3017, _3019) * _3010.x) + ((vec2(-_3019, _3017) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3010.y), max(_3010.z, 0.0500000007450580596923828125)));\n    }\n    bool _3052 = !_2983;\n    bool _3058;\n    if (_3052)\n    {\n        _3058 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3058 = _3052;\n    }\n    vec3 _3061;\n    if (_3058)\n    {\n        _3061 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3061 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3061;\n    if (quad_fs_params[100].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3086;\n    if (_3058)\n    {\n        _3086 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3086 = _3058;\n    }\n    if (_3086)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3212;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3123;\n        if (!_3058)\n        {\n            _3123 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3123 = _3058;\n        }\n        if (_3123)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3149 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3149) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3168 = vec3(_3149, quad_fs_params[i * 1 + 5].z);\n            l = _3168 / vec3(max(length(_3168), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3149;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3149;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_2983)\n        {\n            _3212 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3212 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3212));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3462 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3466 = uv * _3462;\n    float _3472 = _3462.x;\n    float _3474 = _3462.y;\n    float _3476 = clamp(shape_rs.x, 0.0, min(_3472, _3474));\n    vec2 _3487 = (abs(_3466) - _3462) + vec2(_3476);\n    float d = (length(max(_3487, vec2(0.0))) + min(max(_3487.x, _3487.y), 0.0)) - _3476;\n    float ax = params.y;\n    bool _3508 = params.y > 15.0;\n    if (_3508)\n    {\n        ax -= 20.0;\n    }\n    float _3519;\n    if (ax <= (-1.5))\n    {\n        _3519 = (-2.0) - ax;\n    }\n    else\n    {\n        _3519 = 0.0;\n    }\n    if (_3519 > 0.0)\n    {\n        float _3533 = _3519 * 0.5;\n        d = abs(d + _3533) - _3533;\n    }\n    float _3541 = fwidth(d);\n    float _3542 = max(_3541, 9.9999997473787516355514526367188e-05);\n    float _3552 = clamp(0.5 - (d / max(shape_rs.y, _3542)), 0.0, 1.0);\n    float _3557;\n    if (shape_rs.y > _3542)\n    {\n        _3557 = (_3552 * _3552) * (3.0 - (2.0 * _3552));\n    }\n    else\n    {\n        _3557 = _3552;\n    }\n    vec4 c = color;\n    bool _3577 = (_3519 <= 0.0) && (ax > (-0.5));\n    if (_3577)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3591 = cos(ax);\n            float _3593 = sin(ax);\n            g = ((dot(_3466, vec2(_3591, _3593)) / max((abs(_3591) * _3472) + (abs(_3593) * _3474), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3508)\n        {\n            vec4 _3636 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3636;\n            vec3 param = _3636.xyz;\n            float param_1 = xform.y;\n            vec3 _3643 = fa_tex_fix(param, param_1);\n            vec4 _4533 = c;\n            _4533.x = _3643.x;\n            _4533.y = _3643.y;\n            _4533.z = _3643.z;\n            c = _4533;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3655 = scene_rgb(param_2);\n            vec4 _3680 = mix(vec4(color.xyz * color.w, color.w), vec4(_3655 * color2.w, color2.w), vec4(g));\n            float _3682 = _3680.w;\n            vec3 _3684;\n            if (_3682 > 9.9999997473787516355514526367188e-06)\n            {\n                _3684 = _3680.xyz / vec3(_3682);\n            }\n            else\n            {\n                _3684 = color.xyz;\n            }\n            c = vec4(_3684, _3682);\n        }\n    }\n    vec4 _4542 = c;\n    _4542.w = _4542.w * _3557;\n    c = _4542;\n    if (_3577 || (shape_rs.y > 0.0))\n    {\n        float _3725 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3734 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3734 + vec3(_3725 * 0.0039215688593685626983642578125);\n            vec3 _3740 = fa_srgb_to_linear(param_4);\n            vec4 _4545 = c;\n            _4545.x = _3740.x;\n            _4545.y = _3740.y;\n            _4545.z = _3740.z;\n            c = _4545;\n        }\n        else\n        {\n            vec4 _3750 = c;\n            vec3 _3753 = _3750.xyz + vec3(_3725 * 0.0039215688593685626983642578125);\n            vec4 _4552 = _3750;\n            _4552.x = _3753.x;\n            _4552.y = _3753.y;\n            _4552.z = _3753.z;\n            c = _4552;\n        }\n        vec4 _4557 = c;\n        _4557.w = clamp(_4557.w + ((_3725 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4557.w)), 0.0, 1.0);\n        c = _4557;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3249 = vec2(quad_fs_params[62].x, 0.0);\n    vec4 _3251 = texture(tex_smp, fa_fx_p - _3249);\n    float _3252 = _3251.w;\n    vec4 _3262 = texture(tex_smp, fa_fx_p + _3249);\n    float _3263 = _3262.w;\n    vec2 _3271 = vec2(0.0, quad_fs_params[62].y);\n    vec4 _3273 = texture(tex_smp, fa_fx_p - _3271);\n    float _3274 = _3273.w;\n    vec4 _3284 = texture(tex_smp, fa_fx_p + _3271);\n    float _3285 = _3284.w;\n    float _3300 = _3252 - _3263;\n    float _3303 = _3285 - _3274;\n    float _3313 = cos(params.y);\n    float _3315 = sin(params.y);\n    vec2 _3341 = ((vec2(_3313, _3315) * _3300) + ((vec2(-_3315, _3313) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3303)) / vec2(max(length(vec2(_3300, _3303)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3387 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3390 = length(_3387);\n            att = pow(clamp(1.0 - (_3390 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3387 / vec2(max(_3390, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3387;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3387;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3341, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[61].xyz) * (a0 * (1.0 - min(min(_3252, _3263), min(_3274, _3285))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _756 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _760 = _756.y;\n    return vec2(_756.x, mix(_760, 1.0 - _760, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _798 = base_mode < 0.5;\n    bool _809;\n    if (!_798)\n    {\n        _809 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _809 = _798;\n    }\n    float _810;\n    if (_809)\n    {\n        _810 = shape_half.x;\n    }\n    else\n    {\n        _810 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _810);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = i.life;\n    s.color.y = i.life;\n    s.color.z = i.life;\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    bool _862 = p.x >= lo.x;\n    bool _870;\n    if (_862)\n    {\n        _870 = p.y >= lo.y;\n    }\n    else\n    {\n        _870 = _862;\n    }\n    bool _878;\n    if (_870)\n    {\n        _878 = p.x <= hi.x;\n    }\n    else\n    {\n        _878 = _870;\n    }\n    bool _886;\n    if (_878)\n    {\n        _886 = p.y <= hi.y;\n    }\n    else\n    {\n        _886 = _878;\n    }\n    return _886 ? textureLod(tex_smp, clamp(p, lo, hi), 0.0).w : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1092 = floor(p);\n    vec2 _1095 = fract(p);\n    vec2 _1104 = (_1095 * _1095) * (vec2(3.0) - (_1095 * 2.0));\n    vec2 param = _1092;\n    vec2 param_1 = _1092 + vec2(1.0, 0.0);\n    float _1115 = _1104.x;\n    vec2 param_2 = _1092 + vec2(0.0, 1.0);\n    vec2 param_3 = _1092 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1115), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1115), _1104.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _895 = float((i % 3) - 1);\n    vec2 d = vec2(_895, float((i / 3) - 1));\n    bool _903 = _895 != 0.0;\n    bool _909;\n    if (_903)\n    {\n        _909 = d.y != 0.0;\n    }\n    else\n    {\n        _909 = _903;\n    }\n    if (_909 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _972;\n    for (int k = 1; k <= rings; k++)\n    {\n        float _940 = (w * float(k)) / float(rings);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _940;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _940) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _970 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _972 = min(m, _970);\n            }\n            else\n            {\n                _972 = max(m, _970);\n            }\n            m = _972;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _993 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1009 = (radius * float(k)) / _993;\n        float _1016 = 1.0 - (float(k - 1) / _993);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1009) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1016 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_993 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2129 = fa_fx_p - fa_fx_lo;\n    vec2 _2134 = _2129 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2138 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2139 = fa_fx_lo - _2138;\n    vec2 _2144 = fa_fx_hi + _2138;\n    bool _2152 = fa_fx_p.x >= _2139.x;\n    bool _2160;\n    if (_2152)\n    {\n        _2160 = fa_fx_p.y >= _2139.y;\n    }\n    else\n    {\n        _2160 = _2152;\n    }\n    bool _2168;\n    if (_2160)\n    {\n        _2168 = fa_fx_p.x <= _2144.x;\n    }\n    else\n    {\n        _2168 = _2160;\n    }\n    bool _2176;\n    if (_2168)\n    {\n        _2176 = fa_fx_p.y <= _2144.y;\n    }\n    else\n    {\n        _2176 = _2168;\n    }\n    bool inside = _2176;\n    bool _2178 = !_2176;\n    bool _2184;\n    if (_2178)\n    {\n        _2184 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2184 = _2178;\n    }\n    if (_2184)\n    {\n        vec2 _2191 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2191;\n        bool _2196 = fa_fx_in(param);\n        bool _2205;\n        if (!_2196)\n        {\n            vec2 param_1 = fa_fx_p + _2191;\n            _2205 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2205 = _2196;\n        }\n        inside = _2205;\n    }\n    float _2208;\n    if (inside)\n    {\n        _2208 = c.w;\n    }\n    else\n    {\n        _2208 = 0.0;\n    }\n    float alpha = _2208;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2139;\n    vec2 param_4 = _2144;\n    float _2225 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2129) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2268 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2275 = smoothstep(_2268, _2268 + 0.0199999995529651641845703125, n);\n        float _2279 = _2268 + fa_fx_dis_b.x;\n        alpha *= _2275;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2299 = scene_rgb(param_6);\n        rgb = mix(rgb, _2299, vec3(((1.0 - smoothstep(_2279, _2279 + 0.0199999995529651641845703125, n)) * _2275) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2338 = ((dot(_2134 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2349 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2355 = smoothstep(_2349, _2349 + 0.0199999995529651641845703125, _2338);\n        float _2359 = _2349 + fa_fx_burn_c.x;\n        alpha *= _2355;\n        vec3 _2398 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2402 = scene_rgb(param_7);\n        vec3 _2405 = mix(_2398, _2402, vec3((((1.0 - smoothstep(_2359, _2359 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2338)) * _2355) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2405;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2410 = scene_rgb(param_8);\n        rgb = mix(_2405, _2410, vec3(((1.0 - smoothstep(_2359, _2359 + 0.0199999995529651641845703125, _2338)) * _2355) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if ((fa_fx_mask & 65536) != 0)\n    {\n        float _2427 = cos(fa_fx_grad_b.w);\n        float _2430 = sin(fa_fx_grad_b.w);\n        vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2134 - vec2(0.5), vec2(_2427, _2430)) / ((abs(_2427) + abs(_2430)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n        vec3 _2458 = scene_rgb(param_9);\n        rgb = mix(rgb, _2458, vec3(fa_fx_grad_a.w));\n    }\n    if ((fa_fx_mask & 32768) != 0)\n    {\n        float _2495 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + (fa_fx_holo_b.z * fa_fx_time)));\n        vec2 param_10 = vec2(mod(floor(fa_fx_time * 24.0), 1024.0), 7.0);\n        vec3 param_11 = fa_fx_holo_a.xyz;\n        vec3 _2514 = scene_rgb(param_11);\n        rgb = mix(rgb, ((_2514 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2495))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n        alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2495), fa_fx_holo_a.w);\n    }\n    if ((fa_fx_mask & 2) != 0)\n    {\n        vec2 param_12 = fa_fx_p;\n        vec2 param_13 = _2139;\n        vec2 param_14 = _2144;\n        vec2 param_15 = fa_fx_upp;\n        float param_16 = fa_fx_inner_b.x;\n        int param_17 = int(fa_fx_inner_b.y + 0.5);\n        bool param_18 = true;\n        vec3 param_19 = fa_fx_inner_a.xyz;\n        vec3 _2573 = scene_rgb(param_19);\n        rgb = mix(rgb, _2573, vec3((_2225 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n    }\n    if ((fa_fx_mask & 4) != 0)\n    {\n        vec3 param_20 = fa_fx_flash_a.xyz;\n        vec3 _2592 = scene_rgb(param_20);\n        rgb = mix(rgb, _2592, vec3(fa_fx_flash_a.w));\n    }\n    if ((fa_fx_mask & 8) != 0)\n    {\n        float _2625 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n        float _2631 = 0.5 * _2625;\n        vec3 param_21 = fa_fx_shine_a.xyz;\n        vec3 _2649 = scene_rgb(param_21);\n        rgb = mix(rgb, _2649, vec3((1.0 - smoothstep(0.0, _2631, abs(((dot(_2134 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2625, 1.0 + _2631, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n    }\n    float _2660 = color.w * fade;\n    vec4 acc = vec4(0.0);\n    if ((fa_fx_mask & 128) != 0)\n    {\n        int _2679 = int(fa_fx_shad_b.w + 0.5);\n        vec2 _2683 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n        vec2 param_22 = _2683;\n        vec2 param_23 = _2139;\n        vec2 param_24 = _2144;\n        float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n        for (int i = 0; i < _2679; i++)\n        {\n            int param_25 = i + (i / 4);\n            float param_26 = 99.0;\n            vec2 param_27 = _2683 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n            vec2 param_28 = _2139;\n            vec2 param_29 = _2144;\n            s += fa_fx_a(param_27, param_28, param_29);\n        }\n        float _2735 = ((s / (2.0 + float(_2679))) * fa_fx_shad_a.w) * _2660;\n        vec3 param_30 = fa_fx_shad_a.xyz;\n        vec3 _2739 = scene_rgb(param_30);\n        acc = vec4(_2739 * _2735, _2735);\n    }\n    if ((fa_fx_mask & 16) != 0)\n    {\n        vec2 param_31 = fa_fx_p;\n        vec2 param_32 = _2139;\n        vec2 param_33 = _2144;\n        vec2 param_34 = fa_fx_upp;\n        float param_35 = fa_fx_glow_b.x;\n        int param_36 = int(fa_fx_glow_b.y + 0.5);\n        float _2775 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2660;\n        vec3 param_37 = fa_fx_glow_a.xyz;\n        vec3 _2779 = scene_rgb(param_37);\n        acc = vec4(_2779 * _2775, _2775) + (acc * (1.0 - _2775));\n    }\n    if ((fa_fx_mask & 1) != 0)\n    {\n        vec2 param_38 = fa_fx_p;\n        vec2 param_39 = _2139;\n        vec2 param_40 = _2144;\n        vec2 param_41 = fa_fx_upp;\n        float param_42 = fa_fx_outl_b.x;\n        int param_43 = int(fa_fx_outl_b.y + 0.5);\n        bool param_44 = false;\n        float _2824 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2225)) * fa_fx_outl_a.w) * _2660;\n        vec3 param_45 = fa_fx_outl_a.xyz;\n        vec3 _2828 = scene_rgb(param_45);\n        acc = vec4(_2828 * _2824, _2824) + (acc * (1.0 - _2824));\n    }\n    vec4 _2849 = acc;\n    vec4 _2853 = vec4(rgb * alpha, alpha) + (_2849 * (1.0 - alpha));\n    acc = _2853;\n    vec3 _2857;\n    if (_2853.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2857 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _2857 = rgb;\n    }\n    return vec4(_2857, acc.w);\n}\n\nvoid main()\n{\n    bool _3775 = fa_fx_v > 0.5;\n    if (_3775)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3787 = params.x > 31.5;\n    if (_3787)\n    {\n        mode -= 32.0;\n    }\n    float _3795 = mode;\n    bool _3797 = _3795 > 15.5;\n    if (_3797)\n    {\n        mode -= 16.0;\n    }\n    float _3805 = mode;\n    bool _3807 = _3805 > 7.5;\n    if (_3807)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3797)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3797)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _3865 = fa_fx_color();\n                vec4 _3867 = _3865 * color;\n                vec4 param_4 = _3867;\n                float param_5 = mode;\n                float _3874 = _3867.w;\n                frag_color = vec4(lit_color(param_4, param_5), _3874);\n                if (quad_fs_params[61].w > 0.5)\n                {\n                    float param_6 = _3874;\n                    float param_7 = mode;\n                    vec4 _3890 = frag_color;\n                    vec3 _3892 = _3890.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _3892.x;\n                    frag_color.y = _3892.y;\n                    frag_color.z = _3892.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                }\n                else\n                {\n                    float _3922 = length(uv);\n                    float _3925 = fwidth(_3922);\n                    float _3926 = max(_3925, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _3922) / _3926) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _3922) / _3926) + 0.5, 0.0, 1.0) * clamp(((_3922 - params.y) / _3926) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _3966 = clamp(1.0 - _3922, 0.0, 1.0);\n                            cov = (_3966 * _3966) * (3.0 - (2.0 * _3966));\n                        }\n                    }\n                    vec3 _3975;\n                    if (_3797)\n                    {\n                        vec4 param_8 = color;\n                        float param_9 = 5.0;\n                        _3975 = lit_color(param_8, param_9);\n                    }\n                    else\n                    {\n                        _3975 = color.xyz;\n                    }\n                    frag_color = vec4(_3975, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[59].w > 0.5)\n    {\n        vec3 e = quad_fs_params[59].xyz;\n        if (quad_fs_params[59].w > 1.5)\n        {\n            vec3 param_10 = texture(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[60].xy) + quad_fs_params[60].zw).xyz;\n            float param_11 = quad_fs_params[59].w - 2.0;\n            vec3 _4030 = fa_tex_fix(param_10, param_11);\n            e *= _4030;\n        }\n        vec4 _4034 = frag_color;\n        vec3 _4036 = _4034.xyz + e;\n        frag_color.x = _4036.x;\n        frag_color.y = _4036.y;\n        frag_color.z = _4036.z;\n    }\n    float param_12 = mode;\n    QuadInput _4046 = fa_quad_input(param_12);\n    vec4 _4371 = frag_color;\n    fa_inst_load();\n    QuadInput param_13 = QuadInput(fa_fx_p, _4046.color, _4046.world_pos, _4046.screen_uv, _4046.time, _4046.mode, _4046.custom, _4046.life);\n    QuadSurface param_14 = QuadSurface(_4371);\n    fragment(param_13, param_14);\n    _4371 = param_14.color;\n    frag_color = param_14.color;\n    if (_3775)\n    {\n        vec4 param_15 = frag_color;\n        frag_color = fa_fx_apply(param_15);\n    }\n    if (_3787)\n    {\n        vec4 _4071 = frag_color;\n        vec3 param_16 = color2.xyz;\n        vec3 _4076 = scene_rgb(param_16);\n        vec3 _4080 = mix(_4071.xyz, _4076, vec3(color2.w));\n        frag_color.x = _4080.x;\n        frag_color.y = _4080.y;\n        frag_color.z = _4080.z;\n    }\n    if (_3807)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4103 = quad_fs_params[53].w > 0.0;\n    bool _4111;\n    if (!_4103)\n    {\n        _4111 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4111 = _4103;\n    }\n    if (_4111)\n    {\n        vec3 _4125 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4131 = dot(_4125, quad_fs_params[55].xyz);\n        bool _4135 = quad_fs_params[55].w > 0.5;\n        float _4136;\n        if (_4135)\n        {\n            _4136 = _4131;\n        }\n        else\n        {\n            _4136 = length(_4125);\n        }\n        float _4148 = _4136 - quad_fs_params[54].x;\n        if (_4148 > 0.0)\n        {\n            float _4157 = quad_fs_params[53].w * _4148;\n            float tau = _4157 * _4157;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4173;\n                if (_4135)\n                {\n                    _4173 = world_xy.y - (quad_fs_params[55].y * _4131);\n                }\n                else\n                {\n                    _4173 = quad_fs_params[56].y;\n                }\n                float _4194 = mix(_4173, world_xy.y, clamp(quad_fs_params[54].x / _4136, 0.0, 1.0));\n                float _4198 = world_xy.y - _4194;\n                float _4203 = _4194 - quad_fs_params[54].z;\n                float _4208 = world_xy.y - quad_fs_params[54].z;\n                bool _4211 = _4203 <= 0.0;\n                bool _4212 = !_4211;\n                bool _4218;\n                if (_4212)\n                {\n                    _4218 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4218 = _4211;\n                }\n                float _4219;\n                if (_4218)\n                {\n                    _4219 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4219 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4203, 80.0));\n                }\n                bool _4246;\n                if (_4212)\n                {\n                    _4246 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4246 = _4211;\n                }\n                float _4247;\n                if (_4246)\n                {\n                    _4247 = quad_fs_params[54].y * _4203;\n                }\n                else\n                {\n                    _4247 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4203, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4272 = _4208 <= 0.0;\n                bool _4279;\n                if (!_4272)\n                {\n                    _4279 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4279 = _4272;\n                }\n                float _4280;\n                if (_4279)\n                {\n                    _4280 = quad_fs_params[54].y * _4208;\n                }\n                else\n                {\n                    _4280 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4208, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4307;\n                if (abs(_4198) < 0.001000000047497451305389404296875)\n                {\n                    _4307 = _4219;\n                }\n                else\n                {\n                    _4307 = (_4280 - _4247) / _4198;\n                }\n                tau += (_4148 * max(_4307, 0.0));\n            }\n            vec4 _4330 = frag_color;\n            vec3 _4338 = mix(_4330.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4338.x;\n            frag_color.y = _4338.y;\n            frag_color.z = _4338.z;\n        }\n    }\n}\n\n",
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
            "inst_name": "_750",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 101,
                "offset": 0,
                "glsl_name": "quad_fs_params"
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nlayout(binding = 0) uniform sampler2D tex_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _138 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _144 = _138.y;\n    return vec2(_138.x, mix(_144, 1.0 - _144, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _188 = base_mode < 0.5;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _200);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = i.life;\n    s.color.y = i.life;\n    s.color.z = i.life;\n}\n\nvoid main()\n{\n    vec4 _234 = texture(tex_smp, uv);\n    vec3 param = _234.xyz;\n    float param_1 = xform.y;\n    vec3 _245 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_245, _234.w) * color;\n    float param_2 = 0.0;\n    vec4 _301 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_301);\n    fragment(param_3, param_4);\n    _301 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "inst_name": "_131",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 101,
                "offset": 0,
                "glsl_name": "quad_fs_params"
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
