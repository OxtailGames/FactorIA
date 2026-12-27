{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "c8d60cb5233cd0487d56a253beca4d2ad84c424def6f0439648174dd2c607952",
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
      "vs": "#version 430\n\nuniform vec4 vs_params[8];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _174 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _174;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[103];\nuniform vec4 fa_material[3];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 8) uniform sampler2D fa_scene_tex_light_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1168 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1178 = _1168 + vec3(dot(_1168, _1168.yzx + vec3(33.3300018310546875)));\n    return fract((_1178.x + _1178.y) * _1178.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1262 = int(fa_fx_v + 0.5);\n    int t = _1262;\n    int param = _1262;\n    vec4 _1266 = fa_fx_texel(param);\n    vec4 h0 = _1266;\n    fa_fx_glyph = _1266.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1292 = t;\n        int _1293 = _1292 + int(h0.x - 0.5);\n        t = _1293;\n        int param_2 = _1293;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1301 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1306 = fa_fx_texel(param_4);\n    t += 3;\n    int _1313 = int(h0.x + 0.5);\n    fa_fx_mask = _1313;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1306.xy;\n    vec2 cell = gcell;\n    vec2 _1328;\n    if (fa_fx_glyph)\n    {\n        _1328 = gframe.xy;\n    }\n    else\n    {\n        _1328 = _1301.xy;\n    }\n    vec2 lo = _1328;\n    vec2 _1339;\n    if (fa_fx_glyph)\n    {\n        _1339 = gframe.zw;\n    }\n    else\n    {\n        _1339 = _1301.zw;\n    }\n    vec2 hi = _1339;\n    if (h0.y > 0.5)\n    {\n        vec2 _1355 = _1301.xy;\n        vec2 _1358 = _1301.zw;\n        vec2 _1362 = floor(((uv - _1355) / _1358) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1362;\n        vec2 _1369 = _1355 + (_1362 * _1358);\n        lo = _1369;\n        hi = _1369 + _1306.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1313 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1313 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1313 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1313 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1313 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1313 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1313 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1313 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1517 = (_1313 & 256) != 0;\n    if (_1517)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1313 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1541 = (_1313 & 1024) != 0;\n    if (_1541)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1553 = (_1313 & 2048) != 0;\n    if (_1553)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1565 = (_1313 & 4096) != 0;\n    if (_1565)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1313 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1313 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1313 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1313 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1644 = (_1313 & 131072) != 0;\n    if (_1644)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1313 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1673 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1553)\n        {\n            float _1687 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1692 = (lo + hi) * 0.5;\n            p = _1692 + ((p - _1692) * vec2(1.0 / _1687, _1687));\n        }\n        if (_1644)\n        {\n            float _1712;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1712 = 1.0 - _1673.y;\n            }\n            else\n            {\n                _1712 = _1673.y;\n            }\n            float _1722 = clamp(_1712, 0.0, 1.0);\n            vec2 _4634 = p;\n            _4634.x = _4634.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1722) * _1722) * fa_fx_upp.x);\n            p = _4634;\n        }\n        if (_1541)\n        {\n            vec2 _1756 = (p - lo) / fa_fx_upp;\n            float _1761 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1765 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_1756.y * _1761) + _1765), fa_fx_wave.y * sin((_1756.x * _1761) + _1765)) * fa_fx_upp);\n        }\n        if (_1517)\n        {\n            float _1810 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_1810, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_1810 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4643 = p;\n                _4643.x = _4643.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4643;\n            }\n        }\n        if (_1565)\n        {\n            vec2 _1859 = (p - lo) / fa_fx_upp;\n            vec2 _1865 = (hi - lo) / fa_fx_upp;\n            vec2 _1884 = lo + ((floor((floor(_1859 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1887 = _1859.x;\n            bool _1888 = _1887 >= 0.0;\n            bool _1894;\n            if (_1888)\n            {\n                _1894 = _1859.y >= 0.0;\n            }\n            else\n            {\n                _1894 = _1888;\n            }\n            bool _1902;\n            if (_1894)\n            {\n                _1902 = _1887 <= _1865.x;\n            }\n            else\n            {\n                _1902 = _1894;\n            }\n            bool _1910;\n            if (_1902)\n            {\n                _1910 = _1859.y <= _1865.y;\n            }\n            else\n            {\n                _1910 = _1902;\n            }\n            vec2 _1912;\n            if (_1910)\n            {\n                vec2 _1918 = fa_fx_upp * 0.5;\n                _1912 = clamp(_1884, lo + _1918, hi - _1918);\n            }\n            else\n            {\n                _1912 = _1884;\n            }\n            p = _1912;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _693 = fa_linear_to_srgb(param);\n        c = _693;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _701 = fa_srgb_to_linear(param_1);\n            c = _701;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1934 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _1934.x);\n    }\n    vec3 param = _1934.xyz;\n    float param_1 = xform.y;\n    vec3 _1948 = fa_tex_fix(param, param_1);\n    return vec4(_1948, _1934.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1960 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1966 = _1960.x;\n    bool _1968 = p.x >= (fa_fx_lo.x - _1966);\n    bool _1979;\n    if (_1968)\n    {\n        _1979 = p.y >= (fa_fx_lo.y - _1960.y);\n    }\n    else\n    {\n        _1979 = _1968;\n    }\n    bool _1990;\n    if (_1979)\n    {\n        _1990 = p.x <= (fa_fx_hi.x + _1966);\n    }\n    else\n    {\n        _1990 = _1979;\n    }\n    bool _2001;\n    if (_1990)\n    {\n        _2001 = p.y <= (fa_fx_hi.y + _1960.y);\n    }\n    else\n    {\n        _2001 = _1990;\n    }\n    return _2001;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _738 = fa_srgb_to_linear(param);\n        c = _738;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _2015;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _2021 = fa_linear_to_srgb(param);\n            _2015 = _2021;\n        }\n        else\n        {\n            _2015 = c;\n        }\n        vec3 res = c;\n        int _2034 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2034; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2058 = fa_fx_texel(param_2);\n            vec3 param_3 = _2058.xyz;\n            vec3 _2073 = scene_rgb(param_3);\n            res = mix(res, _2073, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2015, fa_fx_texel(param_1).xyz))) * _2058.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4659 = t;\n        _4659.w = 0.0;\n        t = _4659;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2143 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2147 = fa_fx_p - _2143;\n        vec2 param_2 = _2147;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2153 = fa_fx_p + _2143;\n        vec2 param_3 = _2153;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2147;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4661 = tr;\n            _4661.w = 0.0;\n            tr = _4661;\n        }\n        vec2 param_5 = _2153;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4663 = tb;\n            _4663.w = 0.0;\n            tb = _4663;\n        }\n        float _2182 = max(t.w, max(tr.w, tb.w));\n        vec3 _2203;\n        if (_2182 > 9.9999997473787516355514526367188e-06)\n        {\n            _2203 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2182);\n        }\n        else\n        {\n            _2203 = t.xyz;\n        }\n        t = vec4(_2203, _2182);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2226 = fa_fx_recolor(param_6);\n        vec4 _4674 = t;\n        _4674.x = _2226.x;\n        _4674.y = _2226.y;\n        _4674.z = _2226.z;\n        t = _4674;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _712 = texture(tex_smp, p);\n    vec3 param = _712.xyz;\n    float param_1 = xform.y;\n    vec3 _722 = fa_tex_fix(param, param_1);\n    return vec4(_722, _712.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2238;\n    if (fa_fx_v > 0.5)\n    {\n        _2238 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2238 = tex_color(param);\n    }\n    return _2238;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3061 = (world_xy * quad_fs_params[101].xy) + quad_fs_params[101].zw;\n    vec4 _3068 = textureLod(fx_gi_tex_light_smp, _3061, 0.0);\n    float _3071 = _3061.x;\n    bool _3072 = _3071 >= 0.0;\n    bool _3078;\n    if (_3072)\n    {\n        _3078 = _3061.y >= 0.0;\n    }\n    else\n    {\n        _3078 = _3072;\n    }\n    bool _3084;\n    if (_3078)\n    {\n        _3084 = _3071 <= 1.0;\n    }\n    else\n    {\n        _3084 = _3078;\n    }\n    bool _3090;\n    if (_3084)\n    {\n        _3090 = _3061.y <= 1.0;\n    }\n    else\n    {\n        _3090 = _3084;\n    }\n    bool _3097;\n    if (_3090)\n    {\n        _3097 = _3068.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3097 = _3090;\n    }\n    vec3 _3098;\n    if (_3097)\n    {\n        _3098 = (_3068.xyz / vec3(_3068.w)) * quad_fs_params[102].x;\n    }\n    else\n    {\n        _3098 = vec3(0.0);\n    }\n    return _3098;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _203 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_203.x * 255.0) + 0.5) * 256.0) + floor((_203.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _305 = floor(tt);\n    float _315 = _305 - (1024.0 * floor(_305 * 0.0009765625));\n    float _318 = _315 + 1.0;\n    float i1 = _318;\n    if (_318 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _315;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _305);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _355 = length(d);\n    float result = 1.0;\n    if (_355 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _366 = atan(d.y, d.x);\n        float a = _366;\n        float _369;\n        if (_366 < 0.0)\n        {\n            _369 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _369 = a;\n        }\n        a = _369;\n        float _379 = _369 * 162.9746551513671875;\n        float _388 = min((size * 10.0) / _355, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _414 = floor(_379 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _388));\n            float param = v;\n            float param_1 = _414 - (1024.0 * floor(_414 * 0.0009765625));\n            float _428 = shadow_texel(param, param_1) * radius;\n            if (_428 < _355)\n            {\n                sum += _428;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _460 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _355)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _478 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _484 = 1.0 - (0.800000011920928955078125 * abs(_478));\n                float param_2 = v;\n                float param_3 = _379 + (_478 * _460);\n                float param_4 = _355;\n                float param_5 = radius;\n                acc += (_484 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _484;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _227 = length(d);\n    if (_227 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _240 = atan(d.y, d.x);\n    float a = _240;\n    float _243;\n    if (_240 < 0.0)\n    {\n        _243 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _243 = a;\n    }\n    a = _243;\n    float _255 = _243 * 162.9746551513671875;\n    float _260 = min(floor(_255), 1023.0);\n    float _267 = _260 + 1.0;\n    float i1 = _267;\n    if (_267 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _260;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _227) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _227) + 0.5, 0.0, 1.0), _255 - _260);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _565 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _569 = _565.x + 0.5;\n    vec2 c = vec2(_569, 0.5 - _565.y);\n    bool _577 = _569 >= 0.0;\n    bool _583;\n    if (_577)\n    {\n        _583 = c.x <= 1.0;\n    }\n    else\n    {\n        _583 = _577;\n    }\n    bool _589;\n    if (_583)\n    {\n        _589 = c.y >= 0.0;\n    }\n    else\n    {\n        _589 = _583;\n    }\n    bool _595;\n    if (_589)\n    {\n        _595 = c.y <= 1.0;\n    }\n    else\n    {\n        _595 = _589;\n    }\n    vec2 _597 = c;\n    vec2 _602 = clamp(_597, vec2(0.001953125), vec2(0.998046875));\n    c = _602;\n    return vec3(cell.x + (_602.x * cell.w), cell.y + (_602.y * cell.z), float(_595));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 65].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 65];\n    vec4 param_1 = quad_fs_params[i * 1 + 81];\n    vec2 param_2 = d;\n    vec3 _3036 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _3036.xy, 0.0);\n    return cookie_value(param_3) * _3036.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3120 = quad_fs_params[0].y > 0.5;\n    if (_3120)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3156 = fa_tex_fix(param, param_1);\n        vec3 _3159 = (_3156 * 2.0) - vec3(1.0);\n        float _3166 = cos(params.y);\n        float _3168 = sin(params.y);\n        n = normalize(vec3((vec2(_3166, _3168) * _3159.x) + ((vec2(-_3168, _3166) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3159.y), max(_3159.z, 0.0500000007450580596923828125)));\n    }\n    bool _3201 = !_3120;\n    bool _3207;\n    if (_3201)\n    {\n        _3207 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3207 = _3201;\n    }\n    vec3 _3210;\n    if (_3207)\n    {\n        _3210 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3210 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3210;\n    if (quad_fs_params[102].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3235;\n    if (_3207)\n    {\n        _3235 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3235 = _3207;\n    }\n    if (_3235)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3361;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3272;\n        if (!_3207)\n        {\n            _3272 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3272 = _3207;\n        }\n        if (_3272)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3298 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3298) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3317 = vec3(_3298, quad_fs_params[i * 1 + 5].z);\n            l = _3317 / vec3(max(length(_3317), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3298;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3298;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3120)\n        {\n            _3361 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3361 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3361));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3620 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3624 = uv * _3620;\n    float _3630 = _3620.x;\n    float _3632 = _3620.y;\n    float _3634 = clamp(shape_rs.x, 0.0, min(_3630, _3632));\n    vec2 _3645 = (abs(_3624) - _3620) + vec2(_3634);\n    float d = (length(max(_3645, vec2(0.0))) + min(max(_3645.x, _3645.y), 0.0)) - _3634;\n    float ax = params.y;\n    bool _3666 = params.y > 15.0;\n    if (_3666)\n    {\n        ax -= 20.0;\n    }\n    float _3677;\n    if (ax <= (-1.5))\n    {\n        _3677 = (-2.0) - ax;\n    }\n    else\n    {\n        _3677 = 0.0;\n    }\n    if (_3677 > 0.0)\n    {\n        float _3691 = _3677 * 0.5;\n        d = abs(d + _3691) - _3691;\n    }\n    float _3699 = fwidth(d);\n    float _3700 = max(_3699, 9.9999997473787516355514526367188e-05);\n    float _3710 = clamp(0.5 - (d / max(shape_rs.y, _3700)), 0.0, 1.0);\n    float _3715;\n    if (shape_rs.y > _3700)\n    {\n        _3715 = (_3710 * _3710) * (3.0 - (2.0 * _3710));\n    }\n    else\n    {\n        _3715 = _3710;\n    }\n    vec4 c = color;\n    bool _3735 = (_3677 <= 0.0) && (ax > (-0.5));\n    if (_3735)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3749 = cos(ax);\n            float _3751 = sin(ax);\n            g = ((dot(_3624, vec2(_3749, _3751)) / max((abs(_3749) * _3630) + (abs(_3751) * _3632), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3666)\n        {\n            vec4 _3794 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3794;\n            vec3 param = _3794.xyz;\n            float param_1 = xform.y;\n            vec3 _3801 = fa_tex_fix(param, param_1);\n            vec4 _4739 = c;\n            _4739.x = _3801.x;\n            _4739.y = _3801.y;\n            _4739.z = _3801.z;\n            c = _4739;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3813 = scene_rgb(param_2);\n            vec4 _3838 = mix(vec4(color.xyz * color.w, color.w), vec4(_3813 * color2.w, color2.w), vec4(g));\n            float _3840 = _3838.w;\n            vec3 _3842;\n            if (_3840 > 9.9999997473787516355514526367188e-06)\n            {\n                _3842 = _3838.xyz / vec3(_3840);\n            }\n            else\n            {\n                _3842 = color.xyz;\n            }\n            c = vec4(_3842, _3840);\n        }\n    }\n    vec4 _4748 = c;\n    _4748.w = _4748.w * _3715;\n    c = _4748;\n    if (_3735 || (shape_rs.y > 0.0))\n    {\n        float _3887 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3896 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3896 + vec3(_3887 * 0.0039215688593685626983642578125);\n            vec3 _3902 = fa_srgb_to_linear(param_4);\n            vec4 _4751 = c;\n            _4751.x = _3902.x;\n            _4751.y = _3902.y;\n            _4751.z = _3902.z;\n            c = _4751;\n        }\n        else\n        {\n            vec4 _3912 = c;\n            vec3 _3915 = _3912.xyz + vec3(_3887 * 0.0039215688593685626983642578125);\n            vec4 _4758 = _3912;\n            _4758.x = _3915.x;\n            _4758.y = _3915.y;\n            _4758.z = _3915.z;\n            c = _4758;\n        }\n        vec4 _4763 = c;\n        _4763.w = clamp(_4763.w + ((_3887 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4763.w)), 0.0, 1.0);\n        c = _4763;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3398 = vec2(quad_fs_params[64].x, 0.0);\n    vec4 _3402 = textureGrad(tex_smp, fa_fx_p - _3398, fa_fx_ddx, fa_fx_ddy);\n    float _3403 = _3402.w;\n    vec4 _3415 = textureGrad(tex_smp, fa_fx_p + _3398, fa_fx_ddx, fa_fx_ddy);\n    float _3416 = _3415.w;\n    vec2 _3424 = vec2(0.0, quad_fs_params[64].y);\n    vec4 _3428 = textureGrad(tex_smp, fa_fx_p - _3424, fa_fx_ddx, fa_fx_ddy);\n    float _3429 = _3428.w;\n    vec4 _3441 = textureGrad(tex_smp, fa_fx_p + _3424, fa_fx_ddx, fa_fx_ddy);\n    float _3442 = _3441.w;\n    float _3457 = _3403 - _3416;\n    float _3460 = _3442 - _3429;\n    float _3470 = cos(params.y);\n    float _3472 = sin(params.y);\n    vec2 _3498 = ((vec2(_3470, _3472) * _3457) + ((vec2(-_3472, _3470) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3460)) / vec2(max(length(vec2(_3457, _3460)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3544 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3547 = length(_3544);\n            att = pow(clamp(1.0 - (_3547 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3544 / vec2(max(_3547, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3544;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3544;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3498, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[63].xyz) * (a0 * (1.0 - min(min(_3403, _3416), min(_3429, _3442))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _806 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _810 = _806.y;\n    return vec2(_806.x, mix(_810, 1.0 - _810, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _846 = base_mode < 0.5;\n    bool _857;\n    if (!_846)\n    {\n        _857 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _857 = _846;\n    }\n    float _858;\n    if (_857)\n    {\n        _858 = shape_half.x;\n    }\n    else\n    {\n        _858 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _858);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_scene_color(vec2 uv_1)\n{\n    if (quad_fs_params[97].x <= 0.0)\n    {\n        return vec4(0.0);\n    }\n    vec2 _771 = (uv_1 * quad_fs_params[97].xy) + quad_fs_params[97].zw;\n    float _773 = _771.y;\n    _771.y = mix(_773, 1.0 - _773, quad_fs_params[60].z);\n    return textureLod(fa_scene_tex_light_smp, clamp(_771, vec2(0.0), vec2(1.0)), 0.0);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec2 param = i.screen_uv + vec2(fa_material[1].x, fa_material[2].x);\n    s.color = vec4(mix(s.color.xyz, fa_scene_color(param).xyz, vec3(fa_material[0].x)), s.color.w);\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _926 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _931;\n    if (fa_fx_glyph)\n    {\n        _931 = _926.x;\n    }\n    else\n    {\n        _931 = _926.w;\n    }\n    bool _944 = p.x >= lo.x;\n    bool _952;\n    if (_944)\n    {\n        _952 = p.y >= lo.y;\n    }\n    else\n    {\n        _952 = _944;\n    }\n    bool _960;\n    if (_952)\n    {\n        _960 = p.x <= hi.x;\n    }\n    else\n    {\n        _960 = _952;\n    }\n    bool _968;\n    if (_960)\n    {\n        _968 = p.y <= hi.y;\n    }\n    else\n    {\n        _968 = _960;\n    }\n    return _968 ? _931 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1192 = floor(p);\n    vec2 _1195 = fract(p);\n    vec2 _1204 = (_1195 * _1195) * (vec2(3.0) - (_1195 * 2.0));\n    vec2 param = _1192;\n    vec2 param_1 = _1192 + vec2(1.0, 0.0);\n    float _1215 = _1204.x;\n    vec2 param_2 = _1192 + vec2(0.0, 1.0);\n    vec2 param_3 = _1192 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1215), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1215), _1204.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _977 = float((i % 3) - 1);\n    vec2 d = vec2(_977, float((i / 3) - 1));\n    bool _985 = _977 != 0.0;\n    bool _991;\n    if (_985)\n    {\n        _991 = d.y != 0.0;\n    }\n    else\n    {\n        _991 = _985;\n    }\n    if (_991 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1021;\n    float _1072;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _1021 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _1021 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1021;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1021) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1070 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1072 = min(m, _1070);\n            }\n            else\n            {\n                _1072 = max(m, _1070);\n            }\n            m = _1072;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1093 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1109 = (radius * float(k)) / _1093;\n        float _1116 = 1.0 - (float(k - 1) / _1093);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1109) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1116 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1093 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2262 = fa_fx_p - fa_fx_lo;\n    vec2 _2267 = _2262 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2271 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2272 = fa_fx_lo - _2271;\n    vec2 _2277 = fa_fx_hi + _2271;\n    bool _2283 = fa_fx_p.x >= _2272.x;\n    bool _2291;\n    if (_2283)\n    {\n        _2291 = fa_fx_p.y >= _2272.y;\n    }\n    else\n    {\n        _2291 = _2283;\n    }\n    bool _2299;\n    if (_2291)\n    {\n        _2299 = fa_fx_p.x <= _2277.x;\n    }\n    else\n    {\n        _2299 = _2291;\n    }\n    bool _2307;\n    if (_2299)\n    {\n        _2307 = fa_fx_p.y <= _2277.y;\n    }\n    else\n    {\n        _2307 = _2299;\n    }\n    bool inside = _2307;\n    bool _2309 = !_2307;\n    bool _2315;\n    if (_2309)\n    {\n        _2315 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2315 = _2309;\n    }\n    if (_2315)\n    {\n        vec2 _2322 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2322;\n        bool _2327 = fa_fx_in(param);\n        bool _2336;\n        if (!_2327)\n        {\n            vec2 param_1 = fa_fx_p + _2322;\n            _2336 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2336 = _2327;\n        }\n        inside = _2336;\n    }\n    float _2339;\n    if (inside)\n    {\n        _2339 = c.w;\n    }\n    else\n    {\n        _2339 = 0.0;\n    }\n    float alpha = _2339;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2272;\n    vec2 param_4 = _2277;\n    float _2356 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2262) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2399 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2406 = smoothstep(_2399, _2399 + 0.0199999995529651641845703125, n);\n        float _2410 = _2399 + fa_fx_dis_b.x;\n        alpha *= _2406;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2430 = scene_rgb(param_6);\n        rgb = mix(rgb, _2430, vec3(((1.0 - smoothstep(_2410, _2410 + 0.0199999995529651641845703125, n)) * _2406) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2469 = ((dot(_2267 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2480 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2486 = smoothstep(_2480, _2480 + 0.0199999995529651641845703125, _2469);\n        float _2490 = _2480 + fa_fx_burn_c.x;\n        alpha *= _2486;\n        vec3 _2530 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2534 = scene_rgb(param_7);\n        vec3 _2537 = mix(_2530, _2534, vec3((((1.0 - smoothstep(_2490, _2490 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2469)) * _2486) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2537;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2542 = scene_rgb(param_8);\n        rgb = mix(_2537, _2542, vec3(((1.0 - smoothstep(_2490, _2490 + 0.0199999995529651641845703125, _2469)) * _2486) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2563 = cos(fa_fx_grad_b.w);\n            float _2566 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2267 - vec2(0.5), vec2(_2563, _2566)) / ((abs(_2563) + abs(_2566)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2594 = scene_rgb(param_9);\n            rgb = mix(rgb, _2594, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2629 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2645 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2645 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2629))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2629), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2272;\n            vec2 param_14 = _2277;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2704 = scene_rgb(param_19);\n            rgb = mix(rgb, _2704, vec3((_2356 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _2723 = scene_rgb(param_20);\n            rgb = mix(rgb, _2723, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2756 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _2761 = 0.5 * _2756;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _2779 = scene_rgb(param_21);\n            rgb = mix(rgb, _2779, vec3((1.0 - smoothstep(0.0, _2761, abs(((dot(_2267 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2756, 1.0 + _2761, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _2795 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2813 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _2817 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _2817;\n            vec2 param_23 = _2272;\n            vec2 param_24 = _2277;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2813; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _2817 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2272;\n                vec2 param_29 = _2277;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2869 = ((s / (2.0 + float(_2813))) * fa_fx_shad_a.w) * _2795;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _2873 = scene_rgb(param_30);\n            acc = vec4(_2873 * _2869, _2869);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2272;\n            vec2 param_33 = _2277;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _2909 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2795;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _2913 = scene_rgb(param_37);\n            acc = vec4(_2913 * _2909, _2909) + (acc * (1.0 - _2909));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2272;\n            vec2 param_40 = _2277;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _2958 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2356)) * fa_fx_outl_a.w) * _2795;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _2962 = scene_rgb(param_45);\n            acc = vec4(_2962 * _2958, _2958) + (acc * (1.0 - _2958));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _2987 = acc;\n    vec4 _2991 = vec4(rgb * alpha, alpha) + (_2987 * (1.0 - alpha));\n    acc = _2991;\n    vec3 _2995;\n    if (_2991.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2995 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _2995 = rgb;\n    }\n    return vec4(_2995, acc.w);\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3941 = fa_fx_v > 0.5;\n    if (_3941)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3953 = params.x > 31.5;\n    if (_3953)\n    {\n        mode -= 32.0;\n    }\n    float _3961 = mode;\n    bool _3963 = _3961 > 15.5;\n    if (_3963)\n    {\n        mode -= 16.0;\n    }\n    float _3971 = mode;\n    bool _3973 = _3971 > 7.5;\n    if (_3973)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3963)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3963)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _4031 = fa_fx_color();\n                vec4 _4033 = _4031 * color;\n                vec4 param_4 = _4033;\n                float param_5 = mode;\n                float _4040 = _4033.w;\n                frag_color = vec4(lit_color(param_4, param_5), _4040);\n                if (quad_fs_params[63].w > 0.5)\n                {\n                    float param_6 = _4040;\n                    float param_7 = mode;\n                    vec4 _4056 = frag_color;\n                    vec3 _4058 = _4056.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4058.x;\n                    frag_color.y = _4058.y;\n                    frag_color.z = _4058.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_3941)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4080 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4084 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4084 * _4080.xyz, color.w * _4080.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4116 = length(uv);\n                    float _4119 = fwidth(_4116);\n                    float _4120 = max(_4119, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4116) / _4120) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4116) / _4120) + 0.5, 0.0, 1.0) * clamp(((_4116 - params.y) / _4120) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4160 = clamp(1.0 - _4116, 0.0, 1.0);\n                            cov = (_4160 * _4160) * (3.0 - (2.0 * _4160));\n                        }\n                    }\n                    vec3 _4169;\n                    if (_3963)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4169 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4169 = color.xyz;\n                    }\n                    frag_color = vec4(_4169, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[61].w > 0.5)\n    {\n        vec3 e = quad_fs_params[61].xyz;\n        if (quad_fs_params[61].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[62].xy) + quad_fs_params[62].zw, fa_fx_ddx * quad_fs_params[62].xy, fa_fx_ddy * quad_fs_params[62].xy).xyz;\n            float param_12 = quad_fs_params[61].w - 2.0;\n            vec3 _4233 = fa_tex_fix(param_11, param_12);\n            e *= _4233;\n        }\n        vec4 _4237 = frag_color;\n        vec3 _4239 = _4237.xyz + e;\n        frag_color.x = _4239.x;\n        frag_color.y = _4239.y;\n        frag_color.z = _4239.z;\n    }\n    float param_13 = mode;\n    QuadInput _4249 = fa_quad_input(param_13);\n    vec4 _4573 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(fa_fx_p, _4249.color, _4249.world_pos, _4249.screen_uv, _4249.time, _4249.mode, _4249.custom, _4249.life);\n    QuadSurface param_15 = QuadSurface(_4573);\n    fragment(param_14, param_15);\n    _4573 = param_15.color;\n    frag_color = param_15.color;\n    if (_3941)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3953)\n    {\n        vec4 _4274 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4279 = scene_rgb(param_17);\n        vec3 _4283 = mix(_4274.xyz, _4279, vec3(color2.w));\n        frag_color.x = _4283.x;\n        frag_color.y = _4283.y;\n        frag_color.z = _4283.z;\n    }\n    if (_3973)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4306 = quad_fs_params[53].w > 0.0;\n    bool _4314;\n    if (!_4306)\n    {\n        _4314 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4314 = _4306;\n    }\n    if (_4314)\n    {\n        vec3 _4328 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4334 = dot(_4328, quad_fs_params[55].xyz);\n        bool _4338 = quad_fs_params[55].w > 0.5;\n        float _4339;\n        if (_4338)\n        {\n            _4339 = _4334;\n        }\n        else\n        {\n            _4339 = length(_4328);\n        }\n        float _4351 = _4339 - quad_fs_params[54].x;\n        if (_4351 > 0.0)\n        {\n            float _4360 = quad_fs_params[53].w * _4351;\n            float tau = _4360 * _4360;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4376;\n                if (_4338)\n                {\n                    _4376 = world_xy.y - (quad_fs_params[55].y * _4334);\n                }\n                else\n                {\n                    _4376 = quad_fs_params[56].y;\n                }\n                float _4397 = mix(_4376, world_xy.y, clamp(quad_fs_params[54].x / _4339, 0.0, 1.0));\n                float _4401 = world_xy.y - _4397;\n                float _4406 = _4397 - quad_fs_params[54].z;\n                float _4411 = world_xy.y - quad_fs_params[54].z;\n                bool _4414 = _4406 <= 0.0;\n                bool _4415 = !_4414;\n                bool _4421;\n                if (_4415)\n                {\n                    _4421 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4421 = _4414;\n                }\n                float _4422;\n                if (_4421)\n                {\n                    _4422 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4422 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4406, 80.0));\n                }\n                bool _4449;\n                if (_4415)\n                {\n                    _4449 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4449 = _4414;\n                }\n                float _4450;\n                if (_4449)\n                {\n                    _4450 = quad_fs_params[54].y * _4406;\n                }\n                else\n                {\n                    _4450 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4406, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4475 = _4411 <= 0.0;\n                bool _4482;\n                if (!_4475)\n                {\n                    _4482 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4482 = _4475;\n                }\n                float _4483;\n                if (_4482)\n                {\n                    _4483 = quad_fs_params[54].y * _4411;\n                }\n                else\n                {\n                    _4483 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4411, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4510;\n                if (abs(_4401) < 0.001000000047497451305389404296875)\n                {\n                    _4510 = _4422;\n                }\n                else\n                {\n                    _4510 = (_4483 - _4450) / _4401;\n                }\n                tau += (_4351 * max(_4510, 0.0));\n            }\n            vec4 _4533 = frag_color;\n            vec3 _4541 = mix(_4533.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4541.x;\n            frag_color.y = _4541.y;\n            frag_color.z = _4541.z;\n        }\n    }\n}\n\n",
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
            "size": 1648,
            "struct_name": "quad_fs_params",
            "inst_name": "_751",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 103,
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
            "inst_name": "_875",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[103];\nuniform vec4 fa_material[3];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D fa_scene_tex_light_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _106 = fa_linear_to_srgb(param);\n        c = _106;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _115 = fa_srgb_to_linear(param_1);\n            c = _115;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _195 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _199 = _195.y;\n    return vec2(_195.x, mix(_199, 1.0 - _199, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _239 = base_mode < 0.5;\n    bool _250;\n    if (!_239)\n    {\n        _250 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _250 = _239;\n    }\n    float _251;\n    if (_250)\n    {\n        _251 = shape_half.x;\n    }\n    else\n    {\n        _251 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _251);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_scene_color(vec2 uv_1)\n{\n    if (quad_fs_params[97].x <= 0.0)\n    {\n        return vec4(0.0);\n    }\n    vec2 _152 = (uv_1 * quad_fs_params[97].xy) + quad_fs_params[97].zw;\n    float _155 = _152.y;\n    _152.y = mix(_155, 1.0 - _155, quad_fs_params[60].z);\n    return textureLod(fa_scene_tex_light_smp, clamp(_152, vec2(0.0), vec2(1.0)), 0.0);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec2 param = i.screen_uv + vec2(fa_material[1].x, fa_material[2].x);\n    s.color = vec4(mix(s.color.xyz, fa_scene_color(param).xyz, vec3(fa_material[0].x)), s.color.w);\n}\n\nvoid main()\n{\n    vec4 _302 = texture(tex_smp, uv);\n    vec3 param = _302.xyz;\n    float param_1 = xform.y;\n    vec3 _313 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_313, _302.w) * color;\n    float param_2 = 0.0;\n    vec4 _367 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_367);\n    fragment(param_3, param_4);\n    _367 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "size": 1648,
            "struct_name": "quad_fs_params",
            "inst_name": "_130",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 103,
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
            "inst_name": "_269",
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
