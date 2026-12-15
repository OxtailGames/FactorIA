{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "cf6eb5b307ea6ff6cfacbf5d8156995d0e4c49d3544cfbc481c272faa335c079",
  "slang": "glsl430",
  "params": [],
  "textures": [
    "mask"
  ],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nuniform vec4 vs_params[7];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _177 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _182 = _177;\n        _182.x = _82.x;\n        _182.y = _82.y;\n        _182.z = _82.z;\n        _177 = _182;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _177;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[102];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 8) uniform sampler2D mask_mask_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1108 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1118 = _1108 + vec3(dot(_1108, _1108.yzx + vec3(33.3300018310546875)));\n    return fract((_1118.x + _1118.y) * _1118.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1203 = int(fa_fx_v + 0.5);\n    int t = _1203;\n    int param = _1203;\n    vec4 _1207 = fa_fx_texel(param);\n    vec4 h0 = _1207;\n    fa_fx_glyph = _1207.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1234 = t;\n        int _1235 = _1234 + int(h0.x - 0.5);\n        t = _1235;\n        int param_2 = _1235;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1243 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1248 = fa_fx_texel(param_4);\n    t += 3;\n    int _1255 = int(h0.x + 0.5);\n    fa_fx_mask = _1255;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1248.xy;\n    vec2 cell = gcell;\n    vec2 _1270;\n    if (fa_fx_glyph)\n    {\n        _1270 = gframe.xy;\n    }\n    else\n    {\n        _1270 = _1243.xy;\n    }\n    vec2 lo = _1270;\n    vec2 _1281;\n    if (fa_fx_glyph)\n    {\n        _1281 = gframe.zw;\n    }\n    else\n    {\n        _1281 = _1243.zw;\n    }\n    vec2 hi = _1281;\n    if (h0.y > 0.5)\n    {\n        vec2 _1297 = _1243.xy;\n        vec2 _1300 = _1243.zw;\n        vec2 _1304 = floor(((uv - _1297) / _1300) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1304;\n        vec2 _1311 = _1297 + (_1304 * _1300);\n        lo = _1311;\n        hi = _1311 + _1248.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1255 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1255 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1255 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1255 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1255 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1255 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1255 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1255 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1459 = (_1255 & 256) != 0;\n    if (_1459)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1255 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1483 = (_1255 & 1024) != 0;\n    if (_1483)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1495 = (_1255 & 2048) != 0;\n    if (_1495)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1507 = (_1255 & 4096) != 0;\n    if (_1507)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1255 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1255 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1255 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1255 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1586 = (_1255 & 131072) != 0;\n    if (_1586)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1255 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1615 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1495)\n        {\n            float _1629 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1634 = (lo + hi) * 0.5;\n            p = _1634 + ((p - _1634) * vec2(1.0 / _1629, _1629));\n        }\n        if (_1586)\n        {\n            float _1654;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1654 = 1.0 - _1615.y;\n            }\n            else\n            {\n                _1654 = _1615.y;\n            }\n            float _1664 = clamp(_1654, 0.0, 1.0);\n            vec2 _4569 = p;\n            _4569.x = _4569.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1664) * _1664) * fa_fx_upp.x);\n            p = _4569;\n        }\n        if (_1483)\n        {\n            vec2 _1698 = (p - lo) / fa_fx_upp;\n            float _1703 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1707 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_1698.y * _1703) + _1707), fa_fx_wave.y * sin((_1698.x * _1703) + _1707)) * fa_fx_upp);\n        }\n        if (_1459)\n        {\n            float _1752 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_1752, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_1752 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4578 = p;\n                _4578.x = _4578.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4578;\n            }\n        }\n        if (_1507)\n        {\n            vec2 _1801 = (p - lo) / fa_fx_upp;\n            vec2 _1807 = (hi - lo) / fa_fx_upp;\n            vec2 _1826 = lo + ((floor((floor(_1801 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1829 = _1801.x;\n            bool _1830 = _1829 >= 0.0;\n            bool _1836;\n            if (_1830)\n            {\n                _1836 = _1801.y >= 0.0;\n            }\n            else\n            {\n                _1836 = _1830;\n            }\n            bool _1844;\n            if (_1836)\n            {\n                _1844 = _1829 <= _1807.x;\n            }\n            else\n            {\n                _1844 = _1836;\n            }\n            bool _1852;\n            if (_1844)\n            {\n                _1852 = _1801.y <= _1807.y;\n            }\n            else\n            {\n                _1852 = _1844;\n            }\n            vec2 _1854;\n            if (_1852)\n            {\n                vec2 _1860 = fa_fx_upp * 0.5;\n                _1854 = clamp(_1826, lo + _1860, hi - _1860);\n            }\n            else\n            {\n                _1854 = _1826;\n            }\n            p = _1854;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _690 = fa_linear_to_srgb(param);\n        c = _690;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _698 = fa_srgb_to_linear(param_1);\n            c = _698;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1876 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _1876.x);\n    }\n    vec3 param = _1876.xyz;\n    float param_1 = xform.y;\n    vec3 _1890 = fa_tex_fix(param, param_1);\n    return vec4(_1890, _1876.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1902 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1908 = _1902.x;\n    bool _1910 = p.x >= (fa_fx_lo.x - _1908);\n    bool _1921;\n    if (_1910)\n    {\n        _1921 = p.y >= (fa_fx_lo.y - _1902.y);\n    }\n    else\n    {\n        _1921 = _1910;\n    }\n    bool _1932;\n    if (_1921)\n    {\n        _1932 = p.x <= (fa_fx_hi.x + _1908);\n    }\n    else\n    {\n        _1932 = _1921;\n    }\n    bool _1943;\n    if (_1932)\n    {\n        _1943 = p.y <= (fa_fx_hi.y + _1902.y);\n    }\n    else\n    {\n        _1943 = _1932;\n    }\n    return _1943;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _735 = fa_srgb_to_linear(param);\n        c = _735;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _1957;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _1963 = fa_linear_to_srgb(param);\n            _1957 = _1963;\n        }\n        else\n        {\n            _1957 = c;\n        }\n        vec3 res = c;\n        int _1976 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _1976; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2000 = fa_fx_texel(param_2);\n            vec3 param_3 = _2000.xyz;\n            vec3 _2015 = scene_rgb(param_3);\n            res = mix(res, _2015, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1957, fa_fx_texel(param_1).xyz))) * _2000.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4594 = t;\n        _4594.w = 0.0;\n        t = _4594;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2085 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2089 = fa_fx_p - _2085;\n        vec2 param_2 = _2089;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2095 = fa_fx_p + _2085;\n        vec2 param_3 = _2095;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2089;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4596 = tr;\n            _4596.w = 0.0;\n            tr = _4596;\n        }\n        vec2 param_5 = _2095;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4598 = tb;\n            _4598.w = 0.0;\n            tb = _4598;\n        }\n        float _2124 = max(t.w, max(tr.w, tb.w));\n        vec3 _2145;\n        if (_2124 > 9.9999997473787516355514526367188e-06)\n        {\n            _2145 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2124);\n        }\n        else\n        {\n            _2145 = t.xyz;\n        }\n        t = vec4(_2145, _2124);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2168 = fa_fx_recolor(param_6);\n        vec4 _4609 = t;\n        _4609.x = _2168.x;\n        _4609.y = _2168.y;\n        _4609.z = _2168.z;\n        t = _4609;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _709 = texture(tex_smp, p);\n    vec3 param = _709.xyz;\n    float param_1 = xform.y;\n    vec3 _719 = fa_tex_fix(param, param_1);\n    return vec4(_719, _709.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2180;\n    if (fa_fx_v > 0.5)\n    {\n        _2180 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2180 = tex_color(param);\n    }\n    return _2180;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3003 = (world_xy * quad_fs_params[100].xy) + quad_fs_params[100].zw;\n    vec4 _3010 = textureLod(fx_gi_tex_light_smp, _3003, 0.0);\n    float _3013 = _3003.x;\n    bool _3014 = _3013 >= 0.0;\n    bool _3020;\n    if (_3014)\n    {\n        _3020 = _3003.y >= 0.0;\n    }\n    else\n    {\n        _3020 = _3014;\n    }\n    bool _3026;\n    if (_3020)\n    {\n        _3026 = _3013 <= 1.0;\n    }\n    else\n    {\n        _3026 = _3020;\n    }\n    bool _3032;\n    if (_3026)\n    {\n        _3032 = _3003.y <= 1.0;\n    }\n    else\n    {\n        _3032 = _3026;\n    }\n    bool _3039;\n    if (_3032)\n    {\n        _3039 = _3010.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3039 = _3032;\n    }\n    vec3 _3040;\n    if (_3039)\n    {\n        _3040 = (_3010.xyz / vec3(_3010.w)) * quad_fs_params[101].x;\n    }\n    else\n    {\n        _3040 = vec3(0.0);\n    }\n    return _3040;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _200 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_200.x * 255.0) + 0.5) * 256.0) + floor((_200.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _302 = floor(tt);\n    float _312 = _302 - (1024.0 * floor(_302 * 0.0009765625));\n    float _315 = _312 + 1.0;\n    float i1 = _315;\n    if (_315 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _312;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _302);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _352 = length(d);\n    float result = 1.0;\n    if (_352 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _363 = atan(d.y, d.x);\n        float a = _363;\n        float _366;\n        if (_363 < 0.0)\n        {\n            _366 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _366 = a;\n        }\n        a = _366;\n        float _376 = _366 * 162.9746551513671875;\n        float _385 = min((size * 10.0) / _352, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _411 = floor(_376 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _385));\n            float param = v;\n            float param_1 = _411 - (1024.0 * floor(_411 * 0.0009765625));\n            float _425 = shadow_texel(param, param_1) * radius;\n            if (_425 < _352)\n            {\n                sum += _425;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _457 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _352)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _475 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _481 = 1.0 - (0.800000011920928955078125 * abs(_475));\n                float param_2 = v;\n                float param_3 = _376 + (_475 * _457);\n                float param_4 = _352;\n                float param_5 = radius;\n                acc += (_481 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _481;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _224 = length(d);\n    if (_224 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _237 = atan(d.y, d.x);\n    float a = _237;\n    float _240;\n    if (_237 < 0.0)\n    {\n        _240 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _240 = a;\n    }\n    a = _240;\n    float _252 = _240 * 162.9746551513671875;\n    float _257 = min(floor(_252), 1023.0);\n    float _264 = _257 + 1.0;\n    float i1 = _264;\n    if (_264 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _257;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _224) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _224) + 0.5, 0.0, 1.0), _252 - _257);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _562 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _566 = _562.x + 0.5;\n    vec2 c = vec2(_566, 0.5 - _562.y);\n    bool _574 = _566 >= 0.0;\n    bool _580;\n    if (_574)\n    {\n        _580 = c.x <= 1.0;\n    }\n    else\n    {\n        _580 = _574;\n    }\n    bool _586;\n    if (_580)\n    {\n        _586 = c.y >= 0.0;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y <= 1.0;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    vec2 _594 = c;\n    vec2 _599 = clamp(_594, vec2(0.001953125), vec2(0.998046875));\n    c = _599;\n    return vec3(cell.x + (_599.x * cell.w), cell.y + (_599.y * cell.z), float(_592));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 64].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 64];\n    vec4 param_1 = quad_fs_params[i * 1 + 80];\n    vec2 param_2 = d;\n    vec3 _2977 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _2977.xy, 0.0);\n    return cookie_value(param_3) * _2977.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3062 = quad_fs_params[0].y > 0.5;\n    if (_3062)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3098 = fa_tex_fix(param, param_1);\n        vec3 _3101 = (_3098 * 2.0) - vec3(1.0);\n        float _3108 = cos(params.y);\n        float _3110 = sin(params.y);\n        n = normalize(vec3((vec2(_3108, _3110) * _3101.x) + ((vec2(-_3110, _3108) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3101.y), max(_3101.z, 0.0500000007450580596923828125)));\n    }\n    bool _3143 = !_3062;\n    bool _3149;\n    if (_3143)\n    {\n        _3149 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3149 = _3143;\n    }\n    vec3 _3152;\n    if (_3149)\n    {\n        _3152 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3152 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3152;\n    if (quad_fs_params[101].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3177;\n    if (_3149)\n    {\n        _3177 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3177 = _3149;\n    }\n    if (_3177)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3303;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3214;\n        if (!_3149)\n        {\n            _3214 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3214 = _3149;\n        }\n        if (_3214)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3240 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3240) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3259 = vec3(_3240, quad_fs_params[i * 1 + 5].z);\n            l = _3259 / vec3(max(length(_3259), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3240;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3240;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3062)\n        {\n            _3303 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3303 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3303));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3562 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3566 = uv * _3562;\n    float _3572 = _3562.x;\n    float _3574 = _3562.y;\n    float _3576 = clamp(shape_rs.x, 0.0, min(_3572, _3574));\n    vec2 _3587 = (abs(_3566) - _3562) + vec2(_3576);\n    float d = (length(max(_3587, vec2(0.0))) + min(max(_3587.x, _3587.y), 0.0)) - _3576;\n    float ax = params.y;\n    bool _3608 = params.y > 15.0;\n    if (_3608)\n    {\n        ax -= 20.0;\n    }\n    float _3619;\n    if (ax <= (-1.5))\n    {\n        _3619 = (-2.0) - ax;\n    }\n    else\n    {\n        _3619 = 0.0;\n    }\n    if (_3619 > 0.0)\n    {\n        float _3633 = _3619 * 0.5;\n        d = abs(d + _3633) - _3633;\n    }\n    float _3641 = fwidth(d);\n    float _3642 = max(_3641, 9.9999997473787516355514526367188e-05);\n    float _3652 = clamp(0.5 - (d / max(shape_rs.y, _3642)), 0.0, 1.0);\n    float _3657;\n    if (shape_rs.y > _3642)\n    {\n        _3657 = (_3652 * _3652) * (3.0 - (2.0 * _3652));\n    }\n    else\n    {\n        _3657 = _3652;\n    }\n    vec4 c = color;\n    bool _3677 = (_3619 <= 0.0) && (ax > (-0.5));\n    if (_3677)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3691 = cos(ax);\n            float _3693 = sin(ax);\n            g = ((dot(_3566, vec2(_3691, _3693)) / max((abs(_3691) * _3572) + (abs(_3693) * _3574), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3608)\n        {\n            vec4 _3736 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3736;\n            vec3 param = _3736.xyz;\n            float param_1 = xform.y;\n            vec3 _3743 = fa_tex_fix(param, param_1);\n            vec4 _4674 = c;\n            _4674.x = _3743.x;\n            _4674.y = _3743.y;\n            _4674.z = _3743.z;\n            c = _4674;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3755 = scene_rgb(param_2);\n            vec4 _3780 = mix(vec4(color.xyz * color.w, color.w), vec4(_3755 * color2.w, color2.w), vec4(g));\n            float _3782 = _3780.w;\n            vec3 _3784;\n            if (_3782 > 9.9999997473787516355514526367188e-06)\n            {\n                _3784 = _3780.xyz / vec3(_3782);\n            }\n            else\n            {\n                _3784 = color.xyz;\n            }\n            c = vec4(_3784, _3782);\n        }\n    }\n    vec4 _4683 = c;\n    _4683.w = _4683.w * _3657;\n    c = _4683;\n    if (_3677 || (shape_rs.y > 0.0))\n    {\n        float _3825 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3834 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3834 + vec3(_3825 * 0.0039215688593685626983642578125);\n            vec3 _3840 = fa_srgb_to_linear(param_4);\n            vec4 _4686 = c;\n            _4686.x = _3840.x;\n            _4686.y = _3840.y;\n            _4686.z = _3840.z;\n            c = _4686;\n        }\n        else\n        {\n            vec4 _3850 = c;\n            vec3 _3853 = _3850.xyz + vec3(_3825 * 0.0039215688593685626983642578125);\n            vec4 _4693 = _3850;\n            _4693.x = _3853.x;\n            _4693.y = _3853.y;\n            _4693.z = _3853.z;\n            c = _4693;\n        }\n        vec4 _4698 = c;\n        _4698.w = clamp(_4698.w + ((_3825 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4698.w)), 0.0, 1.0);\n        c = _4698;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3340 = vec2(quad_fs_params[63].x, 0.0);\n    vec4 _3344 = textureGrad(tex_smp, fa_fx_p - _3340, fa_fx_ddx, fa_fx_ddy);\n    float _3345 = _3344.w;\n    vec4 _3357 = textureGrad(tex_smp, fa_fx_p + _3340, fa_fx_ddx, fa_fx_ddy);\n    float _3358 = _3357.w;\n    vec2 _3366 = vec2(0.0, quad_fs_params[63].y);\n    vec4 _3370 = textureGrad(tex_smp, fa_fx_p - _3366, fa_fx_ddx, fa_fx_ddy);\n    float _3371 = _3370.w;\n    vec4 _3383 = textureGrad(tex_smp, fa_fx_p + _3366, fa_fx_ddx, fa_fx_ddy);\n    float _3384 = _3383.w;\n    float _3399 = _3345 - _3358;\n    float _3402 = _3384 - _3371;\n    float _3412 = cos(params.y);\n    float _3414 = sin(params.y);\n    vec2 _3440 = ((vec2(_3412, _3414) * _3399) + ((vec2(-_3414, _3412) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3402)) / vec2(max(length(vec2(_3399, _3402)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3486 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3489 = length(_3486);\n            att = pow(clamp(1.0 - (_3489 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3486 / vec2(max(_3489, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3486;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3486;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3440, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[62].xyz) * (a0 * (1.0 - min(min(_3345, _3358), min(_3371, _3384))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _759 = gl_FragCoord.xy * quad_fs_params[59].xy;\n    float _763 = _759.y;\n    return vec2(_759.x, mix(_763, 1.0 - _763, quad_fs_params[59].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _801 = base_mode < 0.5;\n    bool _812;\n    if (!_801)\n    {\n        _812 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _812 = _801;\n    }\n    float _813;\n    if (_812)\n    {\n        _813 = shape_half.x;\n    }\n    else\n    {\n        _813 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _813);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec4 _832 = texture(mask_mask_smp, vec2(0.0500000007450580596923828125));\n    s.color.x = _832.x;\n    s.color.y = _832.y;\n    s.color.z = _832.z;\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _865 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _870;\n    if (fa_fx_glyph)\n    {\n        _870 = _865.x;\n    }\n    else\n    {\n        _870 = _865.w;\n    }\n    bool _883 = p.x >= lo.x;\n    bool _891;\n    if (_883)\n    {\n        _891 = p.y >= lo.y;\n    }\n    else\n    {\n        _891 = _883;\n    }\n    bool _899;\n    if (_891)\n    {\n        _899 = p.x <= hi.x;\n    }\n    else\n    {\n        _899 = _891;\n    }\n    bool _907;\n    if (_899)\n    {\n        _907 = p.y <= hi.y;\n    }\n    else\n    {\n        _907 = _899;\n    }\n    return _907 ? _870 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1132 = floor(p);\n    vec2 _1135 = fract(p);\n    vec2 _1144 = (_1135 * _1135) * (vec2(3.0) - (_1135 * 2.0));\n    vec2 param = _1132;\n    vec2 param_1 = _1132 + vec2(1.0, 0.0);\n    float _1155 = _1144.x;\n    vec2 param_2 = _1132 + vec2(0.0, 1.0);\n    vec2 param_3 = _1132 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1155), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1155), _1144.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _916 = float((i % 3) - 1);\n    vec2 d = vec2(_916, float((i / 3) - 1));\n    bool _924 = _916 != 0.0;\n    bool _930;\n    if (_924)\n    {\n        _930 = d.y != 0.0;\n    }\n    else\n    {\n        _930 = _924;\n    }\n    if (_930 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _960;\n    float _1012;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _960 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _960 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _960;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _960) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1010 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1012 = min(m, _1010);\n            }\n            else\n            {\n                _1012 = max(m, _1010);\n            }\n            m = _1012;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1033 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1049 = (radius * float(k)) / _1033;\n        float _1056 = 1.0 - (float(k - 1) / _1033);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1049) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1056 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1033 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2204 = fa_fx_p - fa_fx_lo;\n    vec2 _2209 = _2204 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2213 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2214 = fa_fx_lo - _2213;\n    vec2 _2219 = fa_fx_hi + _2213;\n    bool _2225 = fa_fx_p.x >= _2214.x;\n    bool _2233;\n    if (_2225)\n    {\n        _2233 = fa_fx_p.y >= _2214.y;\n    }\n    else\n    {\n        _2233 = _2225;\n    }\n    bool _2241;\n    if (_2233)\n    {\n        _2241 = fa_fx_p.x <= _2219.x;\n    }\n    else\n    {\n        _2241 = _2233;\n    }\n    bool _2249;\n    if (_2241)\n    {\n        _2249 = fa_fx_p.y <= _2219.y;\n    }\n    else\n    {\n        _2249 = _2241;\n    }\n    bool inside = _2249;\n    bool _2251 = !_2249;\n    bool _2257;\n    if (_2251)\n    {\n        _2257 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2257 = _2251;\n    }\n    if (_2257)\n    {\n        vec2 _2264 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2264;\n        bool _2269 = fa_fx_in(param);\n        bool _2278;\n        if (!_2269)\n        {\n            vec2 param_1 = fa_fx_p + _2264;\n            _2278 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2278 = _2269;\n        }\n        inside = _2278;\n    }\n    float _2281;\n    if (inside)\n    {\n        _2281 = c.w;\n    }\n    else\n    {\n        _2281 = 0.0;\n    }\n    float alpha = _2281;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2214;\n    vec2 param_4 = _2219;\n    float _2298 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2204) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2341 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2348 = smoothstep(_2341, _2341 + 0.0199999995529651641845703125, n);\n        float _2352 = _2341 + fa_fx_dis_b.x;\n        alpha *= _2348;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2372 = scene_rgb(param_6);\n        rgb = mix(rgb, _2372, vec3(((1.0 - smoothstep(_2352, _2352 + 0.0199999995529651641845703125, n)) * _2348) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2411 = ((dot(_2209 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2422 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2428 = smoothstep(_2422, _2422 + 0.0199999995529651641845703125, _2411);\n        float _2432 = _2422 + fa_fx_burn_c.x;\n        alpha *= _2428;\n        vec3 _2471 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2475 = scene_rgb(param_7);\n        vec3 _2478 = mix(_2471, _2475, vec3((((1.0 - smoothstep(_2432, _2432 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2411)) * _2428) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2478;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2483 = scene_rgb(param_8);\n        rgb = mix(_2478, _2483, vec3(((1.0 - smoothstep(_2432, _2432 + 0.0199999995529651641845703125, _2411)) * _2428) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2504 = cos(fa_fx_grad_b.w);\n            float _2507 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2209 - vec2(0.5), vec2(_2504, _2507)) / ((abs(_2504) + abs(_2507)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2535 = scene_rgb(param_9);\n            rgb = mix(rgb, _2535, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2570 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2586 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2586 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2570))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2570), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2214;\n            vec2 param_14 = _2219;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2645 = scene_rgb(param_19);\n            rgb = mix(rgb, _2645, vec3((_2298 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _2664 = scene_rgb(param_20);\n            rgb = mix(rgb, _2664, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2697 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _2702 = 0.5 * _2697;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _2720 = scene_rgb(param_21);\n            rgb = mix(rgb, _2720, vec3((1.0 - smoothstep(0.0, _2702, abs(((dot(_2209 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2697, 1.0 + _2702, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _2736 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2754 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _2758 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _2758;\n            vec2 param_23 = _2214;\n            vec2 param_24 = _2219;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2754; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _2758 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2214;\n                vec2 param_29 = _2219;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2810 = ((s / (2.0 + float(_2754))) * fa_fx_shad_a.w) * _2736;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _2814 = scene_rgb(param_30);\n            acc = vec4(_2814 * _2810, _2810);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2214;\n            vec2 param_33 = _2219;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _2850 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2736;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _2854 = scene_rgb(param_37);\n            acc = vec4(_2854 * _2850, _2850) + (acc * (1.0 - _2850));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2214;\n            vec2 param_40 = _2219;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _2899 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2298)) * fa_fx_outl_a.w) * _2736;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _2903 = scene_rgb(param_45);\n            acc = vec4(_2903 * _2899, _2899) + (acc * (1.0 - _2899));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _2928 = acc;\n    vec4 _2932 = vec4(rgb * alpha, alpha) + (_2928 * (1.0 - alpha));\n    acc = _2932;\n    vec3 _2936;\n    if (_2932.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2936 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _2936 = rgb;\n    }\n    return vec4(_2936, acc.w);\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3879 = fa_fx_v > 0.5;\n    if (_3879)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3891 = params.x > 31.5;\n    if (_3891)\n    {\n        mode -= 32.0;\n    }\n    float _3899 = mode;\n    bool _3901 = _3899 > 15.5;\n    if (_3901)\n    {\n        mode -= 16.0;\n    }\n    float _3909 = mode;\n    bool _3911 = _3909 > 7.5;\n    if (_3911)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3901)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3901)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _3969 = fa_fx_color();\n                vec4 _3971 = _3969 * color;\n                vec4 param_4 = _3971;\n                float param_5 = mode;\n                float _3978 = _3971.w;\n                frag_color = vec4(lit_color(param_4, param_5), _3978);\n                if (quad_fs_params[62].w > 0.5)\n                {\n                    float param_6 = _3978;\n                    float param_7 = mode;\n                    vec4 _3994 = frag_color;\n                    vec3 _3996 = _3994.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _3996.x;\n                    frag_color.y = _3996.y;\n                    frag_color.z = _3996.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_3879)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4018 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4022 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4022 * _4018.xyz, color.w * _4018.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4054 = length(uv);\n                    float _4057 = fwidth(_4054);\n                    float _4058 = max(_4057, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4054) / _4058) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4054) / _4058) + 0.5, 0.0, 1.0) * clamp(((_4054 - params.y) / _4058) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4098 = clamp(1.0 - _4054, 0.0, 1.0);\n                            cov = (_4098 * _4098) * (3.0 - (2.0 * _4098));\n                        }\n                    }\n                    vec3 _4107;\n                    if (_3901)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4107 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4107 = color.xyz;\n                    }\n                    frag_color = vec4(_4107, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[60].w > 0.5)\n    {\n        vec3 e = quad_fs_params[60].xyz;\n        if (quad_fs_params[60].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[61].xy) + quad_fs_params[61].zw, fa_fx_ddx * quad_fs_params[61].xy, fa_fx_ddy * quad_fs_params[61].xy).xyz;\n            float param_12 = quad_fs_params[60].w - 2.0;\n            vec3 _4171 = fa_tex_fix(param_11, param_12);\n            e *= _4171;\n        }\n        vec4 _4175 = frag_color;\n        vec3 _4177 = _4175.xyz + e;\n        frag_color.x = _4177.x;\n        frag_color.y = _4177.y;\n        frag_color.z = _4177.z;\n    }\n    float param_13 = mode;\n    QuadInput _4187 = fa_quad_input(param_13);\n    vec4 _4512 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(fa_fx_p, _4187.color, _4187.world_pos, _4187.screen_uv, _4187.time, _4187.mode, _4187.custom, _4187.life);\n    QuadSurface param_15 = QuadSurface(_4512);\n    fragment(param_14, param_15);\n    _4512 = param_15.color;\n    frag_color = param_15.color;\n    if (_3879)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3891)\n    {\n        vec4 _4212 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4217 = scene_rgb(param_17);\n        vec3 _4221 = mix(_4212.xyz, _4217, vec3(color2.w));\n        frag_color.x = _4221.x;\n        frag_color.y = _4221.y;\n        frag_color.z = _4221.z;\n    }\n    if (_3911)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4244 = quad_fs_params[53].w > 0.0;\n    bool _4252;\n    if (!_4244)\n    {\n        _4252 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4252 = _4244;\n    }\n    if (_4252)\n    {\n        vec3 _4266 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4272 = dot(_4266, quad_fs_params[55].xyz);\n        bool _4276 = quad_fs_params[55].w > 0.5;\n        float _4277;\n        if (_4276)\n        {\n            _4277 = _4272;\n        }\n        else\n        {\n            _4277 = length(_4266);\n        }\n        float _4289 = _4277 - quad_fs_params[54].x;\n        if (_4289 > 0.0)\n        {\n            float _4298 = quad_fs_params[53].w * _4289;\n            float tau = _4298 * _4298;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4314;\n                if (_4276)\n                {\n                    _4314 = world_xy.y - (quad_fs_params[55].y * _4272);\n                }\n                else\n                {\n                    _4314 = quad_fs_params[56].y;\n                }\n                float _4335 = mix(_4314, world_xy.y, clamp(quad_fs_params[54].x / _4277, 0.0, 1.0));\n                float _4339 = world_xy.y - _4335;\n                float _4344 = _4335 - quad_fs_params[54].z;\n                float _4349 = world_xy.y - quad_fs_params[54].z;\n                bool _4352 = _4344 <= 0.0;\n                bool _4353 = !_4352;\n                bool _4359;\n                if (_4353)\n                {\n                    _4359 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4359 = _4352;\n                }\n                float _4360;\n                if (_4359)\n                {\n                    _4360 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4360 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4344, 80.0));\n                }\n                bool _4387;\n                if (_4353)\n                {\n                    _4387 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4387 = _4352;\n                }\n                float _4388;\n                if (_4387)\n                {\n                    _4388 = quad_fs_params[54].y * _4344;\n                }\n                else\n                {\n                    _4388 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4344, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4413 = _4349 <= 0.0;\n                bool _4420;\n                if (!_4413)\n                {\n                    _4420 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4420 = _4413;\n                }\n                float _4421;\n                if (_4420)\n                {\n                    _4421 = quad_fs_params[54].y * _4349;\n                }\n                else\n                {\n                    _4421 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4349, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4448;\n                if (abs(_4339) < 0.001000000047497451305389404296875)\n                {\n                    _4448 = _4360;\n                }\n                else\n                {\n                    _4448 = (_4421 - _4388) / _4339;\n                }\n                tau += (_4289 * max(_4448, 0.0));\n            }\n            vec4 _4471 = frag_color;\n            vec3 _4479 = mix(_4471.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4479.x;\n            frag_color.y = _4479.y;\n            frag_color.z = _4479.z;\n        }\n    }\n}\n\n",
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
              "slot": 4,
              "stage": "fragment",
              "name": "mask",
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
            "slot": 3,
            "stage": "fragment",
            "name": "mask_smp",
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
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 4,
            "sampler_slot": 3,
            "glsl_name": "mask_mask_smp"
          }
        ]
      }
    },
    "quad_plain": {
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[102];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _138 = gl_FragCoord.xy * quad_fs_params[59].xy;\n    float _144 = _138.y;\n    return vec2(_138.x, mix(_144, 1.0 - _144, quad_fs_params[59].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _188 = base_mode < 0.5;\n    bool _199;\n    if (!_188)\n    {\n        _199 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _199 = _188;\n    }\n    float _200;\n    if (_199)\n    {\n        _200 = shape_half.x;\n    }\n    else\n    {\n        _200 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _200);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec4 _225 = texture(mask_mask_smp, vec2(0.0500000007450580596923828125));\n    s.color.x = _225.x;\n    s.color.y = _225.y;\n    s.color.z = _225.z;\n}\n\nvoid main()\n{\n    vec4 _240 = texture(tex_smp, uv);\n    vec3 param = _240.xyz;\n    float param_1 = xform.y;\n    vec3 _251 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_251, _240.w) * color;\n    float param_2 = 0.0;\n    vec4 _307 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_307);\n    fragment(param_3, param_4);\n    _307 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
          },
          {
            "texture": {
              "slot": 4,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 3,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 4,
            "sampler_slot": 3,
            "glsl_name": "mask_mask_smp"
          }
        ]
      },
      "vsFrom": "quad"
    }
  }
}
