{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "cf6eb5b307ea6ff6cfacbf5d8156995d0e4c49d3544cfbc481c272faa335c079",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nuniform vec4 vs_params[7];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _171 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _176 = _171;\n        _176.x = _82.x;\n        _176.y = _82.y;\n        _176.z = _82.z;\n        _171 = _176;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _171;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[102];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1093 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1103 = _1093 + vec3(dot(_1093, _1093.yzx + vec3(33.3300018310546875)));\n    return fract((_1103.x + _1103.y) * _1103.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1188 = int(fa_fx_v + 0.5);\n    int t = _1188;\n    int param = _1188;\n    vec4 _1192 = fa_fx_texel(param);\n    vec4 h0 = _1192;\n    fa_fx_glyph = _1192.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1219 = t;\n        int _1220 = _1219 + int(h0.x - 0.5);\n        t = _1220;\n        int param_2 = _1220;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1228 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1233 = fa_fx_texel(param_4);\n    t += 3;\n    int _1240 = int(h0.x + 0.5);\n    fa_fx_mask = _1240;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1233.xy;\n    vec2 cell = gcell;\n    vec2 _1255;\n    if (fa_fx_glyph)\n    {\n        _1255 = gframe.xy;\n    }\n    else\n    {\n        _1255 = _1228.xy;\n    }\n    vec2 lo = _1255;\n    vec2 _1266;\n    if (fa_fx_glyph)\n    {\n        _1266 = gframe.zw;\n    }\n    else\n    {\n        _1266 = _1228.zw;\n    }\n    vec2 hi = _1266;\n    if (h0.y > 0.5)\n    {\n        vec2 _1282 = _1228.xy;\n        vec2 _1285 = _1228.zw;\n        vec2 _1289 = floor(((uv - _1282) / _1285) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1289;\n        vec2 _1296 = _1282 + (_1289 * _1285);\n        lo = _1296;\n        hi = _1296 + _1233.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1240 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1240 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1240 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1240 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1240 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1240 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1240 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1240 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1444 = (_1240 & 256) != 0;\n    if (_1444)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1240 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1468 = (_1240 & 1024) != 0;\n    if (_1468)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1480 = (_1240 & 2048) != 0;\n    if (_1480)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1492 = (_1240 & 4096) != 0;\n    if (_1492)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1240 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1240 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1240 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1240 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1571 = (_1240 & 131072) != 0;\n    if (_1571)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1240 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1600 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1480)\n        {\n            float _1614 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1619 = (lo + hi) * 0.5;\n            p = _1619 + ((p - _1619) * vec2(1.0 / _1614, _1614));\n        }\n        if (_1571)\n        {\n            float _1639;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1639 = 1.0 - _1600.y;\n            }\n            else\n            {\n                _1639 = _1600.y;\n            }\n            float _1649 = clamp(_1639, 0.0, 1.0);\n            vec2 _4555 = p;\n            _4555.x = _4555.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1649) * _1649) * fa_fx_upp.x);\n            p = _4555;\n        }\n        if (_1468)\n        {\n            vec2 _1683 = (p - lo) / fa_fx_upp;\n            float _1688 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1692 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_1683.y * _1688) + _1692), fa_fx_wave.y * sin((_1683.x * _1688) + _1692)) * fa_fx_upp);\n        }\n        if (_1444)\n        {\n            float _1737 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_1737, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_1737 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4564 = p;\n                _4564.x = _4564.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4564;\n            }\n        }\n        if (_1492)\n        {\n            vec2 _1786 = (p - lo) / fa_fx_upp;\n            vec2 _1792 = (hi - lo) / fa_fx_upp;\n            vec2 _1811 = lo + ((floor((floor(_1786 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1814 = _1786.x;\n            bool _1815 = _1814 >= 0.0;\n            bool _1821;\n            if (_1815)\n            {\n                _1821 = _1786.y >= 0.0;\n            }\n            else\n            {\n                _1821 = _1815;\n            }\n            bool _1829;\n            if (_1821)\n            {\n                _1829 = _1814 <= _1792.x;\n            }\n            else\n            {\n                _1829 = _1821;\n            }\n            bool _1837;\n            if (_1829)\n            {\n                _1837 = _1786.y <= _1792.y;\n            }\n            else\n            {\n                _1837 = _1829;\n            }\n            vec2 _1839;\n            if (_1837)\n            {\n                vec2 _1845 = fa_fx_upp * 0.5;\n                _1839 = clamp(_1811, lo + _1845, hi - _1845);\n            }\n            else\n            {\n                _1839 = _1811;\n            }\n            p = _1839;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _690 = fa_linear_to_srgb(param);\n        c = _690;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _698 = fa_srgb_to_linear(param_1);\n            c = _698;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1861 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _1861.x);\n    }\n    vec3 param = _1861.xyz;\n    float param_1 = xform.y;\n    vec3 _1875 = fa_tex_fix(param, param_1);\n    return vec4(_1875, _1861.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1887 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1893 = _1887.x;\n    bool _1895 = p.x >= (fa_fx_lo.x - _1893);\n    bool _1906;\n    if (_1895)\n    {\n        _1906 = p.y >= (fa_fx_lo.y - _1887.y);\n    }\n    else\n    {\n        _1906 = _1895;\n    }\n    bool _1917;\n    if (_1906)\n    {\n        _1917 = p.x <= (fa_fx_hi.x + _1893);\n    }\n    else\n    {\n        _1917 = _1906;\n    }\n    bool _1928;\n    if (_1917)\n    {\n        _1928 = p.y <= (fa_fx_hi.y + _1887.y);\n    }\n    else\n    {\n        _1928 = _1917;\n    }\n    return _1928;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _735 = fa_srgb_to_linear(param);\n        c = _735;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _1942;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _1948 = fa_linear_to_srgb(param);\n            _1942 = _1948;\n        }\n        else\n        {\n            _1942 = c;\n        }\n        vec3 res = c;\n        int _1961 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _1961; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _1985 = fa_fx_texel(param_2);\n            vec3 param_3 = _1985.xyz;\n            vec3 _2000 = scene_rgb(param_3);\n            res = mix(res, _2000, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1942, fa_fx_texel(param_1).xyz))) * _1985.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4580 = t;\n        _4580.w = 0.0;\n        t = _4580;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2070 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2074 = fa_fx_p - _2070;\n        vec2 param_2 = _2074;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2080 = fa_fx_p + _2070;\n        vec2 param_3 = _2080;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2074;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4582 = tr;\n            _4582.w = 0.0;\n            tr = _4582;\n        }\n        vec2 param_5 = _2080;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4584 = tb;\n            _4584.w = 0.0;\n            tb = _4584;\n        }\n        float _2109 = max(t.w, max(tr.w, tb.w));\n        vec3 _2130;\n        if (_2109 > 9.9999997473787516355514526367188e-06)\n        {\n            _2130 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2109);\n        }\n        else\n        {\n            _2130 = t.xyz;\n        }\n        t = vec4(_2130, _2109);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2153 = fa_fx_recolor(param_6);\n        vec4 _4595 = t;\n        _4595.x = _2153.x;\n        _4595.y = _2153.y;\n        _4595.z = _2153.z;\n        t = _4595;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _709 = texture(tex_smp, p);\n    vec3 param = _709.xyz;\n    float param_1 = xform.y;\n    vec3 _719 = fa_tex_fix(param, param_1);\n    return vec4(_719, _709.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2165;\n    if (fa_fx_v > 0.5)\n    {\n        _2165 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2165 = tex_color(param);\n    }\n    return _2165;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _2989 = (world_xy * quad_fs_params[100].xy) + quad_fs_params[100].zw;\n    vec4 _2996 = textureLod(fx_gi_tex_light_smp, _2989, 0.0);\n    float _2999 = _2989.x;\n    bool _3000 = _2999 >= 0.0;\n    bool _3006;\n    if (_3000)\n    {\n        _3006 = _2989.y >= 0.0;\n    }\n    else\n    {\n        _3006 = _3000;\n    }\n    bool _3012;\n    if (_3006)\n    {\n        _3012 = _2999 <= 1.0;\n    }\n    else\n    {\n        _3012 = _3006;\n    }\n    bool _3018;\n    if (_3012)\n    {\n        _3018 = _2989.y <= 1.0;\n    }\n    else\n    {\n        _3018 = _3012;\n    }\n    bool _3025;\n    if (_3018)\n    {\n        _3025 = _2996.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3025 = _3018;\n    }\n    vec3 _3026;\n    if (_3025)\n    {\n        _3026 = (_2996.xyz / vec3(_2996.w)) * quad_fs_params[101].x;\n    }\n    else\n    {\n        _3026 = vec3(0.0);\n    }\n    return _3026;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _200 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_200.x * 255.0) + 0.5) * 256.0) + floor((_200.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _302 = floor(tt);\n    float _312 = _302 - (1024.0 * floor(_302 * 0.0009765625));\n    float _315 = _312 + 1.0;\n    float i1 = _315;\n    if (_315 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _312;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _302);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _352 = length(d);\n    float result = 1.0;\n    if (_352 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _363 = atan(d.y, d.x);\n        float a = _363;\n        float _366;\n        if (_363 < 0.0)\n        {\n            _366 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _366 = a;\n        }\n        a = _366;\n        float _376 = _366 * 162.9746551513671875;\n        float _385 = min((size * 10.0) / _352, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _411 = floor(_376 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _385));\n            float param = v;\n            float param_1 = _411 - (1024.0 * floor(_411 * 0.0009765625));\n            float _425 = shadow_texel(param, param_1) * radius;\n            if (_425 < _352)\n            {\n                sum += _425;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _457 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _352)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _475 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _481 = 1.0 - (0.800000011920928955078125 * abs(_475));\n                float param_2 = v;\n                float param_3 = _376 + (_475 * _457);\n                float param_4 = _352;\n                float param_5 = radius;\n                acc += (_481 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _481;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _224 = length(d);\n    if (_224 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _237 = atan(d.y, d.x);\n    float a = _237;\n    float _240;\n    if (_237 < 0.0)\n    {\n        _240 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _240 = a;\n    }\n    a = _240;\n    float _252 = _240 * 162.9746551513671875;\n    float _257 = min(floor(_252), 1023.0);\n    float _264 = _257 + 1.0;\n    float i1 = _264;\n    if (_264 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _257;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _224) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _224) + 0.5, 0.0, 1.0), _252 - _257);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _562 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _566 = _562.x + 0.5;\n    vec2 c = vec2(_566, 0.5 - _562.y);\n    bool _574 = _566 >= 0.0;\n    bool _580;\n    if (_574)\n    {\n        _580 = c.x <= 1.0;\n    }\n    else\n    {\n        _580 = _574;\n    }\n    bool _586;\n    if (_580)\n    {\n        _586 = c.y >= 0.0;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y <= 1.0;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    vec2 _594 = c;\n    vec2 _599 = clamp(_594, vec2(0.001953125), vec2(0.998046875));\n    c = _599;\n    return vec3(cell.x + (_599.x * cell.w), cell.y + (_599.y * cell.z), float(_592));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 64].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 64];\n    vec4 param_1 = quad_fs_params[i * 1 + 80];\n    vec2 param_2 = d;\n    vec3 _2963 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _2963.xy, 0.0);\n    return cookie_value(param_3) * _2963.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3048 = quad_fs_params[0].y > 0.5;\n    if (_3048)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3084 = fa_tex_fix(param, param_1);\n        vec3 _3087 = (_3084 * 2.0) - vec3(1.0);\n        float _3094 = cos(params.y);\n        float _3096 = sin(params.y);\n        n = normalize(vec3((vec2(_3094, _3096) * _3087.x) + ((vec2(-_3096, _3094) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3087.y), max(_3087.z, 0.0500000007450580596923828125)));\n    }\n    bool _3129 = !_3048;\n    bool _3135;\n    if (_3129)\n    {\n        _3135 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3135 = _3129;\n    }\n    vec3 _3138;\n    if (_3135)\n    {\n        _3138 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3138 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3138;\n    if (quad_fs_params[101].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3163;\n    if (_3135)\n    {\n        _3163 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3163 = _3135;\n    }\n    if (_3163)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3289;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3200;\n        if (!_3135)\n        {\n            _3200 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3200 = _3135;\n        }\n        if (_3200)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3226 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3226) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3245 = vec3(_3226, quad_fs_params[i * 1 + 5].z);\n            l = _3245 / vec3(max(length(_3245), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3226;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3226;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3048)\n        {\n            _3289 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3289 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3289));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3548 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3552 = uv * _3548;\n    float _3558 = _3548.x;\n    float _3560 = _3548.y;\n    float _3562 = clamp(shape_rs.x, 0.0, min(_3558, _3560));\n    vec2 _3573 = (abs(_3552) - _3548) + vec2(_3562);\n    float d = (length(max(_3573, vec2(0.0))) + min(max(_3573.x, _3573.y), 0.0)) - _3562;\n    float ax = params.y;\n    bool _3594 = params.y > 15.0;\n    if (_3594)\n    {\n        ax -= 20.0;\n    }\n    float _3605;\n    if (ax <= (-1.5))\n    {\n        _3605 = (-2.0) - ax;\n    }\n    else\n    {\n        _3605 = 0.0;\n    }\n    if (_3605 > 0.0)\n    {\n        float _3619 = _3605 * 0.5;\n        d = abs(d + _3619) - _3619;\n    }\n    float _3627 = fwidth(d);\n    float _3628 = max(_3627, 9.9999997473787516355514526367188e-05);\n    float _3638 = clamp(0.5 - (d / max(shape_rs.y, _3628)), 0.0, 1.0);\n    float _3643;\n    if (shape_rs.y > _3628)\n    {\n        _3643 = (_3638 * _3638) * (3.0 - (2.0 * _3638));\n    }\n    else\n    {\n        _3643 = _3638;\n    }\n    vec4 c = color;\n    bool _3663 = (_3605 <= 0.0) && (ax > (-0.5));\n    if (_3663)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3677 = cos(ax);\n            float _3679 = sin(ax);\n            g = ((dot(_3552, vec2(_3677, _3679)) / max((abs(_3677) * _3558) + (abs(_3679) * _3560), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3594)\n        {\n            vec4 _3722 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3722;\n            vec3 param = _3722.xyz;\n            float param_1 = xform.y;\n            vec3 _3729 = fa_tex_fix(param, param_1);\n            vec4 _4660 = c;\n            _4660.x = _3729.x;\n            _4660.y = _3729.y;\n            _4660.z = _3729.z;\n            c = _4660;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3741 = scene_rgb(param_2);\n            vec4 _3766 = mix(vec4(color.xyz * color.w, color.w), vec4(_3741 * color2.w, color2.w), vec4(g));\n            float _3768 = _3766.w;\n            vec3 _3770;\n            if (_3768 > 9.9999997473787516355514526367188e-06)\n            {\n                _3770 = _3766.xyz / vec3(_3768);\n            }\n            else\n            {\n                _3770 = color.xyz;\n            }\n            c = vec4(_3770, _3768);\n        }\n    }\n    vec4 _4669 = c;\n    _4669.w = _4669.w * _3643;\n    c = _4669;\n    if (_3663 || (shape_rs.y > 0.0))\n    {\n        float _3811 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3820 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3820 + vec3(_3811 * 0.0039215688593685626983642578125);\n            vec3 _3826 = fa_srgb_to_linear(param_4);\n            vec4 _4672 = c;\n            _4672.x = _3826.x;\n            _4672.y = _3826.y;\n            _4672.z = _3826.z;\n            c = _4672;\n        }\n        else\n        {\n            vec4 _3836 = c;\n            vec3 _3839 = _3836.xyz + vec3(_3811 * 0.0039215688593685626983642578125);\n            vec4 _4679 = _3836;\n            _4679.x = _3839.x;\n            _4679.y = _3839.y;\n            _4679.z = _3839.z;\n            c = _4679;\n        }\n        vec4 _4684 = c;\n        _4684.w = clamp(_4684.w + ((_3811 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4684.w)), 0.0, 1.0);\n        c = _4684;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3326 = vec2(quad_fs_params[63].x, 0.0);\n    vec4 _3330 = textureGrad(tex_smp, fa_fx_p - _3326, fa_fx_ddx, fa_fx_ddy);\n    float _3331 = _3330.w;\n    vec4 _3343 = textureGrad(tex_smp, fa_fx_p + _3326, fa_fx_ddx, fa_fx_ddy);\n    float _3344 = _3343.w;\n    vec2 _3352 = vec2(0.0, quad_fs_params[63].y);\n    vec4 _3356 = textureGrad(tex_smp, fa_fx_p - _3352, fa_fx_ddx, fa_fx_ddy);\n    float _3357 = _3356.w;\n    vec4 _3369 = textureGrad(tex_smp, fa_fx_p + _3352, fa_fx_ddx, fa_fx_ddy);\n    float _3370 = _3369.w;\n    float _3385 = _3331 - _3344;\n    float _3388 = _3370 - _3357;\n    float _3398 = cos(params.y);\n    float _3400 = sin(params.y);\n    vec2 _3426 = ((vec2(_3398, _3400) * _3385) + ((vec2(-_3400, _3398) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3388)) / vec2(max(length(vec2(_3385, _3388)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3472 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3475 = length(_3472);\n            att = pow(clamp(1.0 - (_3475 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3472 / vec2(max(_3475, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3472;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3472;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3426, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[62].xyz) * (a0 * (1.0 - min(min(_3331, _3344), min(_3357, _3370))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _759 = gl_FragCoord.xy * quad_fs_params[59].xy;\n    float _763 = _759.y;\n    return vec2(_759.x, mix(_763, 1.0 - _763, quad_fs_params[59].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _801 = base_mode < 0.5;\n    bool _812;\n    if (!_801)\n    {\n        _812 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _812 = _801;\n    }\n    float _813;\n    if (_812)\n    {\n        _813 = shape_half.x;\n    }\n    else\n    {\n        _813 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _813);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _850 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _855;\n    if (fa_fx_glyph)\n    {\n        _855 = _850.x;\n    }\n    else\n    {\n        _855 = _850.w;\n    }\n    bool _868 = p.x >= lo.x;\n    bool _876;\n    if (_868)\n    {\n        _876 = p.y >= lo.y;\n    }\n    else\n    {\n        _876 = _868;\n    }\n    bool _884;\n    if (_876)\n    {\n        _884 = p.x <= hi.x;\n    }\n    else\n    {\n        _884 = _876;\n    }\n    bool _892;\n    if (_884)\n    {\n        _892 = p.y <= hi.y;\n    }\n    else\n    {\n        _892 = _884;\n    }\n    return _892 ? _855 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1117 = floor(p);\n    vec2 _1120 = fract(p);\n    vec2 _1129 = (_1120 * _1120) * (vec2(3.0) - (_1120 * 2.0));\n    vec2 param = _1117;\n    vec2 param_1 = _1117 + vec2(1.0, 0.0);\n    float _1140 = _1129.x;\n    vec2 param_2 = _1117 + vec2(0.0, 1.0);\n    vec2 param_3 = _1117 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1140), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1140), _1129.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _901 = float((i % 3) - 1);\n    vec2 d = vec2(_901, float((i / 3) - 1));\n    bool _909 = _901 != 0.0;\n    bool _915;\n    if (_909)\n    {\n        _915 = d.y != 0.0;\n    }\n    else\n    {\n        _915 = _909;\n    }\n    if (_915 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _945;\n    float _997;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _945 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _945 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _945;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _945) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _995 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _997 = min(m, _995);\n            }\n            else\n            {\n                _997 = max(m, _995);\n            }\n            m = _997;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1018 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1034 = (radius * float(k)) / _1018;\n        float _1041 = 1.0 - (float(k - 1) / _1018);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1034) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1041 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1018 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2189 = fa_fx_p - fa_fx_lo;\n    vec2 _2194 = _2189 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2198 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2199 = fa_fx_lo - _2198;\n    vec2 _2204 = fa_fx_hi + _2198;\n    bool _2210 = fa_fx_p.x >= _2199.x;\n    bool _2218;\n    if (_2210)\n    {\n        _2218 = fa_fx_p.y >= _2199.y;\n    }\n    else\n    {\n        _2218 = _2210;\n    }\n    bool _2226;\n    if (_2218)\n    {\n        _2226 = fa_fx_p.x <= _2204.x;\n    }\n    else\n    {\n        _2226 = _2218;\n    }\n    bool _2234;\n    if (_2226)\n    {\n        _2234 = fa_fx_p.y <= _2204.y;\n    }\n    else\n    {\n        _2234 = _2226;\n    }\n    bool inside = _2234;\n    bool _2236 = !_2234;\n    bool _2242;\n    if (_2236)\n    {\n        _2242 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2242 = _2236;\n    }\n    if (_2242)\n    {\n        vec2 _2249 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2249;\n        bool _2254 = fa_fx_in(param);\n        bool _2263;\n        if (!_2254)\n        {\n            vec2 param_1 = fa_fx_p + _2249;\n            _2263 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2263 = _2254;\n        }\n        inside = _2263;\n    }\n    float _2266;\n    if (inside)\n    {\n        _2266 = c.w;\n    }\n    else\n    {\n        _2266 = 0.0;\n    }\n    float alpha = _2266;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2199;\n    vec2 param_4 = _2204;\n    float _2283 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2189) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2326 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2333 = smoothstep(_2326, _2326 + 0.0199999995529651641845703125, n);\n        float _2337 = _2326 + fa_fx_dis_b.x;\n        alpha *= _2333;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2357 = scene_rgb(param_6);\n        rgb = mix(rgb, _2357, vec3(((1.0 - smoothstep(_2337, _2337 + 0.0199999995529651641845703125, n)) * _2333) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2396 = ((dot(_2194 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2407 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2413 = smoothstep(_2407, _2407 + 0.0199999995529651641845703125, _2396);\n        float _2417 = _2407 + fa_fx_burn_c.x;\n        alpha *= _2413;\n        vec3 _2457 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2461 = scene_rgb(param_7);\n        vec3 _2464 = mix(_2457, _2461, vec3((((1.0 - smoothstep(_2417, _2417 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2396)) * _2413) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2464;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2469 = scene_rgb(param_8);\n        rgb = mix(_2464, _2469, vec3(((1.0 - smoothstep(_2417, _2417 + 0.0199999995529651641845703125, _2396)) * _2413) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2490 = cos(fa_fx_grad_b.w);\n            float _2493 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2194 - vec2(0.5), vec2(_2490, _2493)) / ((abs(_2490) + abs(_2493)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2521 = scene_rgb(param_9);\n            rgb = mix(rgb, _2521, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2556 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2572 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2572 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2556))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2556), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2199;\n            vec2 param_14 = _2204;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2631 = scene_rgb(param_19);\n            rgb = mix(rgb, _2631, vec3((_2283 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _2650 = scene_rgb(param_20);\n            rgb = mix(rgb, _2650, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2683 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _2688 = 0.5 * _2683;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _2706 = scene_rgb(param_21);\n            rgb = mix(rgb, _2706, vec3((1.0 - smoothstep(0.0, _2688, abs(((dot(_2194 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2683, 1.0 + _2688, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _2722 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2740 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _2744 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _2744;\n            vec2 param_23 = _2199;\n            vec2 param_24 = _2204;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2740; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _2744 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2199;\n                vec2 param_29 = _2204;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2796 = ((s / (2.0 + float(_2740))) * fa_fx_shad_a.w) * _2722;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _2800 = scene_rgb(param_30);\n            acc = vec4(_2800 * _2796, _2796);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2199;\n            vec2 param_33 = _2204;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _2836 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2722;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _2840 = scene_rgb(param_37);\n            acc = vec4(_2840 * _2836, _2836) + (acc * (1.0 - _2836));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2199;\n            vec2 param_40 = _2204;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _2885 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2283)) * fa_fx_outl_a.w) * _2722;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _2889 = scene_rgb(param_45);\n            acc = vec4(_2889 * _2885, _2885) + (acc * (1.0 - _2885));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _2914 = acc;\n    vec4 _2918 = vec4(rgb * alpha, alpha) + (_2914 * (1.0 - alpha));\n    acc = _2918;\n    vec3 _2922;\n    if (_2918.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2922 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _2922 = rgb;\n    }\n    return vec4(_2922, acc.w);\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3865 = fa_fx_v > 0.5;\n    if (_3865)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3877 = params.x > 31.5;\n    if (_3877)\n    {\n        mode -= 32.0;\n    }\n    float _3885 = mode;\n    bool _3887 = _3885 > 15.5;\n    if (_3887)\n    {\n        mode -= 16.0;\n    }\n    float _3895 = mode;\n    bool _3897 = _3895 > 7.5;\n    if (_3897)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3887)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3887)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _3955 = fa_fx_color();\n                vec4 _3957 = _3955 * color;\n                vec4 param_4 = _3957;\n                float param_5 = mode;\n                float _3964 = _3957.w;\n                frag_color = vec4(lit_color(param_4, param_5), _3964);\n                if (quad_fs_params[62].w > 0.5)\n                {\n                    float param_6 = _3964;\n                    float param_7 = mode;\n                    vec4 _3980 = frag_color;\n                    vec3 _3982 = _3980.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _3982.x;\n                    frag_color.y = _3982.y;\n                    frag_color.z = _3982.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_3865)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4004 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4008 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4008 * _4004.xyz, color.w * _4004.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4040 = length(uv);\n                    float _4043 = fwidth(_4040);\n                    float _4044 = max(_4043, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4040) / _4044) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4040) / _4044) + 0.5, 0.0, 1.0) * clamp(((_4040 - params.y) / _4044) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4084 = clamp(1.0 - _4040, 0.0, 1.0);\n                            cov = (_4084 * _4084) * (3.0 - (2.0 * _4084));\n                        }\n                    }\n                    vec3 _4093;\n                    if (_3887)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4093 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4093 = color.xyz;\n                    }\n                    frag_color = vec4(_4093, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[60].w > 0.5)\n    {\n        vec3 e = quad_fs_params[60].xyz;\n        if (quad_fs_params[60].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[61].xy) + quad_fs_params[61].zw, fa_fx_ddx * quad_fs_params[61].xy, fa_fx_ddy * quad_fs_params[61].xy).xyz;\n            float param_12 = quad_fs_params[60].w - 2.0;\n            vec3 _4157 = fa_tex_fix(param_11, param_12);\n            e *= _4157;\n        }\n        vec4 _4161 = frag_color;\n        vec3 _4163 = _4161.xyz + e;\n        frag_color.x = _4163.x;\n        frag_color.y = _4163.y;\n        frag_color.z = _4163.z;\n    }\n    float param_13 = mode;\n    QuadInput _4173 = fa_quad_input(param_13);\n    vec4 _4498 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(fa_fx_p, _4173.color, _4173.world_pos, _4173.screen_uv, _4173.time, _4173.mode, _4173.custom, _4173.life);\n    QuadSurface param_15 = QuadSurface(_4498);\n    fragment(param_14, param_15);\n    _4498 = param_15.color;\n    frag_color = param_15.color;\n    if (_3865)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3877)\n    {\n        vec4 _4198 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4203 = scene_rgb(param_17);\n        vec3 _4207 = mix(_4198.xyz, _4203, vec3(color2.w));\n        frag_color.x = _4207.x;\n        frag_color.y = _4207.y;\n        frag_color.z = _4207.z;\n    }\n    if (_3897)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4230 = quad_fs_params[53].w > 0.0;\n    bool _4238;\n    if (!_4230)\n    {\n        _4238 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4238 = _4230;\n    }\n    if (_4238)\n    {\n        vec3 _4252 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4258 = dot(_4252, quad_fs_params[55].xyz);\n        bool _4262 = quad_fs_params[55].w > 0.5;\n        float _4263;\n        if (_4262)\n        {\n            _4263 = _4258;\n        }\n        else\n        {\n            _4263 = length(_4252);\n        }\n        float _4275 = _4263 - quad_fs_params[54].x;\n        if (_4275 > 0.0)\n        {\n            float _4284 = quad_fs_params[53].w * _4275;\n            float tau = _4284 * _4284;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4300;\n                if (_4262)\n                {\n                    _4300 = world_xy.y - (quad_fs_params[55].y * _4258);\n                }\n                else\n                {\n                    _4300 = quad_fs_params[56].y;\n                }\n                float _4321 = mix(_4300, world_xy.y, clamp(quad_fs_params[54].x / _4263, 0.0, 1.0));\n                float _4325 = world_xy.y - _4321;\n                float _4330 = _4321 - quad_fs_params[54].z;\n                float _4335 = world_xy.y - quad_fs_params[54].z;\n                bool _4338 = _4330 <= 0.0;\n                bool _4339 = !_4338;\n                bool _4345;\n                if (_4339)\n                {\n                    _4345 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4345 = _4338;\n                }\n                float _4346;\n                if (_4345)\n                {\n                    _4346 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4346 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4330, 80.0));\n                }\n                bool _4373;\n                if (_4339)\n                {\n                    _4373 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4373 = _4338;\n                }\n                float _4374;\n                if (_4373)\n                {\n                    _4374 = quad_fs_params[54].y * _4330;\n                }\n                else\n                {\n                    _4374 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4330, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4399 = _4335 <= 0.0;\n                bool _4406;\n                if (!_4399)\n                {\n                    _4406 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4406 = _4399;\n                }\n                float _4407;\n                if (_4406)\n                {\n                    _4407 = quad_fs_params[54].y * _4335;\n                }\n                else\n                {\n                    _4407 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4335, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4434;\n                if (abs(_4325) < 0.001000000047497451305389404296875)\n                {\n                    _4434 = _4346;\n                }\n                else\n                {\n                    _4434 = (_4407 - _4374) / _4325;\n                }\n                tau += (_4275 * max(_4434, 0.0));\n            }\n            vec4 _4457 = frag_color;\n            vec3 _4465 = mix(_4457.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4465.x;\n            frag_color.y = _4465.y;\n            frag_color.z = _4465.z;\n        }\n    }\n}\n\n",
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
            "inst_name": "_753",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 102,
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[102];\nlayout(binding = 0) uniform sampler2D tex_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _138 = gl_FragCoord.xy * quad_fs_params[59].xy;\n    float _144 = _138.y;\n    return vec2(_138.x, mix(_144, 1.0 - _144, quad_fs_params[59].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _188 = base_mode < 0.5;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _200);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n}\n\nvoid main()\n{\n    vec4 _225 = texture(tex_smp, uv);\n    vec3 param = _225.xyz;\n    float param_1 = xform.y;\n    vec3 _236 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_236, _225.w) * color;\n    float param_2 = 0.0;\n    vec4 _292 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_292);\n    fragment(param_3, param_4);\n    _292 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "inst_name": "_131",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 102,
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
