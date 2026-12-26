{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "c8d60cb5233cd0487d56a253beca4d2ad84c424def6f0439648174dd2c607952",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nuniform vec4 vs_params[8];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _171 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _176 = _171;\n        _176.x = _82.x;\n        _176.y = _82.y;\n        _176.z = _82.z;\n        _171 = _176;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _171;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[103];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1097 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1107 = _1097 + vec3(dot(_1097, _1097.yzx + vec3(33.3300018310546875)));\n    return fract((_1107.x + _1107.y) * _1107.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1192 = int(fa_fx_v + 0.5);\n    int t = _1192;\n    int param = _1192;\n    vec4 _1196 = fa_fx_texel(param);\n    vec4 h0 = _1196;\n    fa_fx_glyph = _1196.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1223 = t;\n        int _1224 = _1223 + int(h0.x - 0.5);\n        t = _1224;\n        int param_2 = _1224;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1232 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1237 = fa_fx_texel(param_4);\n    t += 3;\n    int _1244 = int(h0.x + 0.5);\n    fa_fx_mask = _1244;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1237.xy;\n    vec2 cell = gcell;\n    vec2 _1259;\n    if (fa_fx_glyph)\n    {\n        _1259 = gframe.xy;\n    }\n    else\n    {\n        _1259 = _1232.xy;\n    }\n    vec2 lo = _1259;\n    vec2 _1270;\n    if (fa_fx_glyph)\n    {\n        _1270 = gframe.zw;\n    }\n    else\n    {\n        _1270 = _1232.zw;\n    }\n    vec2 hi = _1270;\n    if (h0.y > 0.5)\n    {\n        vec2 _1286 = _1232.xy;\n        vec2 _1289 = _1232.zw;\n        vec2 _1293 = floor(((uv - _1286) / _1289) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1293;\n        vec2 _1300 = _1286 + (_1293 * _1289);\n        lo = _1300;\n        hi = _1300 + _1237.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1244 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1244 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1244 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1244 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1244 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1244 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1244 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1244 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1448 = (_1244 & 256) != 0;\n    if (_1448)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1244 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1472 = (_1244 & 1024) != 0;\n    if (_1472)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1484 = (_1244 & 2048) != 0;\n    if (_1484)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1496 = (_1244 & 4096) != 0;\n    if (_1496)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1244 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1244 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1244 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1244 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1575 = (_1244 & 131072) != 0;\n    if (_1575)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1244 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1604 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1484)\n        {\n            float _1618 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1623 = (lo + hi) * 0.5;\n            p = _1623 + ((p - _1623) * vec2(1.0 / _1618, _1618));\n        }\n        if (_1575)\n        {\n            float _1643;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1643 = 1.0 - _1604.y;\n            }\n            else\n            {\n                _1643 = _1604.y;\n            }\n            float _1653 = clamp(_1643, 0.0, 1.0);\n            vec2 _4563 = p;\n            _4563.x = _4563.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1653) * _1653) * fa_fx_upp.x);\n            p = _4563;\n        }\n        if (_1472)\n        {\n            vec2 _1687 = (p - lo) / fa_fx_upp;\n            float _1692 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1696 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_1687.y * _1692) + _1696), fa_fx_wave.y * sin((_1687.x * _1692) + _1696)) * fa_fx_upp);\n        }\n        if (_1448)\n        {\n            float _1741 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_1741, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_1741 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4572 = p;\n                _4572.x = _4572.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4572;\n            }\n        }\n        if (_1496)\n        {\n            vec2 _1790 = (p - lo) / fa_fx_upp;\n            vec2 _1796 = (hi - lo) / fa_fx_upp;\n            vec2 _1815 = lo + ((floor((floor(_1790 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1818 = _1790.x;\n            bool _1819 = _1818 >= 0.0;\n            bool _1825;\n            if (_1819)\n            {\n                _1825 = _1790.y >= 0.0;\n            }\n            else\n            {\n                _1825 = _1819;\n            }\n            bool _1833;\n            if (_1825)\n            {\n                _1833 = _1818 <= _1796.x;\n            }\n            else\n            {\n                _1833 = _1825;\n            }\n            bool _1841;\n            if (_1833)\n            {\n                _1841 = _1790.y <= _1796.y;\n            }\n            else\n            {\n                _1841 = _1833;\n            }\n            vec2 _1843;\n            if (_1841)\n            {\n                vec2 _1849 = fa_fx_upp * 0.5;\n                _1843 = clamp(_1815, lo + _1849, hi - _1849);\n            }\n            else\n            {\n                _1843 = _1815;\n            }\n            p = _1843;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _690 = fa_linear_to_srgb(param);\n        c = _690;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _698 = fa_srgb_to_linear(param_1);\n            c = _698;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1865 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _1865.x);\n    }\n    vec3 param = _1865.xyz;\n    float param_1 = xform.y;\n    vec3 _1879 = fa_tex_fix(param, param_1);\n    return vec4(_1879, _1865.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1891 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1897 = _1891.x;\n    bool _1899 = p.x >= (fa_fx_lo.x - _1897);\n    bool _1910;\n    if (_1899)\n    {\n        _1910 = p.y >= (fa_fx_lo.y - _1891.y);\n    }\n    else\n    {\n        _1910 = _1899;\n    }\n    bool _1921;\n    if (_1910)\n    {\n        _1921 = p.x <= (fa_fx_hi.x + _1897);\n    }\n    else\n    {\n        _1921 = _1910;\n    }\n    bool _1932;\n    if (_1921)\n    {\n        _1932 = p.y <= (fa_fx_hi.y + _1891.y);\n    }\n    else\n    {\n        _1932 = _1921;\n    }\n    return _1932;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _735 = fa_srgb_to_linear(param);\n        c = _735;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _1946;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _1952 = fa_linear_to_srgb(param);\n            _1946 = _1952;\n        }\n        else\n        {\n            _1946 = c;\n        }\n        vec3 res = c;\n        int _1965 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _1965; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _1989 = fa_fx_texel(param_2);\n            vec3 param_3 = _1989.xyz;\n            vec3 _2004 = scene_rgb(param_3);\n            res = mix(res, _2004, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1946, fa_fx_texel(param_1).xyz))) * _1989.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4588 = t;\n        _4588.w = 0.0;\n        t = _4588;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2074 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2078 = fa_fx_p - _2074;\n        vec2 param_2 = _2078;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2084 = fa_fx_p + _2074;\n        vec2 param_3 = _2084;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2078;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4590 = tr;\n            _4590.w = 0.0;\n            tr = _4590;\n        }\n        vec2 param_5 = _2084;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4592 = tb;\n            _4592.w = 0.0;\n            tb = _4592;\n        }\n        float _2113 = max(t.w, max(tr.w, tb.w));\n        vec3 _2134;\n        if (_2113 > 9.9999997473787516355514526367188e-06)\n        {\n            _2134 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2113);\n        }\n        else\n        {\n            _2134 = t.xyz;\n        }\n        t = vec4(_2134, _2113);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2157 = fa_fx_recolor(param_6);\n        vec4 _4603 = t;\n        _4603.x = _2157.x;\n        _4603.y = _2157.y;\n        _4603.z = _2157.z;\n        t = _4603;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _709 = texture(tex_smp, p);\n    vec3 param = _709.xyz;\n    float param_1 = xform.y;\n    vec3 _719 = fa_tex_fix(param, param_1);\n    return vec4(_719, _709.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2169;\n    if (fa_fx_v > 0.5)\n    {\n        _2169 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2169 = tex_color(param);\n    }\n    return _2169;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _2993 = (world_xy * quad_fs_params[101].xy) + quad_fs_params[101].zw;\n    vec4 _3000 = textureLod(fx_gi_tex_light_smp, _2993, 0.0);\n    float _3003 = _2993.x;\n    bool _3004 = _3003 >= 0.0;\n    bool _3010;\n    if (_3004)\n    {\n        _3010 = _2993.y >= 0.0;\n    }\n    else\n    {\n        _3010 = _3004;\n    }\n    bool _3016;\n    if (_3010)\n    {\n        _3016 = _3003 <= 1.0;\n    }\n    else\n    {\n        _3016 = _3010;\n    }\n    bool _3022;\n    if (_3016)\n    {\n        _3022 = _2993.y <= 1.0;\n    }\n    else\n    {\n        _3022 = _3016;\n    }\n    bool _3029;\n    if (_3022)\n    {\n        _3029 = _3000.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3029 = _3022;\n    }\n    vec3 _3030;\n    if (_3029)\n    {\n        _3030 = (_3000.xyz / vec3(_3000.w)) * quad_fs_params[102].x;\n    }\n    else\n    {\n        _3030 = vec3(0.0);\n    }\n    return _3030;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _200 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_200.x * 255.0) + 0.5) * 256.0) + floor((_200.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _302 = floor(tt);\n    float _312 = _302 - (1024.0 * floor(_302 * 0.0009765625));\n    float _315 = _312 + 1.0;\n    float i1 = _315;\n    if (_315 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _312;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _302);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _352 = length(d);\n    float result = 1.0;\n    if (_352 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _363 = atan(d.y, d.x);\n        float a = _363;\n        float _366;\n        if (_363 < 0.0)\n        {\n            _366 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _366 = a;\n        }\n        a = _366;\n        float _376 = _366 * 162.9746551513671875;\n        float _385 = min((size * 10.0) / _352, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _411 = floor(_376 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _385));\n            float param = v;\n            float param_1 = _411 - (1024.0 * floor(_411 * 0.0009765625));\n            float _425 = shadow_texel(param, param_1) * radius;\n            if (_425 < _352)\n            {\n                sum += _425;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _457 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _352)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _475 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _481 = 1.0 - (0.800000011920928955078125 * abs(_475));\n                float param_2 = v;\n                float param_3 = _376 + (_475 * _457);\n                float param_4 = _352;\n                float param_5 = radius;\n                acc += (_481 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _481;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _224 = length(d);\n    if (_224 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _237 = atan(d.y, d.x);\n    float a = _237;\n    float _240;\n    if (_237 < 0.0)\n    {\n        _240 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _240 = a;\n    }\n    a = _240;\n    float _252 = _240 * 162.9746551513671875;\n    float _257 = min(floor(_252), 1023.0);\n    float _264 = _257 + 1.0;\n    float i1 = _264;\n    if (_264 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _257;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _224) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _224) + 0.5, 0.0, 1.0), _252 - _257);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _562 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _566 = _562.x + 0.5;\n    vec2 c = vec2(_566, 0.5 - _562.y);\n    bool _574 = _566 >= 0.0;\n    bool _580;\n    if (_574)\n    {\n        _580 = c.x <= 1.0;\n    }\n    else\n    {\n        _580 = _574;\n    }\n    bool _586;\n    if (_580)\n    {\n        _586 = c.y >= 0.0;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y <= 1.0;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    vec2 _594 = c;\n    vec2 _599 = clamp(_594, vec2(0.001953125), vec2(0.998046875));\n    c = _599;\n    return vec3(cell.x + (_599.x * cell.w), cell.y + (_599.y * cell.z), float(_592));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 65].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 65];\n    vec4 param_1 = quad_fs_params[i * 1 + 81];\n    vec2 param_2 = d;\n    vec3 _2967 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _2967.xy, 0.0);\n    return cookie_value(param_3) * _2967.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3052 = quad_fs_params[0].y > 0.5;\n    if (_3052)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3088 = fa_tex_fix(param, param_1);\n        vec3 _3091 = (_3088 * 2.0) - vec3(1.0);\n        float _3098 = cos(params.y);\n        float _3100 = sin(params.y);\n        n = normalize(vec3((vec2(_3098, _3100) * _3091.x) + ((vec2(-_3100, _3098) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3091.y), max(_3091.z, 0.0500000007450580596923828125)));\n    }\n    bool _3133 = !_3052;\n    bool _3139;\n    if (_3133)\n    {\n        _3139 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3139 = _3133;\n    }\n    vec3 _3142;\n    if (_3139)\n    {\n        _3142 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3142 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3142;\n    if (quad_fs_params[102].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3167;\n    if (_3139)\n    {\n        _3167 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3167 = _3139;\n    }\n    if (_3167)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3293;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3204;\n        if (!_3139)\n        {\n            _3204 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3204 = _3139;\n        }\n        if (_3204)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3230 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3230) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3249 = vec3(_3230, quad_fs_params[i * 1 + 5].z);\n            l = _3249 / vec3(max(length(_3249), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3230;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3230;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3052)\n        {\n            _3293 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3293 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3293));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3552 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3556 = uv * _3552;\n    float _3562 = _3552.x;\n    float _3564 = _3552.y;\n    float _3566 = clamp(shape_rs.x, 0.0, min(_3562, _3564));\n    vec2 _3577 = (abs(_3556) - _3552) + vec2(_3566);\n    float d = (length(max(_3577, vec2(0.0))) + min(max(_3577.x, _3577.y), 0.0)) - _3566;\n    float ax = params.y;\n    bool _3598 = params.y > 15.0;\n    if (_3598)\n    {\n        ax -= 20.0;\n    }\n    float _3609;\n    if (ax <= (-1.5))\n    {\n        _3609 = (-2.0) - ax;\n    }\n    else\n    {\n        _3609 = 0.0;\n    }\n    if (_3609 > 0.0)\n    {\n        float _3623 = _3609 * 0.5;\n        d = abs(d + _3623) - _3623;\n    }\n    float _3631 = fwidth(d);\n    float _3632 = max(_3631, 9.9999997473787516355514526367188e-05);\n    float _3642 = clamp(0.5 - (d / max(shape_rs.y, _3632)), 0.0, 1.0);\n    float _3647;\n    if (shape_rs.y > _3632)\n    {\n        _3647 = (_3642 * _3642) * (3.0 - (2.0 * _3642));\n    }\n    else\n    {\n        _3647 = _3642;\n    }\n    vec4 c = color;\n    bool _3667 = (_3609 <= 0.0) && (ax > (-0.5));\n    if (_3667)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3681 = cos(ax);\n            float _3683 = sin(ax);\n            g = ((dot(_3556, vec2(_3681, _3683)) / max((abs(_3681) * _3562) + (abs(_3683) * _3564), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3598)\n        {\n            vec4 _3726 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3726;\n            vec3 param = _3726.xyz;\n            float param_1 = xform.y;\n            vec3 _3733 = fa_tex_fix(param, param_1);\n            vec4 _4668 = c;\n            _4668.x = _3733.x;\n            _4668.y = _3733.y;\n            _4668.z = _3733.z;\n            c = _4668;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3745 = scene_rgb(param_2);\n            vec4 _3770 = mix(vec4(color.xyz * color.w, color.w), vec4(_3745 * color2.w, color2.w), vec4(g));\n            float _3772 = _3770.w;\n            vec3 _3774;\n            if (_3772 > 9.9999997473787516355514526367188e-06)\n            {\n                _3774 = _3770.xyz / vec3(_3772);\n            }\n            else\n            {\n                _3774 = color.xyz;\n            }\n            c = vec4(_3774, _3772);\n        }\n    }\n    vec4 _4677 = c;\n    _4677.w = _4677.w * _3647;\n    c = _4677;\n    if (_3667 || (shape_rs.y > 0.0))\n    {\n        float _3819 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3828 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3828 + vec3(_3819 * 0.0039215688593685626983642578125);\n            vec3 _3834 = fa_srgb_to_linear(param_4);\n            vec4 _4680 = c;\n            _4680.x = _3834.x;\n            _4680.y = _3834.y;\n            _4680.z = _3834.z;\n            c = _4680;\n        }\n        else\n        {\n            vec4 _3844 = c;\n            vec3 _3847 = _3844.xyz + vec3(_3819 * 0.0039215688593685626983642578125);\n            vec4 _4687 = _3844;\n            _4687.x = _3847.x;\n            _4687.y = _3847.y;\n            _4687.z = _3847.z;\n            c = _4687;\n        }\n        vec4 _4692 = c;\n        _4692.w = clamp(_4692.w + ((_3819 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4692.w)), 0.0, 1.0);\n        c = _4692;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3330 = vec2(quad_fs_params[64].x, 0.0);\n    vec4 _3334 = textureGrad(tex_smp, fa_fx_p - _3330, fa_fx_ddx, fa_fx_ddy);\n    float _3335 = _3334.w;\n    vec4 _3347 = textureGrad(tex_smp, fa_fx_p + _3330, fa_fx_ddx, fa_fx_ddy);\n    float _3348 = _3347.w;\n    vec2 _3356 = vec2(0.0, quad_fs_params[64].y);\n    vec4 _3360 = textureGrad(tex_smp, fa_fx_p - _3356, fa_fx_ddx, fa_fx_ddy);\n    float _3361 = _3360.w;\n    vec4 _3373 = textureGrad(tex_smp, fa_fx_p + _3356, fa_fx_ddx, fa_fx_ddy);\n    float _3374 = _3373.w;\n    float _3389 = _3335 - _3348;\n    float _3392 = _3374 - _3361;\n    float _3402 = cos(params.y);\n    float _3404 = sin(params.y);\n    vec2 _3430 = ((vec2(_3402, _3404) * _3389) + ((vec2(-_3404, _3402) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3392)) / vec2(max(length(vec2(_3389, _3392)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3476 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3479 = length(_3476);\n            att = pow(clamp(1.0 - (_3479 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3476 / vec2(max(_3479, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3476;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3476;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3430, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[63].xyz) * (a0 * (1.0 - min(min(_3335, _3348), min(_3361, _3374))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _764 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _768 = _764.y;\n    return vec2(_764.x, mix(_768, 1.0 - _768, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _805 = base_mode < 0.5;\n    bool _816;\n    if (!_805)\n    {\n        _816 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _816 = _805;\n    }\n    float _817;\n    if (_816)\n    {\n        _817 = shape_half.x;\n    }\n    else\n    {\n        _817 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _817);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _854 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _859;\n    if (fa_fx_glyph)\n    {\n        _859 = _854.x;\n    }\n    else\n    {\n        _859 = _854.w;\n    }\n    bool _872 = p.x >= lo.x;\n    bool _880;\n    if (_872)\n    {\n        _880 = p.y >= lo.y;\n    }\n    else\n    {\n        _880 = _872;\n    }\n    bool _888;\n    if (_880)\n    {\n        _888 = p.x <= hi.x;\n    }\n    else\n    {\n        _888 = _880;\n    }\n    bool _896;\n    if (_888)\n    {\n        _896 = p.y <= hi.y;\n    }\n    else\n    {\n        _896 = _888;\n    }\n    return _896 ? _859 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1121 = floor(p);\n    vec2 _1124 = fract(p);\n    vec2 _1133 = (_1124 * _1124) * (vec2(3.0) - (_1124 * 2.0));\n    vec2 param = _1121;\n    vec2 param_1 = _1121 + vec2(1.0, 0.0);\n    float _1144 = _1133.x;\n    vec2 param_2 = _1121 + vec2(0.0, 1.0);\n    vec2 param_3 = _1121 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1144), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1144), _1133.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _905 = float((i % 3) - 1);\n    vec2 d = vec2(_905, float((i / 3) - 1));\n    bool _913 = _905 != 0.0;\n    bool _919;\n    if (_913)\n    {\n        _919 = d.y != 0.0;\n    }\n    else\n    {\n        _919 = _913;\n    }\n    if (_919 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _949;\n    float _1001;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _949 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _949 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _949;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _949) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _999 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1001 = min(m, _999);\n            }\n            else\n            {\n                _1001 = max(m, _999);\n            }\n            m = _1001;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1022 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1038 = (radius * float(k)) / _1022;\n        float _1045 = 1.0 - (float(k - 1) / _1022);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1038) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1045 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1022 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2193 = fa_fx_p - fa_fx_lo;\n    vec2 _2198 = _2193 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2202 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2203 = fa_fx_lo - _2202;\n    vec2 _2208 = fa_fx_hi + _2202;\n    bool _2214 = fa_fx_p.x >= _2203.x;\n    bool _2222;\n    if (_2214)\n    {\n        _2222 = fa_fx_p.y >= _2203.y;\n    }\n    else\n    {\n        _2222 = _2214;\n    }\n    bool _2230;\n    if (_2222)\n    {\n        _2230 = fa_fx_p.x <= _2208.x;\n    }\n    else\n    {\n        _2230 = _2222;\n    }\n    bool _2238;\n    if (_2230)\n    {\n        _2238 = fa_fx_p.y <= _2208.y;\n    }\n    else\n    {\n        _2238 = _2230;\n    }\n    bool inside = _2238;\n    bool _2240 = !_2238;\n    bool _2246;\n    if (_2240)\n    {\n        _2246 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2246 = _2240;\n    }\n    if (_2246)\n    {\n        vec2 _2253 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2253;\n        bool _2258 = fa_fx_in(param);\n        bool _2267;\n        if (!_2258)\n        {\n            vec2 param_1 = fa_fx_p + _2253;\n            _2267 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2267 = _2258;\n        }\n        inside = _2267;\n    }\n    float _2270;\n    if (inside)\n    {\n        _2270 = c.w;\n    }\n    else\n    {\n        _2270 = 0.0;\n    }\n    float alpha = _2270;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2203;\n    vec2 param_4 = _2208;\n    float _2287 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2193) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2330 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2337 = smoothstep(_2330, _2330 + 0.0199999995529651641845703125, n);\n        float _2341 = _2330 + fa_fx_dis_b.x;\n        alpha *= _2337;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2361 = scene_rgb(param_6);\n        rgb = mix(rgb, _2361, vec3(((1.0 - smoothstep(_2341, _2341 + 0.0199999995529651641845703125, n)) * _2337) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2400 = ((dot(_2198 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2411 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2417 = smoothstep(_2411, _2411 + 0.0199999995529651641845703125, _2400);\n        float _2421 = _2411 + fa_fx_burn_c.x;\n        alpha *= _2417;\n        vec3 _2461 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2465 = scene_rgb(param_7);\n        vec3 _2468 = mix(_2461, _2465, vec3((((1.0 - smoothstep(_2421, _2421 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2400)) * _2417) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2468;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2473 = scene_rgb(param_8);\n        rgb = mix(_2468, _2473, vec3(((1.0 - smoothstep(_2421, _2421 + 0.0199999995529651641845703125, _2400)) * _2417) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2494 = cos(fa_fx_grad_b.w);\n            float _2497 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2198 - vec2(0.5), vec2(_2494, _2497)) / ((abs(_2494) + abs(_2497)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2525 = scene_rgb(param_9);\n            rgb = mix(rgb, _2525, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2560 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2576 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2576 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2560))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2560), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2203;\n            vec2 param_14 = _2208;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2635 = scene_rgb(param_19);\n            rgb = mix(rgb, _2635, vec3((_2287 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _2654 = scene_rgb(param_20);\n            rgb = mix(rgb, _2654, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2687 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _2692 = 0.5 * _2687;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _2710 = scene_rgb(param_21);\n            rgb = mix(rgb, _2710, vec3((1.0 - smoothstep(0.0, _2692, abs(((dot(_2198 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2687, 1.0 + _2692, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _2726 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2744 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _2748 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _2748;\n            vec2 param_23 = _2203;\n            vec2 param_24 = _2208;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2744; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _2748 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2203;\n                vec2 param_29 = _2208;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2800 = ((s / (2.0 + float(_2744))) * fa_fx_shad_a.w) * _2726;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _2804 = scene_rgb(param_30);\n            acc = vec4(_2804 * _2800, _2800);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2203;\n            vec2 param_33 = _2208;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _2840 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2726;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _2844 = scene_rgb(param_37);\n            acc = vec4(_2844 * _2840, _2840) + (acc * (1.0 - _2840));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2203;\n            vec2 param_40 = _2208;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _2889 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2287)) * fa_fx_outl_a.w) * _2726;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _2893 = scene_rgb(param_45);\n            acc = vec4(_2893 * _2889, _2889) + (acc * (1.0 - _2889));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _2918 = acc;\n    vec4 _2922 = vec4(rgb * alpha, alpha) + (_2918 * (1.0 - alpha));\n    acc = _2922;\n    vec3 _2926;\n    if (_2922.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2926 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _2926 = rgb;\n    }\n    return vec4(_2926, acc.w);\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3873 = fa_fx_v > 0.5;\n    if (_3873)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3885 = params.x > 31.5;\n    if (_3885)\n    {\n        mode -= 32.0;\n    }\n    float _3893 = mode;\n    bool _3895 = _3893 > 15.5;\n    if (_3895)\n    {\n        mode -= 16.0;\n    }\n    float _3903 = mode;\n    bool _3905 = _3903 > 7.5;\n    if (_3905)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3895)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3895)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _3963 = fa_fx_color();\n                vec4 _3965 = _3963 * color;\n                vec4 param_4 = _3965;\n                float param_5 = mode;\n                float _3972 = _3965.w;\n                frag_color = vec4(lit_color(param_4, param_5), _3972);\n                if (quad_fs_params[63].w > 0.5)\n                {\n                    float param_6 = _3972;\n                    float param_7 = mode;\n                    vec4 _3988 = frag_color;\n                    vec3 _3990 = _3988.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _3990.x;\n                    frag_color.y = _3990.y;\n                    frag_color.z = _3990.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_3873)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4012 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4016 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4016 * _4012.xyz, color.w * _4012.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4048 = length(uv);\n                    float _4051 = fwidth(_4048);\n                    float _4052 = max(_4051, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4048) / _4052) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4048) / _4052) + 0.5, 0.0, 1.0) * clamp(((_4048 - params.y) / _4052) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4092 = clamp(1.0 - _4048, 0.0, 1.0);\n                            cov = (_4092 * _4092) * (3.0 - (2.0 * _4092));\n                        }\n                    }\n                    vec3 _4101;\n                    if (_3895)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4101 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4101 = color.xyz;\n                    }\n                    frag_color = vec4(_4101, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[61].w > 0.5)\n    {\n        vec3 e = quad_fs_params[61].xyz;\n        if (quad_fs_params[61].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[62].xy) + quad_fs_params[62].zw, fa_fx_ddx * quad_fs_params[62].xy, fa_fx_ddy * quad_fs_params[62].xy).xyz;\n            float param_12 = quad_fs_params[61].w - 2.0;\n            vec3 _4165 = fa_tex_fix(param_11, param_12);\n            e *= _4165;\n        }\n        vec4 _4169 = frag_color;\n        vec3 _4171 = _4169.xyz + e;\n        frag_color.x = _4171.x;\n        frag_color.y = _4171.y;\n        frag_color.z = _4171.z;\n    }\n    float param_13 = mode;\n    QuadInput _4181 = fa_quad_input(param_13);\n    vec4 _4506 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(fa_fx_p, _4181.color, _4181.world_pos, _4181.screen_uv, _4181.time, _4181.mode, _4181.custom, _4181.life);\n    QuadSurface param_15 = QuadSurface(_4506);\n    fragment(param_14, param_15);\n    _4506 = param_15.color;\n    frag_color = param_15.color;\n    if (_3873)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3885)\n    {\n        vec4 _4206 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4211 = scene_rgb(param_17);\n        vec3 _4215 = mix(_4206.xyz, _4211, vec3(color2.w));\n        frag_color.x = _4215.x;\n        frag_color.y = _4215.y;\n        frag_color.z = _4215.z;\n    }\n    if (_3905)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4238 = quad_fs_params[53].w > 0.0;\n    bool _4246;\n    if (!_4238)\n    {\n        _4246 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4246 = _4238;\n    }\n    if (_4246)\n    {\n        vec3 _4260 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4266 = dot(_4260, quad_fs_params[55].xyz);\n        bool _4270 = quad_fs_params[55].w > 0.5;\n        float _4271;\n        if (_4270)\n        {\n            _4271 = _4266;\n        }\n        else\n        {\n            _4271 = length(_4260);\n        }\n        float _4283 = _4271 - quad_fs_params[54].x;\n        if (_4283 > 0.0)\n        {\n            float _4292 = quad_fs_params[53].w * _4283;\n            float tau = _4292 * _4292;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4308;\n                if (_4270)\n                {\n                    _4308 = world_xy.y - (quad_fs_params[55].y * _4266);\n                }\n                else\n                {\n                    _4308 = quad_fs_params[56].y;\n                }\n                float _4329 = mix(_4308, world_xy.y, clamp(quad_fs_params[54].x / _4271, 0.0, 1.0));\n                float _4333 = world_xy.y - _4329;\n                float _4338 = _4329 - quad_fs_params[54].z;\n                float _4343 = world_xy.y - quad_fs_params[54].z;\n                bool _4346 = _4338 <= 0.0;\n                bool _4347 = !_4346;\n                bool _4353;\n                if (_4347)\n                {\n                    _4353 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4353 = _4346;\n                }\n                float _4354;\n                if (_4353)\n                {\n                    _4354 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4354 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4338, 80.0));\n                }\n                bool _4381;\n                if (_4347)\n                {\n                    _4381 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4381 = _4346;\n                }\n                float _4382;\n                if (_4381)\n                {\n                    _4382 = quad_fs_params[54].y * _4338;\n                }\n                else\n                {\n                    _4382 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4338, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4407 = _4343 <= 0.0;\n                bool _4414;\n                if (!_4407)\n                {\n                    _4414 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4414 = _4407;\n                }\n                float _4415;\n                if (_4414)\n                {\n                    _4415 = quad_fs_params[54].y * _4343;\n                }\n                else\n                {\n                    _4415 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4343, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4442;\n                if (abs(_4333) < 0.001000000047497451305389404296875)\n                {\n                    _4442 = _4354;\n                }\n                else\n                {\n                    _4442 = (_4415 - _4382) / _4333;\n                }\n                tau += (_4283 * max(_4442, 0.0));\n            }\n            vec4 _4465 = frag_color;\n            vec3 _4473 = mix(_4465.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4473.x;\n            frag_color.y = _4473.y;\n            frag_color.z = _4473.z;\n        }\n    }\n}\n\n",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[103];\nlayout(binding = 0) uniform sampler2D tex_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _143 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _149 = _143.y;\n    return vec2(_143.x, mix(_149, 1.0 - _149, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _192 = base_mode < 0.5;\n    bool _203;\n    if (!_192)\n    {\n        _203 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _203 = _192;\n    }\n    float _204;\n    if (_203)\n    {\n        _204 = shape_half.x;\n    }\n    else\n    {\n        _204 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _204);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n}\n\nvoid main()\n{\n    vec4 _229 = texture(tex_smp, uv);\n    vec3 param = _229.xyz;\n    float param_1 = xform.y;\n    vec3 _240 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_240, _229.w) * color;\n    float param_2 = 0.0;\n    vec4 _296 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_296);\n    fragment(param_3, param_4);\n    _296 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
