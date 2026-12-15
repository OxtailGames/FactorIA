{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "cf6eb5b307ea6ff6cfacbf5d8156995d0e4c49d3544cfbc481c272faa335c079",
  "slang": "glsl430",
  "params": [
    "tint"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nuniform vec4 vs_params[7];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _174 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _174;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[102];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1119 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1129 = _1119 + vec3(dot(_1119, _1119.yzx + vec3(33.3300018310546875)));\n    return fract((_1129.x + _1129.y) * _1129.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1214 = int(fa_fx_v + 0.5);\n    int t = _1214;\n    int param = _1214;\n    vec4 _1218 = fa_fx_texel(param);\n    vec4 h0 = _1218;\n    fa_fx_glyph = _1218.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1245 = t;\n        int _1246 = _1245 + int(h0.x - 0.5);\n        t = _1246;\n        int param_2 = _1246;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1254 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1259 = fa_fx_texel(param_4);\n    t += 3;\n    int _1266 = int(h0.x + 0.5);\n    fa_fx_mask = _1266;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1259.xy;\n    vec2 cell = gcell;\n    vec2 _1281;\n    if (fa_fx_glyph)\n    {\n        _1281 = gframe.xy;\n    }\n    else\n    {\n        _1281 = _1254.xy;\n    }\n    vec2 lo = _1281;\n    vec2 _1292;\n    if (fa_fx_glyph)\n    {\n        _1292 = gframe.zw;\n    }\n    else\n    {\n        _1292 = _1254.zw;\n    }\n    vec2 hi = _1292;\n    if (h0.y > 0.5)\n    {\n        vec2 _1308 = _1254.xy;\n        vec2 _1311 = _1254.zw;\n        vec2 _1315 = floor(((uv - _1308) / _1311) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1315;\n        vec2 _1322 = _1308 + (_1315 * _1311);\n        lo = _1322;\n        hi = _1322 + _1259.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1266 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1266 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1266 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1266 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1266 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1266 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1266 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1266 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1470 = (_1266 & 256) != 0;\n    if (_1470)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1266 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1494 = (_1266 & 1024) != 0;\n    if (_1494)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1506 = (_1266 & 2048) != 0;\n    if (_1506)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1518 = (_1266 & 4096) != 0;\n    if (_1518)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1266 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1266 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1266 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1266 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1597 = (_1266 & 131072) != 0;\n    if (_1597)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1266 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1626 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1506)\n        {\n            float _1640 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1645 = (lo + hi) * 0.5;\n            p = _1645 + ((p - _1645) * vec2(1.0 / _1640, _1640));\n        }\n        if (_1597)\n        {\n            float _1665;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1665 = 1.0 - _1626.y;\n            }\n            else\n            {\n                _1665 = _1626.y;\n            }\n            float _1675 = clamp(_1665, 0.0, 1.0);\n            vec2 _4581 = p;\n            _4581.x = _4581.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1675) * _1675) * fa_fx_upp.x);\n            p = _4581;\n        }\n        if (_1494)\n        {\n            vec2 _1709 = (p - lo) / fa_fx_upp;\n            float _1714 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1718 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_1709.y * _1714) + _1718), fa_fx_wave.y * sin((_1709.x * _1714) + _1718)) * fa_fx_upp);\n        }\n        if (_1470)\n        {\n            float _1763 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_1763, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_1763 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4590 = p;\n                _4590.x = _4590.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4590;\n            }\n        }\n        if (_1518)\n        {\n            vec2 _1812 = (p - lo) / fa_fx_upp;\n            vec2 _1818 = (hi - lo) / fa_fx_upp;\n            vec2 _1837 = lo + ((floor((floor(_1812 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1840 = _1812.x;\n            bool _1841 = _1840 >= 0.0;\n            bool _1847;\n            if (_1841)\n            {\n                _1847 = _1812.y >= 0.0;\n            }\n            else\n            {\n                _1847 = _1841;\n            }\n            bool _1855;\n            if (_1847)\n            {\n                _1855 = _1840 <= _1818.x;\n            }\n            else\n            {\n                _1855 = _1847;\n            }\n            bool _1863;\n            if (_1855)\n            {\n                _1863 = _1812.y <= _1818.y;\n            }\n            else\n            {\n                _1863 = _1855;\n            }\n            vec2 _1865;\n            if (_1863)\n            {\n                vec2 _1871 = fa_fx_upp * 0.5;\n                _1865 = clamp(_1837, lo + _1871, hi - _1871);\n            }\n            else\n            {\n                _1865 = _1837;\n            }\n            p = _1865;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _693 = fa_linear_to_srgb(param);\n        c = _693;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _701 = fa_srgb_to_linear(param_1);\n            c = _701;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1887 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _1887.x);\n    }\n    vec3 param = _1887.xyz;\n    float param_1 = xform.y;\n    vec3 _1901 = fa_tex_fix(param, param_1);\n    return vec4(_1901, _1887.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1913 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1919 = _1913.x;\n    bool _1921 = p.x >= (fa_fx_lo.x - _1919);\n    bool _1932;\n    if (_1921)\n    {\n        _1932 = p.y >= (fa_fx_lo.y - _1913.y);\n    }\n    else\n    {\n        _1932 = _1921;\n    }\n    bool _1943;\n    if (_1932)\n    {\n        _1943 = p.x <= (fa_fx_hi.x + _1919);\n    }\n    else\n    {\n        _1943 = _1932;\n    }\n    bool _1954;\n    if (_1943)\n    {\n        _1954 = p.y <= (fa_fx_hi.y + _1913.y);\n    }\n    else\n    {\n        _1954 = _1943;\n    }\n    return _1954;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _738 = fa_srgb_to_linear(param);\n        c = _738;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _1968;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _1974 = fa_linear_to_srgb(param);\n            _1968 = _1974;\n        }\n        else\n        {\n            _1968 = c;\n        }\n        vec3 res = c;\n        int _1987 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _1987; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2011 = fa_fx_texel(param_2);\n            vec3 param_3 = _2011.xyz;\n            vec3 _2026 = scene_rgb(param_3);\n            res = mix(res, _2026, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1968, fa_fx_texel(param_1).xyz))) * _2011.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4606 = t;\n        _4606.w = 0.0;\n        t = _4606;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2096 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2100 = fa_fx_p - _2096;\n        vec2 param_2 = _2100;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2106 = fa_fx_p + _2096;\n        vec2 param_3 = _2106;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2100;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4608 = tr;\n            _4608.w = 0.0;\n            tr = _4608;\n        }\n        vec2 param_5 = _2106;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4610 = tb;\n            _4610.w = 0.0;\n            tb = _4610;\n        }\n        float _2135 = max(t.w, max(tr.w, tb.w));\n        vec3 _2156;\n        if (_2135 > 9.9999997473787516355514526367188e-06)\n        {\n            _2156 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2135);\n        }\n        else\n        {\n            _2156 = t.xyz;\n        }\n        t = vec4(_2156, _2135);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2179 = fa_fx_recolor(param_6);\n        vec4 _4621 = t;\n        _4621.x = _2179.x;\n        _4621.y = _2179.y;\n        _4621.z = _2179.z;\n        t = _4621;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _712 = texture(tex_smp, p);\n    vec3 param = _712.xyz;\n    float param_1 = xform.y;\n    vec3 _722 = fa_tex_fix(param, param_1);\n    return vec4(_722, _712.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2191;\n    if (fa_fx_v > 0.5)\n    {\n        _2191 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2191 = tex_color(param);\n    }\n    return _2191;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3015 = (world_xy * quad_fs_params[100].xy) + quad_fs_params[100].zw;\n    vec4 _3022 = textureLod(fx_gi_tex_light_smp, _3015, 0.0);\n    float _3025 = _3015.x;\n    bool _3026 = _3025 >= 0.0;\n    bool _3032;\n    if (_3026)\n    {\n        _3032 = _3015.y >= 0.0;\n    }\n    else\n    {\n        _3032 = _3026;\n    }\n    bool _3038;\n    if (_3032)\n    {\n        _3038 = _3025 <= 1.0;\n    }\n    else\n    {\n        _3038 = _3032;\n    }\n    bool _3044;\n    if (_3038)\n    {\n        _3044 = _3015.y <= 1.0;\n    }\n    else\n    {\n        _3044 = _3038;\n    }\n    bool _3051;\n    if (_3044)\n    {\n        _3051 = _3022.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3051 = _3044;\n    }\n    vec3 _3052;\n    if (_3051)\n    {\n        _3052 = (_3022.xyz / vec3(_3022.w)) * quad_fs_params[101].x;\n    }\n    else\n    {\n        _3052 = vec3(0.0);\n    }\n    return _3052;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _203 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_203.x * 255.0) + 0.5) * 256.0) + floor((_203.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _305 = floor(tt);\n    float _315 = _305 - (1024.0 * floor(_305 * 0.0009765625));\n    float _318 = _315 + 1.0;\n    float i1 = _318;\n    if (_318 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _315;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _305);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _355 = length(d);\n    float result = 1.0;\n    if (_355 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _366 = atan(d.y, d.x);\n        float a = _366;\n        float _369;\n        if (_366 < 0.0)\n        {\n            _369 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _369 = a;\n        }\n        a = _369;\n        float _379 = _369 * 162.9746551513671875;\n        float _388 = min((size * 10.0) / _355, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _414 = floor(_379 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _388));\n            float param = v;\n            float param_1 = _414 - (1024.0 * floor(_414 * 0.0009765625));\n            float _428 = shadow_texel(param, param_1) * radius;\n            if (_428 < _355)\n            {\n                sum += _428;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _460 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _355)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _478 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _484 = 1.0 - (0.800000011920928955078125 * abs(_478));\n                float param_2 = v;\n                float param_3 = _379 + (_478 * _460);\n                float param_4 = _355;\n                float param_5 = radius;\n                acc += (_484 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _484;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _227 = length(d);\n    if (_227 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _240 = atan(d.y, d.x);\n    float a = _240;\n    float _243;\n    if (_240 < 0.0)\n    {\n        _243 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _243 = a;\n    }\n    a = _243;\n    float _255 = _243 * 162.9746551513671875;\n    float _260 = min(floor(_255), 1023.0);\n    float _267 = _260 + 1.0;\n    float i1 = _267;\n    if (_267 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _260;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _227) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _227) + 0.5, 0.0, 1.0), _255 - _260);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _565 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _569 = _565.x + 0.5;\n    vec2 c = vec2(_569, 0.5 - _565.y);\n    bool _577 = _569 >= 0.0;\n    bool _583;\n    if (_577)\n    {\n        _583 = c.x <= 1.0;\n    }\n    else\n    {\n        _583 = _577;\n    }\n    bool _589;\n    if (_583)\n    {\n        _589 = c.y >= 0.0;\n    }\n    else\n    {\n        _589 = _583;\n    }\n    bool _595;\n    if (_589)\n    {\n        _595 = c.y <= 1.0;\n    }\n    else\n    {\n        _595 = _589;\n    }\n    vec2 _597 = c;\n    vec2 _602 = clamp(_597, vec2(0.001953125), vec2(0.998046875));\n    c = _602;\n    return vec3(cell.x + (_602.x * cell.w), cell.y + (_602.y * cell.z), float(_595));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 64].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 64];\n    vec4 param_1 = quad_fs_params[i * 1 + 80];\n    vec2 param_2 = d;\n    vec3 _2989 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _2989.xy, 0.0);\n    return cookie_value(param_3) * _2989.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3074 = quad_fs_params[0].y > 0.5;\n    if (_3074)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3110 = fa_tex_fix(param, param_1);\n        vec3 _3113 = (_3110 * 2.0) - vec3(1.0);\n        float _3120 = cos(params.y);\n        float _3122 = sin(params.y);\n        n = normalize(vec3((vec2(_3120, _3122) * _3113.x) + ((vec2(-_3122, _3120) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3113.y), max(_3113.z, 0.0500000007450580596923828125)));\n    }\n    bool _3155 = !_3074;\n    bool _3161;\n    if (_3155)\n    {\n        _3161 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3161 = _3155;\n    }\n    vec3 _3164;\n    if (_3161)\n    {\n        _3164 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3164 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3164;\n    if (quad_fs_params[101].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3189;\n    if (_3161)\n    {\n        _3189 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3189 = _3161;\n    }\n    if (_3189)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3315;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3226;\n        if (!_3161)\n        {\n            _3226 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3226 = _3161;\n        }\n        if (_3226)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3252 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3252) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3271 = vec3(_3252, quad_fs_params[i * 1 + 5].z);\n            l = _3271 / vec3(max(length(_3271), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3252;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3252;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3074)\n        {\n            _3315 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3315 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3315));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3574 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3578 = uv * _3574;\n    float _3584 = _3574.x;\n    float _3586 = _3574.y;\n    float _3588 = clamp(shape_rs.x, 0.0, min(_3584, _3586));\n    vec2 _3599 = (abs(_3578) - _3574) + vec2(_3588);\n    float d = (length(max(_3599, vec2(0.0))) + min(max(_3599.x, _3599.y), 0.0)) - _3588;\n    float ax = params.y;\n    bool _3620 = params.y > 15.0;\n    if (_3620)\n    {\n        ax -= 20.0;\n    }\n    float _3631;\n    if (ax <= (-1.5))\n    {\n        _3631 = (-2.0) - ax;\n    }\n    else\n    {\n        _3631 = 0.0;\n    }\n    if (_3631 > 0.0)\n    {\n        float _3645 = _3631 * 0.5;\n        d = abs(d + _3645) - _3645;\n    }\n    float _3653 = fwidth(d);\n    float _3654 = max(_3653, 9.9999997473787516355514526367188e-05);\n    float _3664 = clamp(0.5 - (d / max(shape_rs.y, _3654)), 0.0, 1.0);\n    float _3669;\n    if (shape_rs.y > _3654)\n    {\n        _3669 = (_3664 * _3664) * (3.0 - (2.0 * _3664));\n    }\n    else\n    {\n        _3669 = _3664;\n    }\n    vec4 c = color;\n    bool _3689 = (_3631 <= 0.0) && (ax > (-0.5));\n    if (_3689)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3703 = cos(ax);\n            float _3705 = sin(ax);\n            g = ((dot(_3578, vec2(_3703, _3705)) / max((abs(_3703) * _3584) + (abs(_3705) * _3586), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3620)\n        {\n            vec4 _3748 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3748;\n            vec3 param = _3748.xyz;\n            float param_1 = xform.y;\n            vec3 _3755 = fa_tex_fix(param, param_1);\n            vec4 _4686 = c;\n            _4686.x = _3755.x;\n            _4686.y = _3755.y;\n            _4686.z = _3755.z;\n            c = _4686;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3767 = scene_rgb(param_2);\n            vec4 _3792 = mix(vec4(color.xyz * color.w, color.w), vec4(_3767 * color2.w, color2.w), vec4(g));\n            float _3794 = _3792.w;\n            vec3 _3796;\n            if (_3794 > 9.9999997473787516355514526367188e-06)\n            {\n                _3796 = _3792.xyz / vec3(_3794);\n            }\n            else\n            {\n                _3796 = color.xyz;\n            }\n            c = vec4(_3796, _3794);\n        }\n    }\n    vec4 _4695 = c;\n    _4695.w = _4695.w * _3669;\n    c = _4695;\n    if (_3689 || (shape_rs.y > 0.0))\n    {\n        float _3837 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3846 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3846 + vec3(_3837 * 0.0039215688593685626983642578125);\n            vec3 _3852 = fa_srgb_to_linear(param_4);\n            vec4 _4698 = c;\n            _4698.x = _3852.x;\n            _4698.y = _3852.y;\n            _4698.z = _3852.z;\n            c = _4698;\n        }\n        else\n        {\n            vec4 _3862 = c;\n            vec3 _3865 = _3862.xyz + vec3(_3837 * 0.0039215688593685626983642578125);\n            vec4 _4705 = _3862;\n            _4705.x = _3865.x;\n            _4705.y = _3865.y;\n            _4705.z = _3865.z;\n            c = _4705;\n        }\n        vec4 _4710 = c;\n        _4710.w = clamp(_4710.w + ((_3837 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4710.w)), 0.0, 1.0);\n        c = _4710;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3352 = vec2(quad_fs_params[63].x, 0.0);\n    vec4 _3356 = textureGrad(tex_smp, fa_fx_p - _3352, fa_fx_ddx, fa_fx_ddy);\n    float _3357 = _3356.w;\n    vec4 _3369 = textureGrad(tex_smp, fa_fx_p + _3352, fa_fx_ddx, fa_fx_ddy);\n    float _3370 = _3369.w;\n    vec2 _3378 = vec2(0.0, quad_fs_params[63].y);\n    vec4 _3382 = textureGrad(tex_smp, fa_fx_p - _3378, fa_fx_ddx, fa_fx_ddy);\n    float _3383 = _3382.w;\n    vec4 _3395 = textureGrad(tex_smp, fa_fx_p + _3378, fa_fx_ddx, fa_fx_ddy);\n    float _3396 = _3395.w;\n    float _3411 = _3357 - _3370;\n    float _3414 = _3396 - _3383;\n    float _3424 = cos(params.y);\n    float _3426 = sin(params.y);\n    vec2 _3452 = ((vec2(_3424, _3426) * _3411) + ((vec2(-_3426, _3424) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3414)) / vec2(max(length(vec2(_3411, _3414)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3498 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3501 = length(_3498);\n            att = pow(clamp(1.0 - (_3501 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3498 / vec2(max(_3501, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3498;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3498;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3452, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[62].xyz) * (a0 * (1.0 - min(min(_3357, _3370), min(_3383, _3396))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _767 = gl_FragCoord.xy * quad_fs_params[59].xy;\n    float _771 = _767.y;\n    return vec2(_767.x, mix(_771, 1.0 - _771, quad_fs_params[59].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _809 = base_mode < 0.5;\n    bool _820;\n    if (!_809)\n    {\n        _820 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _820 = _809;\n    }\n    float _821;\n    if (_820)\n    {\n        _821 = shape_half.x;\n    }\n    else\n    {\n        _821 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _821);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec3 fa_scene_rgb(vec3 c)\n{\n    vec3 param = c;\n    vec3 _744 = scene_rgb(param);\n    return _744;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec3 param = fa_material[0].xyz;\n    vec4 _842 = s.color;\n    vec3 _844 = _842.xyz * fa_scene_rgb(param);\n    s.color.x = _844.x;\n    s.color.y = _844.y;\n    s.color.z = _844.z;\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _876 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _881;\n    if (fa_fx_glyph)\n    {\n        _881 = _876.x;\n    }\n    else\n    {\n        _881 = _876.w;\n    }\n    bool _894 = p.x >= lo.x;\n    bool _902;\n    if (_894)\n    {\n        _902 = p.y >= lo.y;\n    }\n    else\n    {\n        _902 = _894;\n    }\n    bool _910;\n    if (_902)\n    {\n        _910 = p.x <= hi.x;\n    }\n    else\n    {\n        _910 = _902;\n    }\n    bool _918;\n    if (_910)\n    {\n        _918 = p.y <= hi.y;\n    }\n    else\n    {\n        _918 = _910;\n    }\n    return _918 ? _881 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1143 = floor(p);\n    vec2 _1146 = fract(p);\n    vec2 _1155 = (_1146 * _1146) * (vec2(3.0) - (_1146 * 2.0));\n    vec2 param = _1143;\n    vec2 param_1 = _1143 + vec2(1.0, 0.0);\n    float _1166 = _1155.x;\n    vec2 param_2 = _1143 + vec2(0.0, 1.0);\n    vec2 param_3 = _1143 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1166), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1166), _1155.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _927 = float((i % 3) - 1);\n    vec2 d = vec2(_927, float((i / 3) - 1));\n    bool _935 = _927 != 0.0;\n    bool _941;\n    if (_935)\n    {\n        _941 = d.y != 0.0;\n    }\n    else\n    {\n        _941 = _935;\n    }\n    if (_941 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _971;\n    float _1023;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _971 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _971 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _971;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _971) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1021 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1023 = min(m, _1021);\n            }\n            else\n            {\n                _1023 = max(m, _1021);\n            }\n            m = _1023;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1044 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1060 = (radius * float(k)) / _1044;\n        float _1067 = 1.0 - (float(k - 1) / _1044);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1060) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1067 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1044 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2215 = fa_fx_p - fa_fx_lo;\n    vec2 _2220 = _2215 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2224 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2225 = fa_fx_lo - _2224;\n    vec2 _2230 = fa_fx_hi + _2224;\n    bool _2236 = fa_fx_p.x >= _2225.x;\n    bool _2244;\n    if (_2236)\n    {\n        _2244 = fa_fx_p.y >= _2225.y;\n    }\n    else\n    {\n        _2244 = _2236;\n    }\n    bool _2252;\n    if (_2244)\n    {\n        _2252 = fa_fx_p.x <= _2230.x;\n    }\n    else\n    {\n        _2252 = _2244;\n    }\n    bool _2260;\n    if (_2252)\n    {\n        _2260 = fa_fx_p.y <= _2230.y;\n    }\n    else\n    {\n        _2260 = _2252;\n    }\n    bool inside = _2260;\n    bool _2262 = !_2260;\n    bool _2268;\n    if (_2262)\n    {\n        _2268 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2268 = _2262;\n    }\n    if (_2268)\n    {\n        vec2 _2275 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2275;\n        bool _2280 = fa_fx_in(param);\n        bool _2289;\n        if (!_2280)\n        {\n            vec2 param_1 = fa_fx_p + _2275;\n            _2289 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2289 = _2280;\n        }\n        inside = _2289;\n    }\n    float _2292;\n    if (inside)\n    {\n        _2292 = c.w;\n    }\n    else\n    {\n        _2292 = 0.0;\n    }\n    float alpha = _2292;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2225;\n    vec2 param_4 = _2230;\n    float _2309 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2215) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2352 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2359 = smoothstep(_2352, _2352 + 0.0199999995529651641845703125, n);\n        float _2363 = _2352 + fa_fx_dis_b.x;\n        alpha *= _2359;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2383 = scene_rgb(param_6);\n        rgb = mix(rgb, _2383, vec3(((1.0 - smoothstep(_2363, _2363 + 0.0199999995529651641845703125, n)) * _2359) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2422 = ((dot(_2220 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2433 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2439 = smoothstep(_2433, _2433 + 0.0199999995529651641845703125, _2422);\n        float _2443 = _2433 + fa_fx_burn_c.x;\n        alpha *= _2439;\n        vec3 _2483 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2487 = scene_rgb(param_7);\n        vec3 _2490 = mix(_2483, _2487, vec3((((1.0 - smoothstep(_2443, _2443 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2422)) * _2439) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2490;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2495 = scene_rgb(param_8);\n        rgb = mix(_2490, _2495, vec3(((1.0 - smoothstep(_2443, _2443 + 0.0199999995529651641845703125, _2422)) * _2439) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2516 = cos(fa_fx_grad_b.w);\n            float _2519 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2220 - vec2(0.5), vec2(_2516, _2519)) / ((abs(_2516) + abs(_2519)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2547 = scene_rgb(param_9);\n            rgb = mix(rgb, _2547, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2582 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2598 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2598 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2582))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2582), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2225;\n            vec2 param_14 = _2230;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2657 = scene_rgb(param_19);\n            rgb = mix(rgb, _2657, vec3((_2309 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _2676 = scene_rgb(param_20);\n            rgb = mix(rgb, _2676, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2709 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _2714 = 0.5 * _2709;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _2732 = scene_rgb(param_21);\n            rgb = mix(rgb, _2732, vec3((1.0 - smoothstep(0.0, _2714, abs(((dot(_2220 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2709, 1.0 + _2714, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _2748 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2766 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _2770 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _2770;\n            vec2 param_23 = _2225;\n            vec2 param_24 = _2230;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2766; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _2770 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2225;\n                vec2 param_29 = _2230;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2822 = ((s / (2.0 + float(_2766))) * fa_fx_shad_a.w) * _2748;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _2826 = scene_rgb(param_30);\n            acc = vec4(_2826 * _2822, _2822);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2225;\n            vec2 param_33 = _2230;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _2862 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2748;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _2866 = scene_rgb(param_37);\n            acc = vec4(_2866 * _2862, _2862) + (acc * (1.0 - _2862));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2225;\n            vec2 param_40 = _2230;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _2911 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2309)) * fa_fx_outl_a.w) * _2748;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _2915 = scene_rgb(param_45);\n            acc = vec4(_2915 * _2911, _2911) + (acc * (1.0 - _2911));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _2940 = acc;\n    vec4 _2944 = vec4(rgb * alpha, alpha) + (_2940 * (1.0 - alpha));\n    acc = _2944;\n    vec3 _2948;\n    if (_2944.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2948 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _2948 = rgb;\n    }\n    return vec4(_2948, acc.w);\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3891 = fa_fx_v > 0.5;\n    if (_3891)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3903 = params.x > 31.5;\n    if (_3903)\n    {\n        mode -= 32.0;\n    }\n    float _3911 = mode;\n    bool _3913 = _3911 > 15.5;\n    if (_3913)\n    {\n        mode -= 16.0;\n    }\n    float _3921 = mode;\n    bool _3923 = _3921 > 7.5;\n    if (_3923)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3913)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3913)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _3981 = fa_fx_color();\n                vec4 _3983 = _3981 * color;\n                vec4 param_4 = _3983;\n                float param_5 = mode;\n                float _3990 = _3983.w;\n                frag_color = vec4(lit_color(param_4, param_5), _3990);\n                if (quad_fs_params[62].w > 0.5)\n                {\n                    float param_6 = _3990;\n                    float param_7 = mode;\n                    vec4 _4006 = frag_color;\n                    vec3 _4008 = _4006.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4008.x;\n                    frag_color.y = _4008.y;\n                    frag_color.z = _4008.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_3891)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4030 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4034 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4034 * _4030.xyz, color.w * _4030.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4066 = length(uv);\n                    float _4069 = fwidth(_4066);\n                    float _4070 = max(_4069, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4066) / _4070) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4066) / _4070) + 0.5, 0.0, 1.0) * clamp(((_4066 - params.y) / _4070) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4110 = clamp(1.0 - _4066, 0.0, 1.0);\n                            cov = (_4110 * _4110) * (3.0 - (2.0 * _4110));\n                        }\n                    }\n                    vec3 _4119;\n                    if (_3913)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4119 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4119 = color.xyz;\n                    }\n                    frag_color = vec4(_4119, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[60].w > 0.5)\n    {\n        vec3 e = quad_fs_params[60].xyz;\n        if (quad_fs_params[60].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[61].xy) + quad_fs_params[61].zw, fa_fx_ddx * quad_fs_params[61].xy, fa_fx_ddy * quad_fs_params[61].xy).xyz;\n            float param_12 = quad_fs_params[60].w - 2.0;\n            vec3 _4183 = fa_tex_fix(param_11, param_12);\n            e *= _4183;\n        }\n        vec4 _4187 = frag_color;\n        vec3 _4189 = _4187.xyz + e;\n        frag_color.x = _4189.x;\n        frag_color.y = _4189.y;\n        frag_color.z = _4189.z;\n    }\n    float param_13 = mode;\n    QuadInput _4199 = fa_quad_input(param_13);\n    vec4 _4524 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(fa_fx_p, _4199.color, _4199.world_pos, _4199.screen_uv, _4199.time, _4199.mode, _4199.custom, _4199.life);\n    QuadSurface param_15 = QuadSurface(_4524);\n    fragment(param_14, param_15);\n    _4524 = param_15.color;\n    frag_color = param_15.color;\n    if (_3891)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3903)\n    {\n        vec4 _4224 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4229 = scene_rgb(param_17);\n        vec3 _4233 = mix(_4224.xyz, _4229, vec3(color2.w));\n        frag_color.x = _4233.x;\n        frag_color.y = _4233.y;\n        frag_color.z = _4233.z;\n    }\n    if (_3923)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4256 = quad_fs_params[53].w > 0.0;\n    bool _4264;\n    if (!_4256)\n    {\n        _4264 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4264 = _4256;\n    }\n    if (_4264)\n    {\n        vec3 _4278 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4284 = dot(_4278, quad_fs_params[55].xyz);\n        bool _4288 = quad_fs_params[55].w > 0.5;\n        float _4289;\n        if (_4288)\n        {\n            _4289 = _4284;\n        }\n        else\n        {\n            _4289 = length(_4278);\n        }\n        float _4301 = _4289 - quad_fs_params[54].x;\n        if (_4301 > 0.0)\n        {\n            float _4310 = quad_fs_params[53].w * _4301;\n            float tau = _4310 * _4310;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4326;\n                if (_4288)\n                {\n                    _4326 = world_xy.y - (quad_fs_params[55].y * _4284);\n                }\n                else\n                {\n                    _4326 = quad_fs_params[56].y;\n                }\n                float _4347 = mix(_4326, world_xy.y, clamp(quad_fs_params[54].x / _4289, 0.0, 1.0));\n                float _4351 = world_xy.y - _4347;\n                float _4356 = _4347 - quad_fs_params[54].z;\n                float _4361 = world_xy.y - quad_fs_params[54].z;\n                bool _4364 = _4356 <= 0.0;\n                bool _4365 = !_4364;\n                bool _4371;\n                if (_4365)\n                {\n                    _4371 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4371 = _4364;\n                }\n                float _4372;\n                if (_4371)\n                {\n                    _4372 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4372 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4356, 80.0));\n                }\n                bool _4399;\n                if (_4365)\n                {\n                    _4399 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4399 = _4364;\n                }\n                float _4400;\n                if (_4399)\n                {\n                    _4400 = quad_fs_params[54].y * _4356;\n                }\n                else\n                {\n                    _4400 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4356, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4425 = _4361 <= 0.0;\n                bool _4432;\n                if (!_4425)\n                {\n                    _4432 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4432 = _4425;\n                }\n                float _4433;\n                if (_4432)\n                {\n                    _4433 = quad_fs_params[54].y * _4361;\n                }\n                else\n                {\n                    _4433 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4361, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4460;\n                if (abs(_4351) < 0.001000000047497451305389404296875)\n                {\n                    _4460 = _4372;\n                }\n                else\n                {\n                    _4460 = (_4433 - _4400) / _4351;\n                }\n                tau += (_4301 * max(_4460, 0.0));\n            }\n            vec4 _4483 = frag_color;\n            vec3 _4491 = mix(_4483.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4491.x;\n            frag_color.y = _4491.y;\n            frag_color.z = _4491.z;\n        }\n    }\n}\n\n",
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
            "inst_name": "_761",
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
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_835",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[102];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D tex_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _107 = fa_linear_to_srgb(param);\n        c = _107;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _116 = fa_srgb_to_linear(param_1);\n            c = _116;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _164 = gl_FragCoord.xy * quad_fs_params[59].xy;\n    float _169 = _164.y;\n    return vec2(_164.x, mix(_169, 1.0 - _169, quad_fs_params[59].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _213 = base_mode < 0.5;\n    bool _224;\n    if (!_213)\n    {\n        _224 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _224 = _213;\n    }\n    float _225;\n    if (_224)\n    {\n        _225 = shape_half.x;\n    }\n    else\n    {\n        _225 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _225);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _132 = fa_srgb_to_linear(param);\n        c = _132;\n    }\n    return c;\n}\n\nvec3 fa_scene_rgb(vec3 c)\n{\n    vec3 param = c;\n    vec3 _138 = scene_rgb(param);\n    return _138;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec3 param = fa_material[0].xyz;\n    vec4 _246 = s.color;\n    vec3 _248 = _246.xyz * fa_scene_rgb(param);\n    s.color.x = _248.x;\n    s.color.y = _248.y;\n    s.color.z = _248.z;\n}\n\nvoid main()\n{\n    vec4 _267 = texture(tex_smp, uv);\n    vec3 param = _267.xyz;\n    float param_1 = xform.y;\n    vec3 _276 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_276, _267.w) * color;\n    float param_2 = 0.0;\n    vec4 _332 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_332);\n    fragment(param_3, param_4);\n    _332 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "inst_name": "_157",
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
