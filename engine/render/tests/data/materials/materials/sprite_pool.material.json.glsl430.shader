{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "b5574d07b91d663032e15fb72c1ebfe85f7561d5e467ae21e59bb2be72a59635",
  "slang": "glsl430",
  "params": [
    "reflection",
    "refraction",
    "size",
    "strength",
    "tint",
    "waveAmplitude",
    "waveLength",
    "waveSpeed"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nuniform vec4 vs_params[8];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _174 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _174;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[107];\nuniform vec4 fa_material[8];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 8) uniform sampler2D fa_scene_tex_light_smp;\nlayout(binding = 9) uniform sampler2D fa_fg_tex_shadow_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1488 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1498 = _1488 + vec3(dot(_1488, _1488.yzx + vec3(33.3300018310546875)));\n    return fract((_1498.x + _1498.y) * _1498.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1582 = int(fa_fx_v + 0.5);\n    int t = _1582;\n    int param = _1582;\n    vec4 _1586 = fa_fx_texel(param);\n    vec4 h0 = _1586;\n    fa_fx_glyph = _1586.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1612 = t;\n        int _1613 = _1612 + int(h0.x - 0.5);\n        t = _1613;\n        int param_2 = _1613;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1621 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1626 = fa_fx_texel(param_4);\n    t += 3;\n    int _1633 = int(h0.x + 0.5);\n    fa_fx_mask = _1633;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1626.xy;\n    vec2 cell = gcell;\n    vec2 _1648;\n    if (fa_fx_glyph)\n    {\n        _1648 = gframe.xy;\n    }\n    else\n    {\n        _1648 = _1621.xy;\n    }\n    vec2 lo = _1648;\n    vec2 _1659;\n    if (fa_fx_glyph)\n    {\n        _1659 = gframe.zw;\n    }\n    else\n    {\n        _1659 = _1621.zw;\n    }\n    vec2 hi = _1659;\n    if (h0.y > 0.5)\n    {\n        vec2 _1675 = _1621.xy;\n        vec2 _1678 = _1621.zw;\n        vec2 _1682 = floor(((uv - _1675) / _1678) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1682;\n        vec2 _1689 = _1675 + (_1682 * _1678);\n        lo = _1689;\n        hi = _1689 + _1626.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1633 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1633 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1633 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1633 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1633 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1633 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1633 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1633 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1837 = (_1633 & 256) != 0;\n    if (_1837)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1633 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1861 = (_1633 & 1024) != 0;\n    if (_1861)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1873 = (_1633 & 2048) != 0;\n    if (_1873)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1885 = (_1633 & 4096) != 0;\n    if (_1885)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1633 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1633 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1633 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1633 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1964 = (_1633 & 131072) != 0;\n    if (_1964)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1633 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1993 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1873)\n        {\n            float _2007 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _2012 = (lo + hi) * 0.5;\n            p = _2012 + ((p - _2012) * vec2(1.0 / _2007, _2007));\n        }\n        if (_1964)\n        {\n            float _2032;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _2032 = 1.0 - _1993.y;\n            }\n            else\n            {\n                _2032 = _1993.y;\n            }\n            float _2042 = clamp(_2032, 0.0, 1.0);\n            vec2 _5041 = p;\n            _5041.x = _5041.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _2042) * _2042) * fa_fx_upp.x);\n            p = _5041;\n        }\n        if (_1861)\n        {\n            vec2 _2076 = (p - lo) / fa_fx_upp;\n            float _2081 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _2085 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_2076.y * _2081) + _2085), fa_fx_wave.y * sin((_2076.x * _2081) + _2085)) * fa_fx_upp);\n        }\n        if (_1837)\n        {\n            float _2130 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_2130, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_2130 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _5050 = p;\n                _5050.x = _5050.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _5050;\n            }\n        }\n        if (_1885)\n        {\n            vec2 _2179 = (p - lo) / fa_fx_upp;\n            vec2 _2185 = (hi - lo) / fa_fx_upp;\n            vec2 _2204 = lo + ((floor((floor(_2179 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _2207 = _2179.x;\n            bool _2208 = _2207 >= 0.0;\n            bool _2214;\n            if (_2208)\n            {\n                _2214 = _2179.y >= 0.0;\n            }\n            else\n            {\n                _2214 = _2208;\n            }\n            bool _2222;\n            if (_2214)\n            {\n                _2222 = _2207 <= _2185.x;\n            }\n            else\n            {\n                _2222 = _2214;\n            }\n            bool _2230;\n            if (_2222)\n            {\n                _2230 = _2179.y <= _2185.y;\n            }\n            else\n            {\n                _2230 = _2222;\n            }\n            vec2 _2232;\n            if (_2230)\n            {\n                vec2 _2238 = fa_fx_upp * 0.5;\n                _2232 = clamp(_2204, lo + _2238, hi - _2238);\n            }\n            else\n            {\n                _2232 = _2204;\n            }\n            p = _2232;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _985 = fa_linear_to_srgb(param);\n        c = _985;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _993 = fa_srgb_to_linear(param_1);\n            c = _993;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _2254 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _2254.x);\n    }\n    vec3 param = _2254.xyz;\n    float param_1 = xform.y;\n    vec3 _2268 = fa_tex_fix(param, param_1);\n    return vec4(_2268, _2254.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _2280 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _2286 = _2280.x;\n    bool _2288 = p.x >= (fa_fx_lo.x - _2286);\n    bool _2299;\n    if (_2288)\n    {\n        _2299 = p.y >= (fa_fx_lo.y - _2280.y);\n    }\n    else\n    {\n        _2299 = _2288;\n    }\n    bool _2310;\n    if (_2299)\n    {\n        _2310 = p.x <= (fa_fx_hi.x + _2286);\n    }\n    else\n    {\n        _2310 = _2299;\n    }\n    bool _2321;\n    if (_2310)\n    {\n        _2321 = p.y <= (fa_fx_hi.y + _2280.y);\n    }\n    else\n    {\n        _2321 = _2310;\n    }\n    return _2321;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _1030 = fa_srgb_to_linear(param);\n        c = _1030;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _2335;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _2341 = fa_linear_to_srgb(param);\n            _2335 = _2341;\n        }\n        else\n        {\n            _2335 = c;\n        }\n        vec3 res = c;\n        int _2354 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2354; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2378 = fa_fx_texel(param_2);\n            vec3 param_3 = _2378.xyz;\n            vec3 _2393 = scene_rgb(param_3);\n            res = mix(res, _2393, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2335, fa_fx_texel(param_1).xyz))) * _2378.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _5066 = t;\n        _5066.w = 0.0;\n        t = _5066;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2463 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2467 = fa_fx_p - _2463;\n        vec2 param_2 = _2467;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2473 = fa_fx_p + _2463;\n        vec2 param_3 = _2473;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2467;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _5068 = tr;\n            _5068.w = 0.0;\n            tr = _5068;\n        }\n        vec2 param_5 = _2473;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _5070 = tb;\n            _5070.w = 0.0;\n            tb = _5070;\n        }\n        float _2502 = max(t.w, max(tr.w, tb.w));\n        vec3 _2523;\n        if (_2502 > 9.9999997473787516355514526367188e-06)\n        {\n            _2523 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2502);\n        }\n        else\n        {\n            _2523 = t.xyz;\n        }\n        t = vec4(_2523, _2502);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2546 = fa_fx_recolor(param_6);\n        vec4 _5081 = t;\n        _5081.x = _2546.x;\n        _5081.y = _2546.y;\n        _5081.z = _2546.z;\n        t = _5081;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _1004 = texture(tex_smp, p);\n    vec3 param = _1004.xyz;\n    float param_1 = xform.y;\n    vec3 _1014 = fa_tex_fix(param, param_1);\n    return vec4(_1014, _1004.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2558;\n    if (fa_fx_v > 0.5)\n    {\n        _2558 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2558 = tex_color(param);\n    }\n    return _2558;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3379 = (world_xy * quad_fs_params[101].xy) + quad_fs_params[101].zw;\n    vec4 _3386 = textureLod(fx_gi_tex_light_smp, _3379, 0.0);\n    float _3389 = _3379.x;\n    bool _3390 = _3389 >= 0.0;\n    bool _3396;\n    if (_3390)\n    {\n        _3396 = _3379.y >= 0.0;\n    }\n    else\n    {\n        _3396 = _3390;\n    }\n    bool _3402;\n    if (_3396)\n    {\n        _3402 = _3389 <= 1.0;\n    }\n    else\n    {\n        _3402 = _3396;\n    }\n    bool _3408;\n    if (_3402)\n    {\n        _3408 = _3379.y <= 1.0;\n    }\n    else\n    {\n        _3408 = _3402;\n    }\n    bool _3415;\n    if (_3408)\n    {\n        _3415 = _3386.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3415 = _3408;\n    }\n    vec3 _3416;\n    if (_3415)\n    {\n        _3416 = (_3386.xyz / vec3(_3386.w)) * quad_fs_params[102].x;\n    }\n    else\n    {\n        _3416 = vec3(0.0);\n    }\n    return _3416;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _504 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_504.x * 255.0) + 0.5) * 256.0) + floor((_504.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _601 = floor(tt);\n    float _611 = _601 - (1024.0 * floor(_601 * 0.0009765625));\n    float _614 = _611 + 1.0;\n    float i1 = _614;\n    if (_614 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _611;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _601);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _651 = length(d);\n    float result = 1.0;\n    if (_651 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _662 = atan(d.y, d.x);\n        float a = _662;\n        float _665;\n        if (_662 < 0.0)\n        {\n            _665 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _665 = a;\n        }\n        a = _665;\n        float _675 = _665 * 162.9746551513671875;\n        float _684 = min((size * 10.0) / _651, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _709 = floor(_675 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _684));\n            float param = v;\n            float param_1 = _709 - (1024.0 * floor(_709 * 0.0009765625));\n            float _723 = shadow_texel(param, param_1) * radius;\n            if (_723 < _651)\n            {\n                sum += _723;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _754 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _651)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _772 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _778 = 1.0 - (0.800000011920928955078125 * abs(_772));\n                float param_2 = v;\n                float param_3 = _675 + (_772 * _754);\n                float param_4 = _651;\n                float param_5 = radius;\n                acc += (_778 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _778;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _525 = length(d);\n    if (_525 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _536 = atan(d.y, d.x);\n    float a = _536;\n    float _539;\n    if (_536 < 0.0)\n    {\n        _539 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _539 = a;\n    }\n    a = _539;\n    float _551 = _539 * 162.9746551513671875;\n    float _556 = min(floor(_551), 1023.0);\n    float _563 = _556 + 1.0;\n    float i1 = _563;\n    if (_563 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _556;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _525) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _525) + 0.5, 0.0, 1.0), _551 - _556);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _858 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _862 = _858.x + 0.5;\n    vec2 c = vec2(_862, 0.5 - _858.y);\n    bool _870 = _862 >= 0.0;\n    bool _876;\n    if (_870)\n    {\n        _876 = c.x <= 1.0;\n    }\n    else\n    {\n        _876 = _870;\n    }\n    bool _882;\n    if (_876)\n    {\n        _882 = c.y >= 0.0;\n    }\n    else\n    {\n        _882 = _876;\n    }\n    bool _888;\n    if (_882)\n    {\n        _888 = c.y <= 1.0;\n    }\n    else\n    {\n        _888 = _882;\n    }\n    vec2 _890 = c;\n    vec2 _895 = clamp(_890, vec2(0.001953125), vec2(0.998046875));\n    c = _895;\n    return vec3(cell.x + (_895.x * cell.w), cell.y + (_895.y * cell.z), float(_888));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 65].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 65];\n    vec4 param_1 = quad_fs_params[i * 1 + 81];\n    vec2 param_2 = d;\n    vec3 _3355 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _3355.xy, 0.0);\n    return cookie_value(param_3) * _3355.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3438 = quad_fs_params[0].y > 0.5;\n    if (_3438)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3474 = fa_tex_fix(param, param_1);\n        vec3 _3477 = (_3474 * 2.0) - vec3(1.0);\n        float _3484 = cos(params.y);\n        float _3486 = sin(params.y);\n        n = normalize(vec3((vec2(_3484, _3486) * _3477.x) + ((vec2(-_3486, _3484) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3477.y), max(_3477.z, 0.0500000007450580596923828125)));\n    }\n    bool _3519 = !_3438;\n    bool _3525;\n    if (_3519)\n    {\n        _3525 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3525 = _3519;\n    }\n    vec3 _3528;\n    if (_3525)\n    {\n        _3528 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3528 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3528;\n    if (quad_fs_params[102].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3553;\n    if (_3525)\n    {\n        _3553 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3553 = _3525;\n    }\n    if (_3553)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3679;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3590;\n        if (!_3525)\n        {\n            _3590 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3590 = _3525;\n        }\n        if (_3590)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3616 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3616) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3635 = vec3(_3616, quad_fs_params[i * 1 + 5].z);\n            l = _3635 / vec3(max(length(_3635), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3616;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3616;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3438)\n        {\n            _3679 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3679 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3679));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3938 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3942 = uv * _3938;\n    float _3948 = _3938.x;\n    float _3950 = _3938.y;\n    float _3952 = clamp(shape_rs.x, 0.0, min(_3948, _3950));\n    vec2 _3963 = (abs(_3942) - _3938) + vec2(_3952);\n    float d = (length(max(_3963, vec2(0.0))) + min(max(_3963.x, _3963.y), 0.0)) - _3952;\n    float ax = params.y;\n    bool _3984 = params.y > 15.0;\n    if (_3984)\n    {\n        ax -= 20.0;\n    }\n    float _3995;\n    if (ax <= (-1.5))\n    {\n        _3995 = (-2.0) - ax;\n    }\n    else\n    {\n        _3995 = 0.0;\n    }\n    if (_3995 > 0.0)\n    {\n        float _4009 = _3995 * 0.5;\n        d = abs(d + _4009) - _4009;\n    }\n    float _4017 = fwidth(d);\n    float _4018 = max(_4017, 9.9999997473787516355514526367188e-05);\n    float _4028 = clamp(0.5 - (d / max(shape_rs.y, _4018)), 0.0, 1.0);\n    float _4033;\n    if (shape_rs.y > _4018)\n    {\n        _4033 = (_4028 * _4028) * (3.0 - (2.0 * _4028));\n    }\n    else\n    {\n        _4033 = _4028;\n    }\n    vec4 c = color;\n    bool _4053 = (_3995 <= 0.0) && (ax > (-0.5));\n    if (_4053)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _4067 = cos(ax);\n            float _4069 = sin(ax);\n            g = ((dot(_3942, vec2(_4067, _4069)) / max((abs(_4067) * _3948) + (abs(_4069) * _3950), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3984)\n        {\n            vec4 _4112 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _4112;\n            vec3 param = _4112.xyz;\n            float param_1 = xform.y;\n            vec3 _4119 = fa_tex_fix(param, param_1);\n            vec4 _5146 = c;\n            _5146.x = _4119.x;\n            _5146.y = _4119.y;\n            _5146.z = _4119.z;\n            c = _5146;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _4131 = scene_rgb(param_2);\n            vec4 _4156 = mix(vec4(color.xyz * color.w, color.w), vec4(_4131 * color2.w, color2.w), vec4(g));\n            float _4158 = _4156.w;\n            vec3 _4160;\n            if (_4158 > 9.9999997473787516355514526367188e-06)\n            {\n                _4160 = _4156.xyz / vec3(_4158);\n            }\n            else\n            {\n                _4160 = color.xyz;\n            }\n            c = vec4(_4160, _4158);\n        }\n    }\n    vec4 _5155 = c;\n    _5155.w = _5155.w * _4033;\n    c = _5155;\n    if (_4053 || (shape_rs.y > 0.0))\n    {\n        float _4205 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _4214 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _4214 + vec3(_4205 * 0.0039215688593685626983642578125);\n            vec3 _4220 = fa_srgb_to_linear(param_4);\n            vec4 _5158 = c;\n            _5158.x = _4220.x;\n            _5158.y = _4220.y;\n            _5158.z = _4220.z;\n            c = _5158;\n        }\n        else\n        {\n            vec4 _4230 = c;\n            vec3 _4233 = _4230.xyz + vec3(_4205 * 0.0039215688593685626983642578125);\n            vec4 _5165 = _4230;\n            _5165.x = _4233.x;\n            _5165.y = _4233.y;\n            _5165.z = _4233.z;\n            c = _5165;\n        }\n        vec4 _5170 = c;\n        _5170.w = clamp(_5170.w + ((_4205 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _5170.w)), 0.0, 1.0);\n        c = _5170;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3716 = vec2(quad_fs_params[64].x, 0.0);\n    vec4 _3720 = textureGrad(tex_smp, fa_fx_p - _3716, fa_fx_ddx, fa_fx_ddy);\n    float _3721 = _3720.w;\n    vec4 _3733 = textureGrad(tex_smp, fa_fx_p + _3716, fa_fx_ddx, fa_fx_ddy);\n    float _3734 = _3733.w;\n    vec2 _3742 = vec2(0.0, quad_fs_params[64].y);\n    vec4 _3746 = textureGrad(tex_smp, fa_fx_p - _3742, fa_fx_ddx, fa_fx_ddy);\n    float _3747 = _3746.w;\n    vec4 _3759 = textureGrad(tex_smp, fa_fx_p + _3742, fa_fx_ddx, fa_fx_ddy);\n    float _3760 = _3759.w;\n    float _3775 = _3721 - _3734;\n    float _3778 = _3760 - _3747;\n    float _3788 = cos(params.y);\n    float _3790 = sin(params.y);\n    vec2 _3816 = ((vec2(_3788, _3790) * _3775) + ((vec2(-_3790, _3788) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3778)) / vec2(max(length(vec2(_3775, _3778)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3862 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3865 = length(_3862);\n            att = pow(clamp(1.0 - (_3865 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3862 / vec2(max(_3865, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3862;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3862;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3816, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[63].xyz) * (a0 * (1.0 - min(min(_3721, _3734), min(_3747, _3760))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _1096 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _1100 = _1096.y;\n    return vec2(_1096.x, mix(_1100, 1.0 - _1100, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _1136 = base_mode < 0.5;\n    bool _1147;\n    if (!_1136)\n    {\n        _1147 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _1147 = _1136;\n    }\n    float _1148;\n    if (_1147)\n    {\n        _1148 = shape_half.x;\n    }\n    else\n    {\n        _1148 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _1148);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_scene_color(vec2 uv_1)\n{\n    if (quad_fs_params[97].x <= 0.0)\n    {\n        return vec4(0.0);\n    }\n    vec2 _1062 = (uv_1 * quad_fs_params[97].xy) + quad_fs_params[97].zw;\n    float _1064 = _1062.y;\n    _1062.y = mix(_1064, 1.0 - _1064, quad_fs_params[60].z);\n    return textureLod(fa_scene_tex_light_smp, clamp(_1062, vec2(0.0), vec2(1.0)), 0.0);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec2 param = i.screen_uv + (vec2(fa_material[1].x + fa_material[3].x, 0.0) * quad_fs_params[60].xy);\n    s.color = vec4(mix(fa_scene_color(param).xyz, fa_material[4].xyz, vec3(fa_material[4].w)), 1.0);\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _1246 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _1251;\n    if (fa_fx_glyph)\n    {\n        _1251 = _1246.x;\n    }\n    else\n    {\n        _1251 = _1246.w;\n    }\n    bool _1264 = p.x >= lo.x;\n    bool _1272;\n    if (_1264)\n    {\n        _1272 = p.y >= lo.y;\n    }\n    else\n    {\n        _1272 = _1264;\n    }\n    bool _1280;\n    if (_1272)\n    {\n        _1280 = p.x <= hi.x;\n    }\n    else\n    {\n        _1280 = _1272;\n    }\n    bool _1288;\n    if (_1280)\n    {\n        _1288 = p.y <= hi.y;\n    }\n    else\n    {\n        _1288 = _1280;\n    }\n    return _1288 ? _1251 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1512 = floor(p);\n    vec2 _1515 = fract(p);\n    vec2 _1524 = (_1515 * _1515) * (vec2(3.0) - (_1515 * 2.0));\n    vec2 param = _1512;\n    vec2 param_1 = _1512 + vec2(1.0, 0.0);\n    float _1535 = _1524.x;\n    vec2 param_2 = _1512 + vec2(0.0, 1.0);\n    vec2 param_3 = _1512 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1535), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1535), _1524.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _1297 = float((i % 3) - 1);\n    vec2 d = vec2(_1297, float((i / 3) - 1));\n    bool _1305 = _1297 != 0.0;\n    bool _1311;\n    if (_1305)\n    {\n        _1311 = d.y != 0.0;\n    }\n    else\n    {\n        _1311 = _1305;\n    }\n    if (_1311 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1341;\n    float _1392;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _1341 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _1341 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1341;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1341) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1390 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1392 = min(m, _1390);\n            }\n            else\n            {\n                _1392 = max(m, _1390);\n            }\n            m = _1392;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1413 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1429 = (radius * float(k)) / _1413;\n        float _1436 = 1.0 - (float(k - 1) / _1413);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1429) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1436 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1413 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2582 = fa_fx_p - fa_fx_lo;\n    vec2 _2587 = _2582 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2591 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2592 = fa_fx_lo - _2591;\n    vec2 _2597 = fa_fx_hi + _2591;\n    bool _2603 = fa_fx_p.x >= _2592.x;\n    bool _2611;\n    if (_2603)\n    {\n        _2611 = fa_fx_p.y >= _2592.y;\n    }\n    else\n    {\n        _2611 = _2603;\n    }\n    bool _2619;\n    if (_2611)\n    {\n        _2619 = fa_fx_p.x <= _2597.x;\n    }\n    else\n    {\n        _2619 = _2611;\n    }\n    bool _2627;\n    if (_2619)\n    {\n        _2627 = fa_fx_p.y <= _2597.y;\n    }\n    else\n    {\n        _2627 = _2619;\n    }\n    bool inside = _2627;\n    bool _2629 = !_2627;\n    bool _2635;\n    if (_2629)\n    {\n        _2635 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2635 = _2629;\n    }\n    if (_2635)\n    {\n        vec2 _2642 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2642;\n        bool _2647 = fa_fx_in(param);\n        bool _2656;\n        if (!_2647)\n        {\n            vec2 param_1 = fa_fx_p + _2642;\n            _2656 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2656 = _2647;\n        }\n        inside = _2656;\n    }\n    float _2659;\n    if (inside)\n    {\n        _2659 = c.w;\n    }\n    else\n    {\n        _2659 = 0.0;\n    }\n    float alpha = _2659;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2592;\n    vec2 param_4 = _2597;\n    float _2676 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2582) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2719 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2726 = smoothstep(_2719, _2719 + 0.0199999995529651641845703125, n);\n        float _2730 = _2719 + fa_fx_dis_b.x;\n        alpha *= _2726;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2750 = scene_rgb(param_6);\n        rgb = mix(rgb, _2750, vec3(((1.0 - smoothstep(_2730, _2730 + 0.0199999995529651641845703125, n)) * _2726) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2789 = ((dot(_2587 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2800 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2806 = smoothstep(_2800, _2800 + 0.0199999995529651641845703125, _2789);\n        float _2810 = _2800 + fa_fx_burn_c.x;\n        alpha *= _2806;\n        vec3 _2850 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2854 = scene_rgb(param_7);\n        vec3 _2857 = mix(_2850, _2854, vec3((((1.0 - smoothstep(_2810, _2810 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2789)) * _2806) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2857;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2862 = scene_rgb(param_8);\n        rgb = mix(_2857, _2862, vec3(((1.0 - smoothstep(_2810, _2810 + 0.0199999995529651641845703125, _2789)) * _2806) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2883 = cos(fa_fx_grad_b.w);\n            float _2886 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2587 - vec2(0.5), vec2(_2883, _2886)) / ((abs(_2883) + abs(_2886)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2914 = scene_rgb(param_9);\n            rgb = mix(rgb, _2914, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2949 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2965 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2965 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2949))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2949), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2592;\n            vec2 param_14 = _2597;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _3024 = scene_rgb(param_19);\n            rgb = mix(rgb, _3024, vec3((_2676 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _3043 = scene_rgb(param_20);\n            rgb = mix(rgb, _3043, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _3076 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _3081 = 0.5 * _3076;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _3099 = scene_rgb(param_21);\n            rgb = mix(rgb, _3099, vec3((1.0 - smoothstep(0.0, _3081, abs(((dot(_2587 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _3076, 1.0 + _3081, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _3115 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _3133 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _3137 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _3137;\n            vec2 param_23 = _2592;\n            vec2 param_24 = _2597;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _3133; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _3137 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2592;\n                vec2 param_29 = _2597;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _3189 = ((s / (2.0 + float(_3133))) * fa_fx_shad_a.w) * _3115;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _3193 = scene_rgb(param_30);\n            acc = vec4(_3193 * _3189, _3189);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2592;\n            vec2 param_33 = _2597;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _3229 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _3115;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _3233 = scene_rgb(param_37);\n            acc = vec4(_3233 * _3229, _3229) + (acc * (1.0 - _3229));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2592;\n            vec2 param_40 = _2597;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _3278 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2676)) * fa_fx_outl_a.w) * _3115;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _3282 = scene_rgb(param_45);\n            acc = vec4(_3282 * _3278, _3278) + (acc * (1.0 - _3278));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _3307 = acc;\n    vec4 _3311 = vec4(rgb * alpha, alpha) + (_3307 * (1.0 - alpha));\n    acc = _3311;\n    vec3 _3315;\n    if (_3311.w > 9.9999997473787516355514526367188e-06)\n    {\n        _3315 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _3315 = rgb;\n    }\n    return vec4(_3315, acc.w);\n}\n\nvec4 fa_fog_slice(vec4 g0, vec4 g1, int k, vec2 s)\n{\n    int _203 = int(g0.w);\n    vec2 _219 = clamp((s * g0.xy) - vec2(0.5), vec2(0.0), g0.xy - vec2(1.0));\n    ivec2 _224 = ivec2(_219);\n    ivec2 _235 = min((_224 + ivec2(1)), (ivec2(g0.xy) - ivec2(1)));\n    vec2 _240 = _219 - vec2(_224);\n    ivec2 _266 = ivec2((k - ((k / _203) * _203)) * int(g0.x), ((k / _203) * int(g0.y)) + int(g1.w));\n    vec4 _298 = vec4(_240.x);\n    return mix(mix(texelFetch(fa_fg_tex_shadow_smp, _266 + _224, 0), texelFetch(fa_fg_tex_shadow_smp, _266 + ivec2(_235.x, _224.y), 0), _298), mix(texelFetch(fa_fg_tex_shadow_smp, _266 + ivec2(_224.x, _235.y), 0), texelFetch(fa_fg_tex_shadow_smp, _266 + _235, 0), _298), vec4(_240.y));\n}\n\nvec4 fa_fog_read(vec4 g0, vec4 g1, vec2 s, float r)\n{\n    float _344 = clamp(r, 0.0, g1.y);\n    float _349;\n    if (_344 < g1.x)\n    {\n        _349 = _344 / g1.x;\n    }\n    else\n    {\n        _349 = 1.0 + (((g0.z - 1.0) * log(_344 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _374 = g0.z - 1.0;\n    int _376 = int(clamp(floor(_349), 0.0, _374));\n    float _380;\n    if (_376 == 0)\n    {\n        _380 = 0.0;\n    }\n    else\n    {\n        _380 = g1.x * exp((g1.z * float(_376 - 1)) / _374);\n    }\n    float _418 = clamp((_344 - _380) / max((g1.x * exp((g1.z * float(_376)) / _374)) - _380, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    vec4 lo = vec4(0.0);\n    if (_376 > 0)\n    {\n        vec4 param = g0;\n        vec4 param_1 = g1;\n        int param_2 = _376 - 1;\n        vec2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    vec4 param_4 = g0;\n    vec4 param_5 = g1;\n    int param_6 = _376;\n    vec2 param_7 = s;\n    vec4 _444 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _447 = _444.w;\n    float _451 = max(_447 - lo.w, 0.0);\n    float _455;\n    if (_451 > 9.9999997473787516355514526367188e-05)\n    {\n        float _459 = -_451;\n        _455 = (1.0 - exp(_459 * _418)) / (1.0 - exp(_459));\n    }\n    else\n    {\n        _455 = _418;\n    }\n    return vec4(mix(lo.xyz, _444.xyz, vec3(_455)), exp(-mix(lo.w, _447, _418)));\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _4259 = fa_fx_v > 0.5;\n    if (_4259)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _4271 = params.x > 31.5;\n    if (_4271)\n    {\n        mode -= 32.0;\n    }\n    float _4279 = mode;\n    bool _4281 = _4279 > 15.5;\n    if (_4281)\n    {\n        mode -= 16.0;\n    }\n    float _4289 = mode;\n    bool _4291 = _4289 > 7.5;\n    if (_4291)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_4281)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_4281)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _4349 = fa_fx_color();\n                vec4 _4351 = _4349 * color;\n                vec4 param_4 = _4351;\n                float param_5 = mode;\n                float _4358 = _4351.w;\n                frag_color = vec4(lit_color(param_4, param_5), _4358);\n                if (quad_fs_params[63].w > 0.5)\n                {\n                    float param_6 = _4358;\n                    float param_7 = mode;\n                    vec4 _4374 = frag_color;\n                    vec3 _4376 = _4374.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4376.x;\n                    frag_color.y = _4376.y;\n                    frag_color.z = _4376.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_4259)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4398 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4402 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4402 * _4398.xyz, color.w * _4398.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4434 = length(uv);\n                    float _4437 = fwidth(_4434);\n                    float _4438 = max(_4437, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4434) / _4438) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4434) / _4438) + 0.5, 0.0, 1.0) * clamp(((_4434 - params.y) / _4438) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4478 = clamp(1.0 - _4434, 0.0, 1.0);\n                            cov = (_4478 * _4478) * (3.0 - (2.0 * _4478));\n                        }\n                    }\n                    vec3 _4487;\n                    if (_4281)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4487 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4487 = color.xyz;\n                    }\n                    frag_color = vec4(_4487, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[61].w > 0.5)\n    {\n        vec3 e = quad_fs_params[61].xyz;\n        if (quad_fs_params[61].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[62].xy) + quad_fs_params[62].zw, fa_fx_ddx * quad_fs_params[62].xy, fa_fx_ddy * quad_fs_params[62].xy).xyz;\n            float param_12 = quad_fs_params[61].w - 2.0;\n            vec3 _4551 = fa_tex_fix(param_11, param_12);\n            e *= _4551;\n        }\n        vec4 _4555 = frag_color;\n        vec3 _4557 = _4555.xyz + e;\n        frag_color.x = _4557.x;\n        frag_color.y = _4557.y;\n        frag_color.z = _4557.z;\n    }\n    float param_13 = mode;\n    QuadInput _4567 = fa_quad_input(param_13);\n    vec4 _4967 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(fa_fx_p, _4567.color, _4567.world_pos, _4567.screen_uv, _4567.time, _4567.mode, _4567.custom, _4567.life);\n    QuadSurface param_15 = QuadSurface(_4967);\n    fragment(param_14, param_15);\n    _4967 = param_15.color;\n    frag_color = param_15.color;\n    if (_4259)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_4271)\n    {\n        vec4 _4592 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4597 = scene_rgb(param_17);\n        vec3 _4601 = mix(_4592.xyz, _4597, vec3(color2.w));\n        frag_color.x = _4601.x;\n        frag_color.y = _4601.y;\n        frag_color.z = _4601.z;\n    }\n    if (_4291)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4624 = quad_fs_params[53].w > 0.0;\n    bool _4632;\n    if (!_4624)\n    {\n        _4632 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4632 = _4624;\n    }\n    if (_4632)\n    {\n        vec3 _4645 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4651 = dot(_4645, quad_fs_params[55].xyz);\n        bool _4655 = quad_fs_params[55].w > 0.5;\n        float _4656;\n        if (_4655)\n        {\n            _4656 = _4651;\n        }\n        else\n        {\n            _4656 = length(_4645);\n        }\n        float _4668 = _4656 - quad_fs_params[54].x;\n        if (_4668 > 0.0)\n        {\n            float _4677 = quad_fs_params[53].w * _4668;\n            float tau = _4677 * _4677;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4693;\n                if (_4655)\n                {\n                    _4693 = world_xy.y - (quad_fs_params[55].y * _4651);\n                }\n                else\n                {\n                    _4693 = quad_fs_params[56].y;\n                }\n                float _4714 = mix(_4693, world_xy.y, clamp(quad_fs_params[54].x / _4656, 0.0, 1.0));\n                float _4718 = world_xy.y - _4714;\n                float _4723 = _4714 - quad_fs_params[54].z;\n                float _4728 = world_xy.y - quad_fs_params[54].z;\n                bool _4731 = _4723 <= 0.0;\n                bool _4732 = !_4731;\n                bool _4738;\n                if (_4732)\n                {\n                    _4738 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4738 = _4731;\n                }\n                float _4739;\n                if (_4738)\n                {\n                    _4739 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4739 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4723, 80.0));\n                }\n                bool _4766;\n                if (_4732)\n                {\n                    _4766 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4766 = _4731;\n                }\n                float _4767;\n                if (_4766)\n                {\n                    _4767 = quad_fs_params[54].y * _4723;\n                }\n                else\n                {\n                    _4767 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4723, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4792 = _4728 <= 0.0;\n                bool _4799;\n                if (!_4792)\n                {\n                    _4799 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4799 = _4792;\n                }\n                float _4800;\n                if (_4799)\n                {\n                    _4800 = quad_fs_params[54].y * _4728;\n                }\n                else\n                {\n                    _4800 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4728, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4827;\n                if (abs(_4718) < 0.001000000047497451305389404296875)\n                {\n                    _4827 = _4739;\n                }\n                else\n                {\n                    _4827 = (_4800 - _4767) / _4718;\n                }\n                tau += (_4668 * max(_4827, 0.0));\n            }\n            vec4 _4850 = frag_color;\n            vec3 _4858 = mix(_4850.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4858.x;\n            frag_color.y = _4858.y;\n            frag_color.z = _4858.z;\n        }\n    }\n    if (quad_fs_params[103].x > 0.0)\n    {\n        vec4 param_18 = quad_fs_params[103];\n        vec4 param_19 = quad_fs_params[104];\n        vec2 param_20 = (gl_FragCoord.xy - quad_fs_params[105].xy) * quad_fs_params[105].zw;\n        float param_21 = length(vec3(world_xy, world_z) - quad_fs_params[106].xyz);\n        vec4 _4905 = fa_fog_read(param_18, param_19, param_20, param_21);\n        vec3 _4910;\n        if (quad_fs_params[106].w < 0.5)\n        {\n            _4910 = _4905.xyz;\n        }\n        else\n        {\n            vec3 _4919;\n            if (quad_fs_params[106].w < 1.5)\n            {\n                _4919 = vec3(0.0);\n            }\n            else\n            {\n                _4919 = vec3(1.0 - _4905.w);\n            }\n            _4910 = _4919;\n        }\n        vec4 _4929 = frag_color;\n        vec3 _4935 = (_4929.xyz * _4905.w) + _4910;\n        frag_color.x = _4935.x;\n        frag_color.y = _4935.y;\n        frag_color.z = _4935.z;\n    }\n}\n\n",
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
            "size": 128,
            "struct_name": "vs_params",
            "inst_name": "_68",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 8,
                "offset": 0,
                "glsl_name": "vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1712,
            "struct_name": "quad_fs_params",
            "inst_name": "_1043",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 107,
                "offset": 0,
                "glsl_name": "quad_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 128,
            "struct_name": "fa_material",
            "inst_name": "_1163",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 8,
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_fg_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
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
            "sampler_type": "nonfiltering"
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
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_fg_tex_shadow_smp",
            "view_name": "fa_fg_tex",
            "sampler_name": "shadow_smp",
            "view_slot": 24,
            "sampler_slot": 2,
            "glsl_name": "fa_fg_tex_shadow_smp"
          }
        ]
      }
    },
    "quad_plain": {
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[107];\nuniform vec4 fa_material[8];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D fa_scene_tex_light_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _106 = fa_linear_to_srgb(param);\n        c = _106;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _115 = fa_srgb_to_linear(param_1);\n            c = _115;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _195 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _199 = _195.y;\n    return vec2(_195.x, mix(_199, 1.0 - _199, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _239 = base_mode < 0.5;\n    bool _250;\n    if (!_239)\n    {\n        _250 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _250 = _239;\n    }\n    float _251;\n    if (_250)\n    {\n        _251 = shape_half.x;\n    }\n    else\n    {\n        _251 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _251);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_scene_color(vec2 uv_1)\n{\n    if (quad_fs_params[97].x <= 0.0)\n    {\n        return vec4(0.0);\n    }\n    vec2 _152 = (uv_1 * quad_fs_params[97].xy) + quad_fs_params[97].zw;\n    float _155 = _152.y;\n    _152.y = mix(_155, 1.0 - _155, quad_fs_params[60].z);\n    return textureLod(fa_scene_tex_light_smp, clamp(_152, vec2(0.0), vec2(1.0)), 0.0);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec2 param = i.screen_uv + (vec2(fa_material[1].x + fa_material[3].x, 0.0) * quad_fs_params[60].xy);\n    s.color = vec4(mix(fa_scene_color(param).xyz, fa_material[4].xyz, vec3(fa_material[4].w)), 1.0);\n}\n\nvoid main()\n{\n    vec4 _334 = texture(tex_smp, uv);\n    vec3 param = _334.xyz;\n    float param_1 = xform.y;\n    vec3 _345 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_345, _334.w) * color;\n    float param_2 = 0.0;\n    vec4 _399 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_399);\n    fragment(param_3, param_4);\n    _399 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "size": 128,
            "struct_name": "vs_params",
            "inst_name": "_68",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 8,
                "offset": 0,
                "glsl_name": "vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1712,
            "struct_name": "quad_fs_params",
            "inst_name": "_130",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 107,
                "offset": 0,
                "glsl_name": "quad_fs_params"
              }
            ]
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 128,
            "struct_name": "fa_material",
            "inst_name": "_267",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 8,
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
