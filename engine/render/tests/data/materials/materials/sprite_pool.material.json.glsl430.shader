{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "cf6eb5b307ea6ff6cfacbf5d8156995d0e4c49d3544cfbc481c272faa335c079",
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
      "vs": "#version 430\n\nuniform vec4 vs_params[7];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _174 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _174;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[102];\nuniform vec4 fa_material[8];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 8) uniform sampler2D fa_scene_tex_light_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1196 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1206 = _1196 + vec3(dot(_1196, _1196.yzx + vec3(33.3300018310546875)));\n    return fract((_1206.x + _1206.y) * _1206.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1290 = int(fa_fx_v + 0.5);\n    int t = _1290;\n    int param = _1290;\n    vec4 _1294 = fa_fx_texel(param);\n    vec4 h0 = _1294;\n    fa_fx_glyph = _1294.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1320 = t;\n        int _1321 = _1320 + int(h0.x - 0.5);\n        t = _1321;\n        int param_2 = _1321;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1329 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1334 = fa_fx_texel(param_4);\n    t += 3;\n    int _1341 = int(h0.x + 0.5);\n    fa_fx_mask = _1341;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1334.xy;\n    vec2 cell = gcell;\n    vec2 _1356;\n    if (fa_fx_glyph)\n    {\n        _1356 = gframe.xy;\n    }\n    else\n    {\n        _1356 = _1329.xy;\n    }\n    vec2 lo = _1356;\n    vec2 _1367;\n    if (fa_fx_glyph)\n    {\n        _1367 = gframe.zw;\n    }\n    else\n    {\n        _1367 = _1329.zw;\n    }\n    vec2 hi = _1367;\n    if (h0.y > 0.5)\n    {\n        vec2 _1383 = _1329.xy;\n        vec2 _1386 = _1329.zw;\n        vec2 _1390 = floor(((uv - _1383) / _1386) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1390;\n        vec2 _1397 = _1383 + (_1390 * _1386);\n        lo = _1397;\n        hi = _1397 + _1334.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1341 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1341 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1341 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1341 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1341 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1341 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1341 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1341 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1545 = (_1341 & 256) != 0;\n    if (_1545)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1341 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1569 = (_1341 & 1024) != 0;\n    if (_1569)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1581 = (_1341 & 2048) != 0;\n    if (_1581)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1593 = (_1341 & 4096) != 0;\n    if (_1593)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1341 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1341 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1341 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1341 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1672 = (_1341 & 131072) != 0;\n    if (_1672)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1341 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1701 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1581)\n        {\n            float _1715 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1720 = (lo + hi) * 0.5;\n            p = _1720 + ((p - _1720) * vec2(1.0 / _1715, _1715));\n        }\n        if (_1672)\n        {\n            float _1740;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1740 = 1.0 - _1701.y;\n            }\n            else\n            {\n                _1740 = _1701.y;\n            }\n            float _1750 = clamp(_1740, 0.0, 1.0);\n            vec2 _4654 = p;\n            _4654.x = _4654.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1750) * _1750) * fa_fx_upp.x);\n            p = _4654;\n        }\n        if (_1569)\n        {\n            vec2 _1784 = (p - lo) / fa_fx_upp;\n            float _1789 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1793 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_1784.y * _1789) + _1793), fa_fx_wave.y * sin((_1784.x * _1789) + _1793)) * fa_fx_upp);\n        }\n        if (_1545)\n        {\n            float _1838 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_1838, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_1838 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4663 = p;\n                _4663.x = _4663.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4663;\n            }\n        }\n        if (_1593)\n        {\n            vec2 _1887 = (p - lo) / fa_fx_upp;\n            vec2 _1893 = (hi - lo) / fa_fx_upp;\n            vec2 _1912 = lo + ((floor((floor(_1887 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1915 = _1887.x;\n            bool _1916 = _1915 >= 0.0;\n            bool _1922;\n            if (_1916)\n            {\n                _1922 = _1887.y >= 0.0;\n            }\n            else\n            {\n                _1922 = _1916;\n            }\n            bool _1930;\n            if (_1922)\n            {\n                _1930 = _1915 <= _1893.x;\n            }\n            else\n            {\n                _1930 = _1922;\n            }\n            bool _1938;\n            if (_1930)\n            {\n                _1938 = _1887.y <= _1893.y;\n            }\n            else\n            {\n                _1938 = _1930;\n            }\n            vec2 _1940;\n            if (_1938)\n            {\n                vec2 _1946 = fa_fx_upp * 0.5;\n                _1940 = clamp(_1912, lo + _1946, hi - _1946);\n            }\n            else\n            {\n                _1940 = _1912;\n            }\n            p = _1940;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _693 = fa_linear_to_srgb(param);\n        c = _693;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _701 = fa_srgb_to_linear(param_1);\n            c = _701;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1962 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _1962.x);\n    }\n    vec3 param = _1962.xyz;\n    float param_1 = xform.y;\n    vec3 _1976 = fa_tex_fix(param, param_1);\n    return vec4(_1976, _1962.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1988 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1994 = _1988.x;\n    bool _1996 = p.x >= (fa_fx_lo.x - _1994);\n    bool _2007;\n    if (_1996)\n    {\n        _2007 = p.y >= (fa_fx_lo.y - _1988.y);\n    }\n    else\n    {\n        _2007 = _1996;\n    }\n    bool _2018;\n    if (_2007)\n    {\n        _2018 = p.x <= (fa_fx_hi.x + _1994);\n    }\n    else\n    {\n        _2018 = _2007;\n    }\n    bool _2029;\n    if (_2018)\n    {\n        _2029 = p.y <= (fa_fx_hi.y + _1988.y);\n    }\n    else\n    {\n        _2029 = _2018;\n    }\n    return _2029;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _738 = fa_srgb_to_linear(param);\n        c = _738;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _2043;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _2049 = fa_linear_to_srgb(param);\n            _2043 = _2049;\n        }\n        else\n        {\n            _2043 = c;\n        }\n        vec3 res = c;\n        int _2062 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2062; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2086 = fa_fx_texel(param_2);\n            vec3 param_3 = _2086.xyz;\n            vec3 _2101 = scene_rgb(param_3);\n            res = mix(res, _2101, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2043, fa_fx_texel(param_1).xyz))) * _2086.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4679 = t;\n        _4679.w = 0.0;\n        t = _4679;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2171 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2175 = fa_fx_p - _2171;\n        vec2 param_2 = _2175;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2181 = fa_fx_p + _2171;\n        vec2 param_3 = _2181;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2175;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4681 = tr;\n            _4681.w = 0.0;\n            tr = _4681;\n        }\n        vec2 param_5 = _2181;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4683 = tb;\n            _4683.w = 0.0;\n            tb = _4683;\n        }\n        float _2210 = max(t.w, max(tr.w, tb.w));\n        vec3 _2231;\n        if (_2210 > 9.9999997473787516355514526367188e-06)\n        {\n            _2231 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2210);\n        }\n        else\n        {\n            _2231 = t.xyz;\n        }\n        t = vec4(_2231, _2210);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2254 = fa_fx_recolor(param_6);\n        vec4 _4694 = t;\n        _4694.x = _2254.x;\n        _4694.y = _2254.y;\n        _4694.z = _2254.z;\n        t = _4694;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _712 = texture(tex_smp, p);\n    vec3 param = _712.xyz;\n    float param_1 = xform.y;\n    vec3 _722 = fa_tex_fix(param, param_1);\n    return vec4(_722, _712.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2266;\n    if (fa_fx_v > 0.5)\n    {\n        _2266 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2266 = tex_color(param);\n    }\n    return _2266;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3088 = (world_xy * quad_fs_params[100].xy) + quad_fs_params[100].zw;\n    vec4 _3095 = textureLod(fx_gi_tex_light_smp, _3088, 0.0);\n    float _3098 = _3088.x;\n    bool _3099 = _3098 >= 0.0;\n    bool _3105;\n    if (_3099)\n    {\n        _3105 = _3088.y >= 0.0;\n    }\n    else\n    {\n        _3105 = _3099;\n    }\n    bool _3111;\n    if (_3105)\n    {\n        _3111 = _3098 <= 1.0;\n    }\n    else\n    {\n        _3111 = _3105;\n    }\n    bool _3117;\n    if (_3111)\n    {\n        _3117 = _3088.y <= 1.0;\n    }\n    else\n    {\n        _3117 = _3111;\n    }\n    bool _3124;\n    if (_3117)\n    {\n        _3124 = _3095.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3124 = _3117;\n    }\n    vec3 _3125;\n    if (_3124)\n    {\n        _3125 = (_3095.xyz / vec3(_3095.w)) * quad_fs_params[101].x;\n    }\n    else\n    {\n        _3125 = vec3(0.0);\n    }\n    return _3125;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _203 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_203.x * 255.0) + 0.5) * 256.0) + floor((_203.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _305 = floor(tt);\n    float _315 = _305 - (1024.0 * floor(_305 * 0.0009765625));\n    float _318 = _315 + 1.0;\n    float i1 = _318;\n    if (_318 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _315;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _305);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _355 = length(d);\n    float result = 1.0;\n    if (_355 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _366 = atan(d.y, d.x);\n        float a = _366;\n        float _369;\n        if (_366 < 0.0)\n        {\n            _369 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _369 = a;\n        }\n        a = _369;\n        float _379 = _369 * 162.9746551513671875;\n        float _388 = min((size * 10.0) / _355, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _414 = floor(_379 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _388));\n            float param = v;\n            float param_1 = _414 - (1024.0 * floor(_414 * 0.0009765625));\n            float _428 = shadow_texel(param, param_1) * radius;\n            if (_428 < _355)\n            {\n                sum += _428;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _460 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _355)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _478 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _484 = 1.0 - (0.800000011920928955078125 * abs(_478));\n                float param_2 = v;\n                float param_3 = _379 + (_478 * _460);\n                float param_4 = _355;\n                float param_5 = radius;\n                acc += (_484 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _484;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _227 = length(d);\n    if (_227 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _240 = atan(d.y, d.x);\n    float a = _240;\n    float _243;\n    if (_240 < 0.0)\n    {\n        _243 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _243 = a;\n    }\n    a = _243;\n    float _255 = _243 * 162.9746551513671875;\n    float _260 = min(floor(_255), 1023.0);\n    float _267 = _260 + 1.0;\n    float i1 = _267;\n    if (_267 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _260;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _227) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _227) + 0.5, 0.0, 1.0), _255 - _260);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _565 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _569 = _565.x + 0.5;\n    vec2 c = vec2(_569, 0.5 - _565.y);\n    bool _577 = _569 >= 0.0;\n    bool _583;\n    if (_577)\n    {\n        _583 = c.x <= 1.0;\n    }\n    else\n    {\n        _583 = _577;\n    }\n    bool _589;\n    if (_583)\n    {\n        _589 = c.y >= 0.0;\n    }\n    else\n    {\n        _589 = _583;\n    }\n    bool _595;\n    if (_589)\n    {\n        _595 = c.y <= 1.0;\n    }\n    else\n    {\n        _595 = _589;\n    }\n    vec2 _597 = c;\n    vec2 _602 = clamp(_597, vec2(0.001953125), vec2(0.998046875));\n    c = _602;\n    return vec3(cell.x + (_602.x * cell.w), cell.y + (_602.y * cell.z), float(_595));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 64].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 64];\n    vec4 param_1 = quad_fs_params[i * 1 + 80];\n    vec2 param_2 = d;\n    vec3 _3063 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _3063.xy, 0.0);\n    return cookie_value(param_3) * _3063.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3146 = quad_fs_params[0].y > 0.5;\n    if (_3146)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3182 = fa_tex_fix(param, param_1);\n        vec3 _3185 = (_3182 * 2.0) - vec3(1.0);\n        float _3192 = cos(params.y);\n        float _3194 = sin(params.y);\n        n = normalize(vec3((vec2(_3192, _3194) * _3185.x) + ((vec2(-_3194, _3192) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3185.y), max(_3185.z, 0.0500000007450580596923828125)));\n    }\n    bool _3227 = !_3146;\n    bool _3233;\n    if (_3227)\n    {\n        _3233 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3233 = _3227;\n    }\n    vec3 _3236;\n    if (_3233)\n    {\n        _3236 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3236 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3236;\n    if (quad_fs_params[101].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3261;\n    if (_3233)\n    {\n        _3261 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3261 = _3233;\n    }\n    if (_3261)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3387;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3298;\n        if (!_3233)\n        {\n            _3298 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3298 = _3233;\n        }\n        if (_3298)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3324 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3324) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3343 = vec3(_3324, quad_fs_params[i * 1 + 5].z);\n            l = _3343 / vec3(max(length(_3343), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3324;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3324;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3146)\n        {\n            _3387 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3387 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3387));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3646 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3650 = uv * _3646;\n    float _3656 = _3646.x;\n    float _3658 = _3646.y;\n    float _3660 = clamp(shape_rs.x, 0.0, min(_3656, _3658));\n    vec2 _3671 = (abs(_3650) - _3646) + vec2(_3660);\n    float d = (length(max(_3671, vec2(0.0))) + min(max(_3671.x, _3671.y), 0.0)) - _3660;\n    float ax = params.y;\n    bool _3692 = params.y > 15.0;\n    if (_3692)\n    {\n        ax -= 20.0;\n    }\n    float _3703;\n    if (ax <= (-1.5))\n    {\n        _3703 = (-2.0) - ax;\n    }\n    else\n    {\n        _3703 = 0.0;\n    }\n    if (_3703 > 0.0)\n    {\n        float _3717 = _3703 * 0.5;\n        d = abs(d + _3717) - _3717;\n    }\n    float _3725 = fwidth(d);\n    float _3726 = max(_3725, 9.9999997473787516355514526367188e-05);\n    float _3736 = clamp(0.5 - (d / max(shape_rs.y, _3726)), 0.0, 1.0);\n    float _3741;\n    if (shape_rs.y > _3726)\n    {\n        _3741 = (_3736 * _3736) * (3.0 - (2.0 * _3736));\n    }\n    else\n    {\n        _3741 = _3736;\n    }\n    vec4 c = color;\n    bool _3761 = (_3703 <= 0.0) && (ax > (-0.5));\n    if (_3761)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3775 = cos(ax);\n            float _3777 = sin(ax);\n            g = ((dot(_3650, vec2(_3775, _3777)) / max((abs(_3775) * _3656) + (abs(_3777) * _3658), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3692)\n        {\n            vec4 _3820 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3820;\n            vec3 param = _3820.xyz;\n            float param_1 = xform.y;\n            vec3 _3827 = fa_tex_fix(param, param_1);\n            vec4 _4759 = c;\n            _4759.x = _3827.x;\n            _4759.y = _3827.y;\n            _4759.z = _3827.z;\n            c = _4759;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3839 = scene_rgb(param_2);\n            vec4 _3864 = mix(vec4(color.xyz * color.w, color.w), vec4(_3839 * color2.w, color2.w), vec4(g));\n            float _3866 = _3864.w;\n            vec3 _3868;\n            if (_3866 > 9.9999997473787516355514526367188e-06)\n            {\n                _3868 = _3864.xyz / vec3(_3866);\n            }\n            else\n            {\n                _3868 = color.xyz;\n            }\n            c = vec4(_3868, _3866);\n        }\n    }\n    vec4 _4768 = c;\n    _4768.w = _4768.w * _3741;\n    c = _4768;\n    if (_3761 || (shape_rs.y > 0.0))\n    {\n        float _3909 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3918 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3918 + vec3(_3909 * 0.0039215688593685626983642578125);\n            vec3 _3924 = fa_srgb_to_linear(param_4);\n            vec4 _4771 = c;\n            _4771.x = _3924.x;\n            _4771.y = _3924.y;\n            _4771.z = _3924.z;\n            c = _4771;\n        }\n        else\n        {\n            vec4 _3934 = c;\n            vec3 _3937 = _3934.xyz + vec3(_3909 * 0.0039215688593685626983642578125);\n            vec4 _4778 = _3934;\n            _4778.x = _3937.x;\n            _4778.y = _3937.y;\n            _4778.z = _3937.z;\n            c = _4778;\n        }\n        vec4 _4783 = c;\n        _4783.w = clamp(_4783.w + ((_3909 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4783.w)), 0.0, 1.0);\n        c = _4783;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3424 = vec2(quad_fs_params[63].x, 0.0);\n    vec4 _3428 = textureGrad(tex_smp, fa_fx_p - _3424, fa_fx_ddx, fa_fx_ddy);\n    float _3429 = _3428.w;\n    vec4 _3441 = textureGrad(tex_smp, fa_fx_p + _3424, fa_fx_ddx, fa_fx_ddy);\n    float _3442 = _3441.w;\n    vec2 _3450 = vec2(0.0, quad_fs_params[63].y);\n    vec4 _3454 = textureGrad(tex_smp, fa_fx_p - _3450, fa_fx_ddx, fa_fx_ddy);\n    float _3455 = _3454.w;\n    vec4 _3467 = textureGrad(tex_smp, fa_fx_p + _3450, fa_fx_ddx, fa_fx_ddy);\n    float _3468 = _3467.w;\n    float _3483 = _3429 - _3442;\n    float _3486 = _3468 - _3455;\n    float _3496 = cos(params.y);\n    float _3498 = sin(params.y);\n    vec2 _3524 = ((vec2(_3496, _3498) * _3483) + ((vec2(-_3498, _3496) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3486)) / vec2(max(length(vec2(_3483, _3486)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3570 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3573 = length(_3570);\n            att = pow(clamp(1.0 - (_3573 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3570 / vec2(max(_3573, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3570;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3570;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3524, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[62].xyz) * (a0 * (1.0 - min(min(_3429, _3442), min(_3455, _3468))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _802 = gl_FragCoord.xy * quad_fs_params[59].xy;\n    float _806 = _802.y;\n    return vec2(_802.x, mix(_806, 1.0 - _806, quad_fs_params[59].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _842 = base_mode < 0.5;\n    bool _853;\n    if (!_842)\n    {\n        _853 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _853 = _842;\n    }\n    float _854;\n    if (_853)\n    {\n        _854 = shape_half.x;\n    }\n    else\n    {\n        _854 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _854);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_scene_color(vec2 uv_1)\n{\n    if (quad_fs_params[96].x <= 0.0)\n    {\n        return vec4(0.0);\n    }\n    vec2 _771 = (uv_1 * quad_fs_params[96].xy) + quad_fs_params[96].zw;\n    float _773 = _771.y;\n    _771.y = mix(_773, 1.0 - _773, quad_fs_params[59].z);\n    return textureLod(fa_scene_tex_light_smp, clamp(_771, vec2(0.0), vec2(1.0)), 0.0);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec2 param = i.screen_uv + (vec2(fa_material[1].x + fa_material[3].x, 0.0) * quad_fs_params[59].xy);\n    s.color = vec4(mix(fa_scene_color(param).xyz, fa_material[4].xyz, vec3(fa_material[4].w)), 1.0);\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _954 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _959;\n    if (fa_fx_glyph)\n    {\n        _959 = _954.x;\n    }\n    else\n    {\n        _959 = _954.w;\n    }\n    bool _972 = p.x >= lo.x;\n    bool _980;\n    if (_972)\n    {\n        _980 = p.y >= lo.y;\n    }\n    else\n    {\n        _980 = _972;\n    }\n    bool _988;\n    if (_980)\n    {\n        _988 = p.x <= hi.x;\n    }\n    else\n    {\n        _988 = _980;\n    }\n    bool _996;\n    if (_988)\n    {\n        _996 = p.y <= hi.y;\n    }\n    else\n    {\n        _996 = _988;\n    }\n    return _996 ? _959 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1220 = floor(p);\n    vec2 _1223 = fract(p);\n    vec2 _1232 = (_1223 * _1223) * (vec2(3.0) - (_1223 * 2.0));\n    vec2 param = _1220;\n    vec2 param_1 = _1220 + vec2(1.0, 0.0);\n    float _1243 = _1232.x;\n    vec2 param_2 = _1220 + vec2(0.0, 1.0);\n    vec2 param_3 = _1220 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1243), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1243), _1232.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _1005 = float((i % 3) - 1);\n    vec2 d = vec2(_1005, float((i / 3) - 1));\n    bool _1013 = _1005 != 0.0;\n    bool _1019;\n    if (_1013)\n    {\n        _1019 = d.y != 0.0;\n    }\n    else\n    {\n        _1019 = _1013;\n    }\n    if (_1019 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1049;\n    float _1100;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _1049 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _1049 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1049;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1049) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1098 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1100 = min(m, _1098);\n            }\n            else\n            {\n                _1100 = max(m, _1098);\n            }\n            m = _1100;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1121 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1137 = (radius * float(k)) / _1121;\n        float _1144 = 1.0 - (float(k - 1) / _1121);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1137) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1144 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1121 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2290 = fa_fx_p - fa_fx_lo;\n    vec2 _2295 = _2290 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2299 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2300 = fa_fx_lo - _2299;\n    vec2 _2305 = fa_fx_hi + _2299;\n    bool _2311 = fa_fx_p.x >= _2300.x;\n    bool _2319;\n    if (_2311)\n    {\n        _2319 = fa_fx_p.y >= _2300.y;\n    }\n    else\n    {\n        _2319 = _2311;\n    }\n    bool _2327;\n    if (_2319)\n    {\n        _2327 = fa_fx_p.x <= _2305.x;\n    }\n    else\n    {\n        _2327 = _2319;\n    }\n    bool _2335;\n    if (_2327)\n    {\n        _2335 = fa_fx_p.y <= _2305.y;\n    }\n    else\n    {\n        _2335 = _2327;\n    }\n    bool inside = _2335;\n    bool _2337 = !_2335;\n    bool _2343;\n    if (_2337)\n    {\n        _2343 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2343 = _2337;\n    }\n    if (_2343)\n    {\n        vec2 _2350 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2350;\n        bool _2355 = fa_fx_in(param);\n        bool _2364;\n        if (!_2355)\n        {\n            vec2 param_1 = fa_fx_p + _2350;\n            _2364 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2364 = _2355;\n        }\n        inside = _2364;\n    }\n    float _2367;\n    if (inside)\n    {\n        _2367 = c.w;\n    }\n    else\n    {\n        _2367 = 0.0;\n    }\n    float alpha = _2367;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2300;\n    vec2 param_4 = _2305;\n    float _2384 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2290) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2427 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2434 = smoothstep(_2427, _2427 + 0.0199999995529651641845703125, n);\n        float _2438 = _2427 + fa_fx_dis_b.x;\n        alpha *= _2434;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2458 = scene_rgb(param_6);\n        rgb = mix(rgb, _2458, vec3(((1.0 - smoothstep(_2438, _2438 + 0.0199999995529651641845703125, n)) * _2434) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2497 = ((dot(_2295 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2508 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2514 = smoothstep(_2508, _2508 + 0.0199999995529651641845703125, _2497);\n        float _2518 = _2508 + fa_fx_burn_c.x;\n        alpha *= _2514;\n        vec3 _2558 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2562 = scene_rgb(param_7);\n        vec3 _2565 = mix(_2558, _2562, vec3((((1.0 - smoothstep(_2518, _2518 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2497)) * _2514) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2565;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2570 = scene_rgb(param_8);\n        rgb = mix(_2565, _2570, vec3(((1.0 - smoothstep(_2518, _2518 + 0.0199999995529651641845703125, _2497)) * _2514) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2591 = cos(fa_fx_grad_b.w);\n            float _2594 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2295 - vec2(0.5), vec2(_2591, _2594)) / ((abs(_2591) + abs(_2594)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2622 = scene_rgb(param_9);\n            rgb = mix(rgb, _2622, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2657 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2673 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2673 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2657))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2657), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2300;\n            vec2 param_14 = _2305;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2732 = scene_rgb(param_19);\n            rgb = mix(rgb, _2732, vec3((_2384 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _2751 = scene_rgb(param_20);\n            rgb = mix(rgb, _2751, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2784 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _2789 = 0.5 * _2784;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _2807 = scene_rgb(param_21);\n            rgb = mix(rgb, _2807, vec3((1.0 - smoothstep(0.0, _2789, abs(((dot(_2295 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2784, 1.0 + _2789, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _2823 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2841 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _2845 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _2845;\n            vec2 param_23 = _2300;\n            vec2 param_24 = _2305;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2841; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _2845 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2300;\n                vec2 param_29 = _2305;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2897 = ((s / (2.0 + float(_2841))) * fa_fx_shad_a.w) * _2823;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _2901 = scene_rgb(param_30);\n            acc = vec4(_2901 * _2897, _2897);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2300;\n            vec2 param_33 = _2305;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _2937 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2823;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _2941 = scene_rgb(param_37);\n            acc = vec4(_2941 * _2937, _2937) + (acc * (1.0 - _2937));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2300;\n            vec2 param_40 = _2305;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _2986 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2384)) * fa_fx_outl_a.w) * _2823;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _2990 = scene_rgb(param_45);\n            acc = vec4(_2990 * _2986, _2986) + (acc * (1.0 - _2986));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _3015 = acc;\n    vec4 _3019 = vec4(rgb * alpha, alpha) + (_3015 * (1.0 - alpha));\n    acc = _3019;\n    vec3 _3023;\n    if (_3019.w > 9.9999997473787516355514526367188e-06)\n    {\n        _3023 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _3023 = rgb;\n    }\n    return vec4(_3023, acc.w);\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3963 = fa_fx_v > 0.5;\n    if (_3963)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3975 = params.x > 31.5;\n    if (_3975)\n    {\n        mode -= 32.0;\n    }\n    float _3983 = mode;\n    bool _3985 = _3983 > 15.5;\n    if (_3985)\n    {\n        mode -= 16.0;\n    }\n    float _3993 = mode;\n    bool _3995 = _3993 > 7.5;\n    if (_3995)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3985)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3985)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _4053 = fa_fx_color();\n                vec4 _4055 = _4053 * color;\n                vec4 param_4 = _4055;\n                float param_5 = mode;\n                float _4062 = _4055.w;\n                frag_color = vec4(lit_color(param_4, param_5), _4062);\n                if (quad_fs_params[62].w > 0.5)\n                {\n                    float param_6 = _4062;\n                    float param_7 = mode;\n                    vec4 _4078 = frag_color;\n                    vec3 _4080 = _4078.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4080.x;\n                    frag_color.y = _4080.y;\n                    frag_color.z = _4080.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_3963)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4102 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4106 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4106 * _4102.xyz, color.w * _4102.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4138 = length(uv);\n                    float _4141 = fwidth(_4138);\n                    float _4142 = max(_4141, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4138) / _4142) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4138) / _4142) + 0.5, 0.0, 1.0) * clamp(((_4138 - params.y) / _4142) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4182 = clamp(1.0 - _4138, 0.0, 1.0);\n                            cov = (_4182 * _4182) * (3.0 - (2.0 * _4182));\n                        }\n                    }\n                    vec3 _4191;\n                    if (_3985)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4191 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4191 = color.xyz;\n                    }\n                    frag_color = vec4(_4191, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[60].w > 0.5)\n    {\n        vec3 e = quad_fs_params[60].xyz;\n        if (quad_fs_params[60].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[61].xy) + quad_fs_params[61].zw, fa_fx_ddx * quad_fs_params[61].xy, fa_fx_ddy * quad_fs_params[61].xy).xyz;\n            float param_12 = quad_fs_params[60].w - 2.0;\n            vec3 _4254 = fa_tex_fix(param_11, param_12);\n            e *= _4254;\n        }\n        vec4 _4258 = frag_color;\n        vec3 _4260 = _4258.xyz + e;\n        frag_color.x = _4260.x;\n        frag_color.y = _4260.y;\n        frag_color.z = _4260.z;\n    }\n    float param_13 = mode;\n    QuadInput _4270 = fa_quad_input(param_13);\n    vec4 _4593 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(fa_fx_p, _4270.color, _4270.world_pos, _4270.screen_uv, _4270.time, _4270.mode, _4270.custom, _4270.life);\n    QuadSurface param_15 = QuadSurface(_4593);\n    fragment(param_14, param_15);\n    _4593 = param_15.color;\n    frag_color = param_15.color;\n    if (_3963)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3975)\n    {\n        vec4 _4295 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4300 = scene_rgb(param_17);\n        vec3 _4304 = mix(_4295.xyz, _4300, vec3(color2.w));\n        frag_color.x = _4304.x;\n        frag_color.y = _4304.y;\n        frag_color.z = _4304.z;\n    }\n    if (_3995)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4327 = quad_fs_params[53].w > 0.0;\n    bool _4335;\n    if (!_4327)\n    {\n        _4335 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4335 = _4327;\n    }\n    if (_4335)\n    {\n        vec3 _4348 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4354 = dot(_4348, quad_fs_params[55].xyz);\n        bool _4358 = quad_fs_params[55].w > 0.5;\n        float _4359;\n        if (_4358)\n        {\n            _4359 = _4354;\n        }\n        else\n        {\n            _4359 = length(_4348);\n        }\n        float _4371 = _4359 - quad_fs_params[54].x;\n        if (_4371 > 0.0)\n        {\n            float _4380 = quad_fs_params[53].w * _4371;\n            float tau = _4380 * _4380;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4396;\n                if (_4358)\n                {\n                    _4396 = world_xy.y - (quad_fs_params[55].y * _4354);\n                }\n                else\n                {\n                    _4396 = quad_fs_params[56].y;\n                }\n                float _4417 = mix(_4396, world_xy.y, clamp(quad_fs_params[54].x / _4359, 0.0, 1.0));\n                float _4421 = world_xy.y - _4417;\n                float _4426 = _4417 - quad_fs_params[54].z;\n                float _4431 = world_xy.y - quad_fs_params[54].z;\n                bool _4434 = _4426 <= 0.0;\n                bool _4435 = !_4434;\n                bool _4441;\n                if (_4435)\n                {\n                    _4441 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4441 = _4434;\n                }\n                float _4442;\n                if (_4441)\n                {\n                    _4442 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4442 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4426, 80.0));\n                }\n                bool _4469;\n                if (_4435)\n                {\n                    _4469 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4469 = _4434;\n                }\n                float _4470;\n                if (_4469)\n                {\n                    _4470 = quad_fs_params[54].y * _4426;\n                }\n                else\n                {\n                    _4470 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4426, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4495 = _4431 <= 0.0;\n                bool _4502;\n                if (!_4495)\n                {\n                    _4502 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4502 = _4495;\n                }\n                float _4503;\n                if (_4502)\n                {\n                    _4503 = quad_fs_params[54].y * _4431;\n                }\n                else\n                {\n                    _4503 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4431, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4530;\n                if (abs(_4421) < 0.001000000047497451305389404296875)\n                {\n                    _4530 = _4442;\n                }\n                else\n                {\n                    _4530 = (_4503 - _4470) / _4421;\n                }\n                tau += (_4371 * max(_4530, 0.0));\n            }\n            vec4 _4553 = frag_color;\n            vec3 _4561 = mix(_4553.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4561.x;\n            frag_color.y = _4561.y;\n            frag_color.z = _4561.z;\n        }\n    }\n}\n\n",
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
            "size": 112,
            "struct_name": "vs_params",
            "inst_name": "_68",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 7,
                "offset": 0,
                "glsl_name": "vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1632,
            "struct_name": "quad_fs_params",
            "inst_name": "_751",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 102,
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
            "inst_name": "_869",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[102];\nuniform vec4 fa_material[8];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D fa_scene_tex_light_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _106 = fa_linear_to_srgb(param);\n        c = _106;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _115 = fa_srgb_to_linear(param_1);\n            c = _115;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _191 = gl_FragCoord.xy * quad_fs_params[59].xy;\n    float _195 = _191.y;\n    return vec2(_191.x, mix(_195, 1.0 - _195, quad_fs_params[59].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _235 = base_mode < 0.5;\n    bool _246;\n    if (!_235)\n    {\n        _246 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _246 = _235;\n    }\n    float _247;\n    if (_246)\n    {\n        _247 = shape_half.x;\n    }\n    else\n    {\n        _247 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _247);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_scene_color(vec2 uv_1)\n{\n    if (quad_fs_params[96].x <= 0.0)\n    {\n        return vec4(0.0);\n    }\n    vec2 _152 = (uv_1 * quad_fs_params[96].xy) + quad_fs_params[96].zw;\n    float _155 = _152.y;\n    _152.y = mix(_155, 1.0 - _155, quad_fs_params[59].z);\n    return textureLod(fa_scene_tex_light_smp, clamp(_152, vec2(0.0), vec2(1.0)), 0.0);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec2 param = i.screen_uv + (vec2(fa_material[1].x + fa_material[3].x, 0.0) * quad_fs_params[59].xy);\n    s.color = vec4(mix(fa_scene_color(param).xyz, fa_material[4].xyz, vec3(fa_material[4].w)), 1.0);\n}\n\nvoid main()\n{\n    vec4 _331 = texture(tex_smp, uv);\n    vec3 param = _331.xyz;\n    float param_1 = xform.y;\n    vec3 _342 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_342, _331.w) * color;\n    float param_2 = 0.0;\n    vec4 _396 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_396);\n    fragment(param_3, param_4);\n    _396 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "size": 112,
            "struct_name": "vs_params",
            "inst_name": "_68",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 7,
                "offset": 0,
                "glsl_name": "vs_params"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1632,
            "struct_name": "quad_fs_params",
            "inst_name": "_130",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 102,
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
            "inst_name": "_263",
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
