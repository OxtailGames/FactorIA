{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "c8d60cb5233cd0487d56a253beca4d2ad84c424def6f0439648174dd2c607952",
  "slang": "glsl430",
  "params": [
    "cut",
    "cutY"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nuniform vec4 vs_params[8];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _174 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _174;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[103];\nuniform vec4 fa_material[2];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1117 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1127 = _1117 + vec3(dot(_1117, _1117.yzx + vec3(33.3300018310546875)));\n    return fract((_1127.x + _1127.y) * _1127.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1212 = int(fa_fx_v + 0.5);\n    int t = _1212;\n    int param = _1212;\n    vec4 _1216 = fa_fx_texel(param);\n    vec4 h0 = _1216;\n    fa_fx_glyph = _1216.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1243 = t;\n        int _1244 = _1243 + int(h0.x - 0.5);\n        t = _1244;\n        int param_2 = _1244;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1252 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1257 = fa_fx_texel(param_4);\n    t += 3;\n    int _1264 = int(h0.x + 0.5);\n    fa_fx_mask = _1264;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1257.xy;\n    vec2 cell = gcell;\n    vec2 _1279;\n    if (fa_fx_glyph)\n    {\n        _1279 = gframe.xy;\n    }\n    else\n    {\n        _1279 = _1252.xy;\n    }\n    vec2 lo = _1279;\n    vec2 _1290;\n    if (fa_fx_glyph)\n    {\n        _1290 = gframe.zw;\n    }\n    else\n    {\n        _1290 = _1252.zw;\n    }\n    vec2 hi = _1290;\n    if (h0.y > 0.5)\n    {\n        vec2 _1306 = _1252.xy;\n        vec2 _1309 = _1252.zw;\n        vec2 _1313 = floor(((uv - _1306) / _1309) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1313;\n        vec2 _1320 = _1306 + (_1313 * _1309);\n        lo = _1320;\n        hi = _1320 + _1257.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1264 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1264 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1264 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1264 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1264 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1264 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1264 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1264 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1468 = (_1264 & 256) != 0;\n    if (_1468)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1264 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1492 = (_1264 & 1024) != 0;\n    if (_1492)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1504 = (_1264 & 2048) != 0;\n    if (_1504)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1516 = (_1264 & 4096) != 0;\n    if (_1516)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1264 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1264 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1264 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1264 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1595 = (_1264 & 131072) != 0;\n    if (_1595)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1264 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1624 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1504)\n        {\n            float _1638 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1643 = (lo + hi) * 0.5;\n            p = _1643 + ((p - _1643) * vec2(1.0 / _1638, _1638));\n        }\n        if (_1595)\n        {\n            float _1663;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1663 = 1.0 - _1624.y;\n            }\n            else\n            {\n                _1663 = _1624.y;\n            }\n            float _1673 = clamp(_1663, 0.0, 1.0);\n            vec2 _4583 = p;\n            _4583.x = _4583.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1673) * _1673) * fa_fx_upp.x);\n            p = _4583;\n        }\n        if (_1492)\n        {\n            vec2 _1707 = (p - lo) / fa_fx_upp;\n            float _1712 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1716 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_1707.y * _1712) + _1716), fa_fx_wave.y * sin((_1707.x * _1712) + _1716)) * fa_fx_upp);\n        }\n        if (_1468)\n        {\n            float _1761 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_1761, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_1761 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4592 = p;\n                _4592.x = _4592.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4592;\n            }\n        }\n        if (_1516)\n        {\n            vec2 _1810 = (p - lo) / fa_fx_upp;\n            vec2 _1816 = (hi - lo) / fa_fx_upp;\n            vec2 _1835 = lo + ((floor((floor(_1810 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1838 = _1810.x;\n            bool _1839 = _1838 >= 0.0;\n            bool _1845;\n            if (_1839)\n            {\n                _1845 = _1810.y >= 0.0;\n            }\n            else\n            {\n                _1845 = _1839;\n            }\n            bool _1853;\n            if (_1845)\n            {\n                _1853 = _1838 <= _1816.x;\n            }\n            else\n            {\n                _1853 = _1845;\n            }\n            bool _1861;\n            if (_1853)\n            {\n                _1861 = _1810.y <= _1816.y;\n            }\n            else\n            {\n                _1861 = _1853;\n            }\n            vec2 _1863;\n            if (_1861)\n            {\n                vec2 _1869 = fa_fx_upp * 0.5;\n                _1863 = clamp(_1835, lo + _1869, hi - _1869);\n            }\n            else\n            {\n                _1863 = _1835;\n            }\n            p = _1863;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _690 = fa_linear_to_srgb(param);\n        c = _690;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _698 = fa_srgb_to_linear(param_1);\n            c = _698;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1885 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _1885.x);\n    }\n    vec3 param = _1885.xyz;\n    float param_1 = xform.y;\n    vec3 _1899 = fa_tex_fix(param, param_1);\n    return vec4(_1899, _1885.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1911 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1917 = _1911.x;\n    bool _1919 = p.x >= (fa_fx_lo.x - _1917);\n    bool _1930;\n    if (_1919)\n    {\n        _1930 = p.y >= (fa_fx_lo.y - _1911.y);\n    }\n    else\n    {\n        _1930 = _1919;\n    }\n    bool _1941;\n    if (_1930)\n    {\n        _1941 = p.x <= (fa_fx_hi.x + _1917);\n    }\n    else\n    {\n        _1941 = _1930;\n    }\n    bool _1952;\n    if (_1941)\n    {\n        _1952 = p.y <= (fa_fx_hi.y + _1911.y);\n    }\n    else\n    {\n        _1952 = _1941;\n    }\n    return _1952;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _735 = fa_srgb_to_linear(param);\n        c = _735;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _1966;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _1972 = fa_linear_to_srgb(param);\n            _1966 = _1972;\n        }\n        else\n        {\n            _1966 = c;\n        }\n        vec3 res = c;\n        int _1985 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _1985; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2009 = fa_fx_texel(param_2);\n            vec3 param_3 = _2009.xyz;\n            vec3 _2024 = scene_rgb(param_3);\n            res = mix(res, _2024, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1966, fa_fx_texel(param_1).xyz))) * _2009.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4608 = t;\n        _4608.w = 0.0;\n        t = _4608;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2094 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2098 = fa_fx_p - _2094;\n        vec2 param_2 = _2098;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2104 = fa_fx_p + _2094;\n        vec2 param_3 = _2104;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2098;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4610 = tr;\n            _4610.w = 0.0;\n            tr = _4610;\n        }\n        vec2 param_5 = _2104;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4612 = tb;\n            _4612.w = 0.0;\n            tb = _4612;\n        }\n        float _2133 = max(t.w, max(tr.w, tb.w));\n        vec3 _2154;\n        if (_2133 > 9.9999997473787516355514526367188e-06)\n        {\n            _2154 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2133);\n        }\n        else\n        {\n            _2154 = t.xyz;\n        }\n        t = vec4(_2154, _2133);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2177 = fa_fx_recolor(param_6);\n        vec4 _4623 = t;\n        _4623.x = _2177.x;\n        _4623.y = _2177.y;\n        _4623.z = _2177.z;\n        t = _4623;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _709 = texture(tex_smp, p);\n    vec3 param = _709.xyz;\n    float param_1 = xform.y;\n    vec3 _719 = fa_tex_fix(param, param_1);\n    return vec4(_719, _709.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2189;\n    if (fa_fx_v > 0.5)\n    {\n        _2189 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2189 = tex_color(param);\n    }\n    return _2189;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3013 = (world_xy * quad_fs_params[101].xy) + quad_fs_params[101].zw;\n    vec4 _3020 = textureLod(fx_gi_tex_light_smp, _3013, 0.0);\n    float _3023 = _3013.x;\n    bool _3024 = _3023 >= 0.0;\n    bool _3030;\n    if (_3024)\n    {\n        _3030 = _3013.y >= 0.0;\n    }\n    else\n    {\n        _3030 = _3024;\n    }\n    bool _3036;\n    if (_3030)\n    {\n        _3036 = _3023 <= 1.0;\n    }\n    else\n    {\n        _3036 = _3030;\n    }\n    bool _3042;\n    if (_3036)\n    {\n        _3042 = _3013.y <= 1.0;\n    }\n    else\n    {\n        _3042 = _3036;\n    }\n    bool _3049;\n    if (_3042)\n    {\n        _3049 = _3020.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3049 = _3042;\n    }\n    vec3 _3050;\n    if (_3049)\n    {\n        _3050 = (_3020.xyz / vec3(_3020.w)) * quad_fs_params[102].x;\n    }\n    else\n    {\n        _3050 = vec3(0.0);\n    }\n    return _3050;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _200 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_200.x * 255.0) + 0.5) * 256.0) + floor((_200.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _302 = floor(tt);\n    float _312 = _302 - (1024.0 * floor(_302 * 0.0009765625));\n    float _315 = _312 + 1.0;\n    float i1 = _315;\n    if (_315 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _312;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _302);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _352 = length(d);\n    float result = 1.0;\n    if (_352 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _363 = atan(d.y, d.x);\n        float a = _363;\n        float _366;\n        if (_363 < 0.0)\n        {\n            _366 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _366 = a;\n        }\n        a = _366;\n        float _376 = _366 * 162.9746551513671875;\n        float _385 = min((size * 10.0) / _352, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _411 = floor(_376 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _385));\n            float param = v;\n            float param_1 = _411 - (1024.0 * floor(_411 * 0.0009765625));\n            float _425 = shadow_texel(param, param_1) * radius;\n            if (_425 < _352)\n            {\n                sum += _425;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _457 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _352)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _475 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _481 = 1.0 - (0.800000011920928955078125 * abs(_475));\n                float param_2 = v;\n                float param_3 = _376 + (_475 * _457);\n                float param_4 = _352;\n                float param_5 = radius;\n                acc += (_481 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _481;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _224 = length(d);\n    if (_224 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _237 = atan(d.y, d.x);\n    float a = _237;\n    float _240;\n    if (_237 < 0.0)\n    {\n        _240 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _240 = a;\n    }\n    a = _240;\n    float _252 = _240 * 162.9746551513671875;\n    float _257 = min(floor(_252), 1023.0);\n    float _264 = _257 + 1.0;\n    float i1 = _264;\n    if (_264 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _257;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _224) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _224) + 0.5, 0.0, 1.0), _252 - _257);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _562 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _566 = _562.x + 0.5;\n    vec2 c = vec2(_566, 0.5 - _562.y);\n    bool _574 = _566 >= 0.0;\n    bool _580;\n    if (_574)\n    {\n        _580 = c.x <= 1.0;\n    }\n    else\n    {\n        _580 = _574;\n    }\n    bool _586;\n    if (_580)\n    {\n        _586 = c.y >= 0.0;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y <= 1.0;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    vec2 _594 = c;\n    vec2 _599 = clamp(_594, vec2(0.001953125), vec2(0.998046875));\n    c = _599;\n    return vec3(cell.x + (_599.x * cell.w), cell.y + (_599.y * cell.z), float(_592));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 65].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 65];\n    vec4 param_1 = quad_fs_params[i * 1 + 81];\n    vec2 param_2 = d;\n    vec3 _2987 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _2987.xy, 0.0);\n    return cookie_value(param_3) * _2987.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3072 = quad_fs_params[0].y > 0.5;\n    if (_3072)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3108 = fa_tex_fix(param, param_1);\n        vec3 _3111 = (_3108 * 2.0) - vec3(1.0);\n        float _3118 = cos(params.y);\n        float _3120 = sin(params.y);\n        n = normalize(vec3((vec2(_3118, _3120) * _3111.x) + ((vec2(-_3120, _3118) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3111.y), max(_3111.z, 0.0500000007450580596923828125)));\n    }\n    bool _3153 = !_3072;\n    bool _3159;\n    if (_3153)\n    {\n        _3159 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3159 = _3153;\n    }\n    vec3 _3162;\n    if (_3159)\n    {\n        _3162 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3162 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3162;\n    if (quad_fs_params[102].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3187;\n    if (_3159)\n    {\n        _3187 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3187 = _3159;\n    }\n    if (_3187)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3313;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3224;\n        if (!_3159)\n        {\n            _3224 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3224 = _3159;\n        }\n        if (_3224)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3250 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3250) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3269 = vec3(_3250, quad_fs_params[i * 1 + 5].z);\n            l = _3269 / vec3(max(length(_3269), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3250;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3250;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3072)\n        {\n            _3313 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3313 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3313));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3572 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3576 = uv * _3572;\n    float _3582 = _3572.x;\n    float _3584 = _3572.y;\n    float _3586 = clamp(shape_rs.x, 0.0, min(_3582, _3584));\n    vec2 _3597 = (abs(_3576) - _3572) + vec2(_3586);\n    float d = (length(max(_3597, vec2(0.0))) + min(max(_3597.x, _3597.y), 0.0)) - _3586;\n    float ax = params.y;\n    bool _3618 = params.y > 15.0;\n    if (_3618)\n    {\n        ax -= 20.0;\n    }\n    float _3629;\n    if (ax <= (-1.5))\n    {\n        _3629 = (-2.0) - ax;\n    }\n    else\n    {\n        _3629 = 0.0;\n    }\n    if (_3629 > 0.0)\n    {\n        float _3643 = _3629 * 0.5;\n        d = abs(d + _3643) - _3643;\n    }\n    float _3651 = fwidth(d);\n    float _3652 = max(_3651, 9.9999997473787516355514526367188e-05);\n    float _3662 = clamp(0.5 - (d / max(shape_rs.y, _3652)), 0.0, 1.0);\n    float _3667;\n    if (shape_rs.y > _3652)\n    {\n        _3667 = (_3662 * _3662) * (3.0 - (2.0 * _3662));\n    }\n    else\n    {\n        _3667 = _3662;\n    }\n    vec4 c = color;\n    bool _3687 = (_3629 <= 0.0) && (ax > (-0.5));\n    if (_3687)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3701 = cos(ax);\n            float _3703 = sin(ax);\n            g = ((dot(_3576, vec2(_3701, _3703)) / max((abs(_3701) * _3582) + (abs(_3703) * _3584), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3618)\n        {\n            vec4 _3746 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3746;\n            vec3 param = _3746.xyz;\n            float param_1 = xform.y;\n            vec3 _3753 = fa_tex_fix(param, param_1);\n            vec4 _4688 = c;\n            _4688.x = _3753.x;\n            _4688.y = _3753.y;\n            _4688.z = _3753.z;\n            c = _4688;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3765 = scene_rgb(param_2);\n            vec4 _3790 = mix(vec4(color.xyz * color.w, color.w), vec4(_3765 * color2.w, color2.w), vec4(g));\n            float _3792 = _3790.w;\n            vec3 _3794;\n            if (_3792 > 9.9999997473787516355514526367188e-06)\n            {\n                _3794 = _3790.xyz / vec3(_3792);\n            }\n            else\n            {\n                _3794 = color.xyz;\n            }\n            c = vec4(_3794, _3792);\n        }\n    }\n    vec4 _4697 = c;\n    _4697.w = _4697.w * _3667;\n    c = _4697;\n    if (_3687 || (shape_rs.y > 0.0))\n    {\n        float _3839 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3848 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3848 + vec3(_3839 * 0.0039215688593685626983642578125);\n            vec3 _3854 = fa_srgb_to_linear(param_4);\n            vec4 _4700 = c;\n            _4700.x = _3854.x;\n            _4700.y = _3854.y;\n            _4700.z = _3854.z;\n            c = _4700;\n        }\n        else\n        {\n            vec4 _3864 = c;\n            vec3 _3867 = _3864.xyz + vec3(_3839 * 0.0039215688593685626983642578125);\n            vec4 _4707 = _3864;\n            _4707.x = _3867.x;\n            _4707.y = _3867.y;\n            _4707.z = _3867.z;\n            c = _4707;\n        }\n        vec4 _4712 = c;\n        _4712.w = clamp(_4712.w + ((_3839 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4712.w)), 0.0, 1.0);\n        c = _4712;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3350 = vec2(quad_fs_params[64].x, 0.0);\n    vec4 _3354 = textureGrad(tex_smp, fa_fx_p - _3350, fa_fx_ddx, fa_fx_ddy);\n    float _3355 = _3354.w;\n    vec4 _3367 = textureGrad(tex_smp, fa_fx_p + _3350, fa_fx_ddx, fa_fx_ddy);\n    float _3368 = _3367.w;\n    vec2 _3376 = vec2(0.0, quad_fs_params[64].y);\n    vec4 _3380 = textureGrad(tex_smp, fa_fx_p - _3376, fa_fx_ddx, fa_fx_ddy);\n    float _3381 = _3380.w;\n    vec4 _3393 = textureGrad(tex_smp, fa_fx_p + _3376, fa_fx_ddx, fa_fx_ddy);\n    float _3394 = _3393.w;\n    float _3409 = _3355 - _3368;\n    float _3412 = _3394 - _3381;\n    float _3422 = cos(params.y);\n    float _3424 = sin(params.y);\n    vec2 _3450 = ((vec2(_3422, _3424) * _3409) + ((vec2(-_3424, _3422) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3412)) / vec2(max(length(vec2(_3409, _3412)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3496 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3499 = length(_3496);\n            att = pow(clamp(1.0 - (_3499 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3496 / vec2(max(_3499, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3496;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3496;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3450, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[63].xyz) * (a0 * (1.0 - min(min(_3355, _3368), min(_3381, _3394))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _764 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _768 = _764.y;\n    return vec2(_764.x, mix(_768, 1.0 - _768, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _805 = base_mode < 0.5;\n    bool _816;\n    if (!_805)\n    {\n        _816 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _816 = _805;\n    }\n    float _817;\n    if (_816)\n    {\n        _817 = shape_half.x;\n    }\n    else\n    {\n        _817 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _817);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n    bool _836 = i.screen_uv.x < fa_material[0].x;\n    bool _845;\n    if (!_836)\n    {\n        _845 = i.screen_uv.y < fa_material[1].x;\n    }\n    else\n    {\n        _845 = _836;\n    }\n    if (_845)\n    {\n        discard;\n    }\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _874 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _879;\n    if (fa_fx_glyph)\n    {\n        _879 = _874.x;\n    }\n    else\n    {\n        _879 = _874.w;\n    }\n    bool _892 = p.x >= lo.x;\n    bool _900;\n    if (_892)\n    {\n        _900 = p.y >= lo.y;\n    }\n    else\n    {\n        _900 = _892;\n    }\n    bool _908;\n    if (_900)\n    {\n        _908 = p.x <= hi.x;\n    }\n    else\n    {\n        _908 = _900;\n    }\n    bool _916;\n    if (_908)\n    {\n        _916 = p.y <= hi.y;\n    }\n    else\n    {\n        _916 = _908;\n    }\n    return _916 ? _879 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1141 = floor(p);\n    vec2 _1144 = fract(p);\n    vec2 _1153 = (_1144 * _1144) * (vec2(3.0) - (_1144 * 2.0));\n    vec2 param = _1141;\n    vec2 param_1 = _1141 + vec2(1.0, 0.0);\n    float _1164 = _1153.x;\n    vec2 param_2 = _1141 + vec2(0.0, 1.0);\n    vec2 param_3 = _1141 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1164), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1164), _1153.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _925 = float((i % 3) - 1);\n    vec2 d = vec2(_925, float((i / 3) - 1));\n    bool _933 = _925 != 0.0;\n    bool _939;\n    if (_933)\n    {\n        _939 = d.y != 0.0;\n    }\n    else\n    {\n        _939 = _933;\n    }\n    if (_939 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _969;\n    float _1021;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _969 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _969 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _969;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _969) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1019 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1021 = min(m, _1019);\n            }\n            else\n            {\n                _1021 = max(m, _1019);\n            }\n            m = _1021;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1042 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1058 = (radius * float(k)) / _1042;\n        float _1065 = 1.0 - (float(k - 1) / _1042);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1058) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1065 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1042 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2213 = fa_fx_p - fa_fx_lo;\n    vec2 _2218 = _2213 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2222 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2223 = fa_fx_lo - _2222;\n    vec2 _2228 = fa_fx_hi + _2222;\n    bool _2234 = fa_fx_p.x >= _2223.x;\n    bool _2242;\n    if (_2234)\n    {\n        _2242 = fa_fx_p.y >= _2223.y;\n    }\n    else\n    {\n        _2242 = _2234;\n    }\n    bool _2250;\n    if (_2242)\n    {\n        _2250 = fa_fx_p.x <= _2228.x;\n    }\n    else\n    {\n        _2250 = _2242;\n    }\n    bool _2258;\n    if (_2250)\n    {\n        _2258 = fa_fx_p.y <= _2228.y;\n    }\n    else\n    {\n        _2258 = _2250;\n    }\n    bool inside = _2258;\n    bool _2260 = !_2258;\n    bool _2266;\n    if (_2260)\n    {\n        _2266 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2266 = _2260;\n    }\n    if (_2266)\n    {\n        vec2 _2273 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2273;\n        bool _2278 = fa_fx_in(param);\n        bool _2287;\n        if (!_2278)\n        {\n            vec2 param_1 = fa_fx_p + _2273;\n            _2287 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2287 = _2278;\n        }\n        inside = _2287;\n    }\n    float _2290;\n    if (inside)\n    {\n        _2290 = c.w;\n    }\n    else\n    {\n        _2290 = 0.0;\n    }\n    float alpha = _2290;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2223;\n    vec2 param_4 = _2228;\n    float _2307 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2213) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2350 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2357 = smoothstep(_2350, _2350 + 0.0199999995529651641845703125, n);\n        float _2361 = _2350 + fa_fx_dis_b.x;\n        alpha *= _2357;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2381 = scene_rgb(param_6);\n        rgb = mix(rgb, _2381, vec3(((1.0 - smoothstep(_2361, _2361 + 0.0199999995529651641845703125, n)) * _2357) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2420 = ((dot(_2218 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2431 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2437 = smoothstep(_2431, _2431 + 0.0199999995529651641845703125, _2420);\n        float _2441 = _2431 + fa_fx_burn_c.x;\n        alpha *= _2437;\n        vec3 _2481 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2485 = scene_rgb(param_7);\n        vec3 _2488 = mix(_2481, _2485, vec3((((1.0 - smoothstep(_2441, _2441 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2420)) * _2437) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2488;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2493 = scene_rgb(param_8);\n        rgb = mix(_2488, _2493, vec3(((1.0 - smoothstep(_2441, _2441 + 0.0199999995529651641845703125, _2420)) * _2437) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2514 = cos(fa_fx_grad_b.w);\n            float _2517 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2218 - vec2(0.5), vec2(_2514, _2517)) / ((abs(_2514) + abs(_2517)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2545 = scene_rgb(param_9);\n            rgb = mix(rgb, _2545, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2580 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2596 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2596 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2580))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2580), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2223;\n            vec2 param_14 = _2228;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2655 = scene_rgb(param_19);\n            rgb = mix(rgb, _2655, vec3((_2307 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _2674 = scene_rgb(param_20);\n            rgb = mix(rgb, _2674, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2707 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _2712 = 0.5 * _2707;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _2730 = scene_rgb(param_21);\n            rgb = mix(rgb, _2730, vec3((1.0 - smoothstep(0.0, _2712, abs(((dot(_2218 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2707, 1.0 + _2712, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _2746 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2764 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _2768 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _2768;\n            vec2 param_23 = _2223;\n            vec2 param_24 = _2228;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2764; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _2768 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2223;\n                vec2 param_29 = _2228;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2820 = ((s / (2.0 + float(_2764))) * fa_fx_shad_a.w) * _2746;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _2824 = scene_rgb(param_30);\n            acc = vec4(_2824 * _2820, _2820);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2223;\n            vec2 param_33 = _2228;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _2860 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2746;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _2864 = scene_rgb(param_37);\n            acc = vec4(_2864 * _2860, _2860) + (acc * (1.0 - _2860));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2223;\n            vec2 param_40 = _2228;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _2909 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2307)) * fa_fx_outl_a.w) * _2746;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _2913 = scene_rgb(param_45);\n            acc = vec4(_2913 * _2909, _2909) + (acc * (1.0 - _2909));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _2938 = acc;\n    vec4 _2942 = vec4(rgb * alpha, alpha) + (_2938 * (1.0 - alpha));\n    acc = _2942;\n    vec3 _2946;\n    if (_2942.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2946 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _2946 = rgb;\n    }\n    return vec4(_2946, acc.w);\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3893 = fa_fx_v > 0.5;\n    if (_3893)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3905 = params.x > 31.5;\n    if (_3905)\n    {\n        mode -= 32.0;\n    }\n    float _3913 = mode;\n    bool _3915 = _3913 > 15.5;\n    if (_3915)\n    {\n        mode -= 16.0;\n    }\n    float _3923 = mode;\n    bool _3925 = _3923 > 7.5;\n    if (_3925)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3915)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3915)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _3983 = fa_fx_color();\n                vec4 _3985 = _3983 * color;\n                vec4 param_4 = _3985;\n                float param_5 = mode;\n                float _3992 = _3985.w;\n                frag_color = vec4(lit_color(param_4, param_5), _3992);\n                if (quad_fs_params[63].w > 0.5)\n                {\n                    float param_6 = _3992;\n                    float param_7 = mode;\n                    vec4 _4008 = frag_color;\n                    vec3 _4010 = _4008.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4010.x;\n                    frag_color.y = _4010.y;\n                    frag_color.z = _4010.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_3893)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4032 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4036 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4036 * _4032.xyz, color.w * _4032.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4068 = length(uv);\n                    float _4071 = fwidth(_4068);\n                    float _4072 = max(_4071, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4068) / _4072) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4068) / _4072) + 0.5, 0.0, 1.0) * clamp(((_4068 - params.y) / _4072) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4112 = clamp(1.0 - _4068, 0.0, 1.0);\n                            cov = (_4112 * _4112) * (3.0 - (2.0 * _4112));\n                        }\n                    }\n                    vec3 _4121;\n                    if (_3915)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4121 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4121 = color.xyz;\n                    }\n                    frag_color = vec4(_4121, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[61].w > 0.5)\n    {\n        vec3 e = quad_fs_params[61].xyz;\n        if (quad_fs_params[61].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[62].xy) + quad_fs_params[62].zw, fa_fx_ddx * quad_fs_params[62].xy, fa_fx_ddy * quad_fs_params[62].xy).xyz;\n            float param_12 = quad_fs_params[61].w - 2.0;\n            vec3 _4185 = fa_tex_fix(param_11, param_12);\n            e *= _4185;\n        }\n        vec4 _4189 = frag_color;\n        vec3 _4191 = _4189.xyz + e;\n        frag_color.x = _4191.x;\n        frag_color.y = _4191.y;\n        frag_color.z = _4191.z;\n    }\n    float param_13 = mode;\n    QuadInput _4201 = fa_quad_input(param_13);\n    vec4 _4526 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(fa_fx_p, _4201.color, _4201.world_pos, _4201.screen_uv, _4201.time, _4201.mode, _4201.custom, _4201.life);\n    QuadSurface param_15 = QuadSurface(_4526);\n    fragment(param_14, param_15);\n    _4526 = param_15.color;\n    frag_color = param_15.color;\n    if (_3893)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3905)\n    {\n        vec4 _4226 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4231 = scene_rgb(param_17);\n        vec3 _4235 = mix(_4226.xyz, _4231, vec3(color2.w));\n        frag_color.x = _4235.x;\n        frag_color.y = _4235.y;\n        frag_color.z = _4235.z;\n    }\n    if (_3925)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4258 = quad_fs_params[53].w > 0.0;\n    bool _4266;\n    if (!_4258)\n    {\n        _4266 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4266 = _4258;\n    }\n    if (_4266)\n    {\n        vec3 _4280 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4286 = dot(_4280, quad_fs_params[55].xyz);\n        bool _4290 = quad_fs_params[55].w > 0.5;\n        float _4291;\n        if (_4290)\n        {\n            _4291 = _4286;\n        }\n        else\n        {\n            _4291 = length(_4280);\n        }\n        float _4303 = _4291 - quad_fs_params[54].x;\n        if (_4303 > 0.0)\n        {\n            float _4312 = quad_fs_params[53].w * _4303;\n            float tau = _4312 * _4312;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4328;\n                if (_4290)\n                {\n                    _4328 = world_xy.y - (quad_fs_params[55].y * _4286);\n                }\n                else\n                {\n                    _4328 = quad_fs_params[56].y;\n                }\n                float _4349 = mix(_4328, world_xy.y, clamp(quad_fs_params[54].x / _4291, 0.0, 1.0));\n                float _4353 = world_xy.y - _4349;\n                float _4358 = _4349 - quad_fs_params[54].z;\n                float _4363 = world_xy.y - quad_fs_params[54].z;\n                bool _4366 = _4358 <= 0.0;\n                bool _4367 = !_4366;\n                bool _4373;\n                if (_4367)\n                {\n                    _4373 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4373 = _4366;\n                }\n                float _4374;\n                if (_4373)\n                {\n                    _4374 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4374 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4358, 80.0));\n                }\n                bool _4401;\n                if (_4367)\n                {\n                    _4401 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4401 = _4366;\n                }\n                float _4402;\n                if (_4401)\n                {\n                    _4402 = quad_fs_params[54].y * _4358;\n                }\n                else\n                {\n                    _4402 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4358, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4427 = _4363 <= 0.0;\n                bool _4434;\n                if (!_4427)\n                {\n                    _4434 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4434 = _4427;\n                }\n                float _4435;\n                if (_4434)\n                {\n                    _4435 = quad_fs_params[54].y * _4363;\n                }\n                else\n                {\n                    _4435 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4363, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4462;\n                if (abs(_4353) < 0.001000000047497451305389404296875)\n                {\n                    _4462 = _4374;\n                }\n                else\n                {\n                    _4462 = (_4435 - _4402) / _4353;\n                }\n                tau += (_4303 * max(_4462, 0.0));\n            }\n            vec4 _4485 = frag_color;\n            vec3 _4493 = mix(_4485.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4493.x;\n            frag_color.y = _4493.y;\n            frag_color.z = _4493.z;\n        }\n    }\n}\n\n",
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
            "inst_name": "_753",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_833",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[103];\nuniform vec4 fa_material[2];\nlayout(binding = 0) uniform sampler2D tex_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _143 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _149 = _143.y;\n    return vec2(_143.x, mix(_149, 1.0 - _149, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _192 = base_mode < 0.5;\n    bool _203;\n    if (!_192)\n    {\n        _203 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _203 = _192;\n    }\n    float _204;\n    if (_203)\n    {\n        _204 = shape_half.x;\n    }\n    else\n    {\n        _204 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _204);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n    bool _224 = i.screen_uv.x < fa_material[0].x;\n    bool _233;\n    if (!_224)\n    {\n        _233 = i.screen_uv.y < fa_material[1].x;\n    }\n    else\n    {\n        _233 = _224;\n    }\n    if (_233)\n    {\n        discard;\n    }\n}\n\nvoid main()\n{\n    vec4 _249 = texture(tex_smp, uv);\n    vec3 param = _249.xyz;\n    float param_1 = xform.y;\n    vec3 _260 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_260, _249.w) * color;\n    float param_2 = 0.0;\n    vec4 _316 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_316);\n    fragment(param_3, param_4);\n    _316 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "inst_name": "_131",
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
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_221",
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
