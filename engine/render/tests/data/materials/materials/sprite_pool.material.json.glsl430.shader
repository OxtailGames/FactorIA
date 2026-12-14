{
  "format": "factoria.shader/1",
  "engine": "0.59.0",
  "template": "17f683e9ebfb8a95f9f54838402c2d1266fa29252ce11381fa8ccb2ceecc0eca",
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
      "vs": "#version 430\n\nuniform vec4 vs_params[6];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _174 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _174;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nuniform vec4 fa_material[8];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 8) uniform sampler2D fa_scene_tex_light_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1195 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1205 = _1195 + vec3(dot(_1195, _1195.yzx + vec3(33.3300018310546875)));\n    return fract((_1205.x + _1205.y) * _1205.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1289 = int(fa_fx_v + 0.5);\n    int t = _1289;\n    int param = _1289;\n    vec4 _1293 = fa_fx_texel(param);\n    vec4 h0 = _1293;\n    fa_fx_glyph = _1293.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1319 = t;\n        int _1320 = _1319 + int(h0.x - 0.5);\n        t = _1320;\n        int param_2 = _1320;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1328 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1333 = fa_fx_texel(param_4);\n    t += 3;\n    int _1340 = int(h0.x + 0.5);\n    fa_fx_mask = _1340;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1333.xy;\n    vec2 cell = gcell;\n    vec2 _1355;\n    if (fa_fx_glyph)\n    {\n        _1355 = gframe.xy;\n    }\n    else\n    {\n        _1355 = _1328.xy;\n    }\n    vec2 lo = _1355;\n    vec2 _1366;\n    if (fa_fx_glyph)\n    {\n        _1366 = gframe.zw;\n    }\n    else\n    {\n        _1366 = _1328.zw;\n    }\n    vec2 hi = _1366;\n    if (h0.y > 0.5)\n    {\n        vec2 _1382 = _1328.xy;\n        vec2 _1385 = _1328.zw;\n        vec2 _1389 = floor(((uv - _1382) / _1385) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1389;\n        vec2 _1396 = _1382 + (_1389 * _1385);\n        lo = _1396;\n        hi = _1396 + _1333.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1340 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1340 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1340 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1340 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1340 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1340 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1340 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1340 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1544 = (_1340 & 256) != 0;\n    if (_1544)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1340 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1568 = (_1340 & 1024) != 0;\n    if (_1568)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1580 = (_1340 & 2048) != 0;\n    if (_1580)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1592 = (_1340 & 4096) != 0;\n    if (_1592)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1340 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1340 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1340 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1340 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1671 = (_1340 & 131072) != 0;\n    if (_1671)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1340 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1700 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1580)\n        {\n            float _1714 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1719 = (lo + hi) * 0.5;\n            p = _1719 + ((p - _1719) * vec2(1.0 / _1714, _1714));\n        }\n        if (_1671)\n        {\n            float _1739;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1739 = 1.0 - _1700.y;\n            }\n            else\n            {\n                _1739 = _1700.y;\n            }\n            float _1749 = clamp(_1739, 0.0, 1.0);\n            vec2 _4655 = p;\n            _4655.x = _4655.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1749) * _1749) * fa_fx_upp.x);\n            p = _4655;\n        }\n        if (_1568)\n        {\n            vec2 _1783 = (p - lo) / fa_fx_upp;\n            float _1788 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1792 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_1783.y * _1788) + _1792), fa_fx_wave.y * sin((_1783.x * _1788) + _1792)) * fa_fx_upp);\n        }\n        if (_1544)\n        {\n            float _1837 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_1837, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_1837 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4664 = p;\n                _4664.x = _4664.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4664;\n            }\n        }\n        if (_1592)\n        {\n            vec2 _1886 = (p - lo) / fa_fx_upp;\n            vec2 _1892 = (hi - lo) / fa_fx_upp;\n            vec2 _1911 = lo + ((floor((floor(_1886 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1914 = _1886.x;\n            bool _1915 = _1914 >= 0.0;\n            bool _1921;\n            if (_1915)\n            {\n                _1921 = _1886.y >= 0.0;\n            }\n            else\n            {\n                _1921 = _1915;\n            }\n            bool _1929;\n            if (_1921)\n            {\n                _1929 = _1914 <= _1892.x;\n            }\n            else\n            {\n                _1929 = _1921;\n            }\n            bool _1937;\n            if (_1929)\n            {\n                _1937 = _1886.y <= _1892.y;\n            }\n            else\n            {\n                _1937 = _1929;\n            }\n            vec2 _1939;\n            if (_1937)\n            {\n                vec2 _1945 = fa_fx_upp * 0.5;\n                _1939 = clamp(_1911, lo + _1945, hi - _1945);\n            }\n            else\n            {\n                _1939 = _1911;\n            }\n            p = _1939;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _693 = fa_linear_to_srgb(param);\n        c = _693;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _701 = fa_srgb_to_linear(param_1);\n            c = _701;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1961 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _1961.x);\n    }\n    vec3 param = _1961.xyz;\n    float param_1 = xform.y;\n    vec3 _1975 = fa_tex_fix(param, param_1);\n    return vec4(_1975, _1961.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1987 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1993 = _1987.x;\n    bool _1995 = p.x >= (fa_fx_lo.x - _1993);\n    bool _2006;\n    if (_1995)\n    {\n        _2006 = p.y >= (fa_fx_lo.y - _1987.y);\n    }\n    else\n    {\n        _2006 = _1995;\n    }\n    bool _2017;\n    if (_2006)\n    {\n        _2017 = p.x <= (fa_fx_hi.x + _1993);\n    }\n    else\n    {\n        _2017 = _2006;\n    }\n    bool _2028;\n    if (_2017)\n    {\n        _2028 = p.y <= (fa_fx_hi.y + _1987.y);\n    }\n    else\n    {\n        _2028 = _2017;\n    }\n    return _2028;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _738 = fa_srgb_to_linear(param);\n        c = _738;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _2042;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _2048 = fa_linear_to_srgb(param);\n            _2042 = _2048;\n        }\n        else\n        {\n            _2042 = c;\n        }\n        vec3 res = c;\n        int _2061 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2061; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2085 = fa_fx_texel(param_2);\n            vec3 param_3 = _2085.xyz;\n            vec3 _2100 = scene_rgb(param_3);\n            res = mix(res, _2100, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2042, fa_fx_texel(param_1).xyz))) * _2085.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4680 = t;\n        _4680.w = 0.0;\n        t = _4680;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2170 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2174 = fa_fx_p - _2170;\n        vec2 param_2 = _2174;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2180 = fa_fx_p + _2170;\n        vec2 param_3 = _2180;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2174;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4682 = tr;\n            _4682.w = 0.0;\n            tr = _4682;\n        }\n        vec2 param_5 = _2180;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4684 = tb;\n            _4684.w = 0.0;\n            tb = _4684;\n        }\n        float _2209 = max(t.w, max(tr.w, tb.w));\n        vec3 _2230;\n        if (_2209 > 9.9999997473787516355514526367188e-06)\n        {\n            _2230 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2209);\n        }\n        else\n        {\n            _2230 = t.xyz;\n        }\n        t = vec4(_2230, _2209);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2253 = fa_fx_recolor(param_6);\n        vec4 _4695 = t;\n        _4695.x = _2253.x;\n        _4695.y = _2253.y;\n        _4695.z = _2253.z;\n        t = _4695;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _712 = texture(tex_smp, p);\n    vec3 param = _712.xyz;\n    float param_1 = xform.y;\n    vec3 _722 = fa_tex_fix(param, param_1);\n    return vec4(_722, _712.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2265;\n    if (fa_fx_v > 0.5)\n    {\n        _2265 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2265 = tex_color(param);\n    }\n    return _2265;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3088 = (world_xy * quad_fs_params[99].xy) + quad_fs_params[99].zw;\n    vec4 _3095 = textureLod(fx_gi_tex_light_smp, _3088, 0.0);\n    float _3098 = _3088.x;\n    bool _3099 = _3098 >= 0.0;\n    bool _3105;\n    if (_3099)\n    {\n        _3105 = _3088.y >= 0.0;\n    }\n    else\n    {\n        _3105 = _3099;\n    }\n    bool _3111;\n    if (_3105)\n    {\n        _3111 = _3098 <= 1.0;\n    }\n    else\n    {\n        _3111 = _3105;\n    }\n    bool _3117;\n    if (_3111)\n    {\n        _3117 = _3088.y <= 1.0;\n    }\n    else\n    {\n        _3117 = _3111;\n    }\n    bool _3124;\n    if (_3117)\n    {\n        _3124 = _3095.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3124 = _3117;\n    }\n    vec3 _3125;\n    if (_3124)\n    {\n        _3125 = (_3095.xyz / vec3(_3095.w)) * quad_fs_params[100].x;\n    }\n    else\n    {\n        _3125 = vec3(0.0);\n    }\n    return _3125;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _203 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_203.x * 255.0) + 0.5) * 256.0) + floor((_203.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _305 = floor(tt);\n    float _315 = _305 - (1024.0 * floor(_305 * 0.0009765625));\n    float _318 = _315 + 1.0;\n    float i1 = _318;\n    if (_318 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _315;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _305);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _355 = length(d);\n    float result = 1.0;\n    if (_355 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _366 = atan(d.y, d.x);\n        float a = _366;\n        float _369;\n        if (_366 < 0.0)\n        {\n            _369 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _369 = a;\n        }\n        a = _369;\n        float _379 = _369 * 162.9746551513671875;\n        float _388 = min((size * 10.0) / _355, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _414 = floor(_379 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _388));\n            float param = v;\n            float param_1 = _414 - (1024.0 * floor(_414 * 0.0009765625));\n            float _428 = shadow_texel(param, param_1) * radius;\n            if (_428 < _355)\n            {\n                sum += _428;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _460 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _355)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _478 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _484 = 1.0 - (0.800000011920928955078125 * abs(_478));\n                float param_2 = v;\n                float param_3 = _379 + (_478 * _460);\n                float param_4 = _355;\n                float param_5 = radius;\n                acc += (_484 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _484;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _227 = length(d);\n    if (_227 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _240 = atan(d.y, d.x);\n    float a = _240;\n    float _243;\n    if (_240 < 0.0)\n    {\n        _243 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _243 = a;\n    }\n    a = _243;\n    float _255 = _243 * 162.9746551513671875;\n    float _260 = min(floor(_255), 1023.0);\n    float _267 = _260 + 1.0;\n    float i1 = _267;\n    if (_267 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _260;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _227) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _227) + 0.5, 0.0, 1.0), _255 - _260);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _565 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _569 = _565.x + 0.5;\n    vec2 c = vec2(_569, 0.5 - _565.y);\n    bool _577 = _569 >= 0.0;\n    bool _583;\n    if (_577)\n    {\n        _583 = c.x <= 1.0;\n    }\n    else\n    {\n        _583 = _577;\n    }\n    bool _589;\n    if (_583)\n    {\n        _589 = c.y >= 0.0;\n    }\n    else\n    {\n        _589 = _583;\n    }\n    bool _595;\n    if (_589)\n    {\n        _595 = c.y <= 1.0;\n    }\n    else\n    {\n        _595 = _589;\n    }\n    vec2 _597 = c;\n    vec2 _602 = clamp(_597, vec2(0.001953125), vec2(0.998046875));\n    c = _602;\n    return vec3(cell.x + (_602.x * cell.w), cell.y + (_602.y * cell.z), float(_595));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 63].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 63];\n    vec4 param_1 = quad_fs_params[i * 1 + 79];\n    vec2 param_2 = d;\n    vec3 _3063 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _3063.xy, 0.0);\n    return cookie_value(param_3) * _3063.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3147 = quad_fs_params[0].y > 0.5;\n    if (_3147)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3183 = fa_tex_fix(param, param_1);\n        vec3 _3186 = (_3183 * 2.0) - vec3(1.0);\n        float _3193 = cos(params.y);\n        float _3195 = sin(params.y);\n        n = normalize(vec3((vec2(_3193, _3195) * _3186.x) + ((vec2(-_3195, _3193) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3186.y), max(_3186.z, 0.0500000007450580596923828125)));\n    }\n    bool _3228 = !_3147;\n    bool _3234;\n    if (_3228)\n    {\n        _3234 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3234 = _3228;\n    }\n    vec3 _3237;\n    if (_3234)\n    {\n        _3237 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3237 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3237;\n    if (quad_fs_params[100].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3262;\n    if (_3234)\n    {\n        _3262 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3262 = _3234;\n    }\n    if (_3262)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3388;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3299;\n        if (!_3234)\n        {\n            _3299 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3299 = _3234;\n        }\n        if (_3299)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3325 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3325) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3344 = vec3(_3325, quad_fs_params[i * 1 + 5].z);\n            l = _3344 / vec3(max(length(_3344), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3325;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3325;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3147)\n        {\n            _3388 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3388 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3388));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3646 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3650 = uv * _3646;\n    float _3656 = _3646.x;\n    float _3658 = _3646.y;\n    float _3660 = clamp(shape_rs.x, 0.0, min(_3656, _3658));\n    vec2 _3671 = (abs(_3650) - _3646) + vec2(_3660);\n    float d = (length(max(_3671, vec2(0.0))) + min(max(_3671.x, _3671.y), 0.0)) - _3660;\n    float ax = params.y;\n    bool _3692 = params.y > 15.0;\n    if (_3692)\n    {\n        ax -= 20.0;\n    }\n    float _3703;\n    if (ax <= (-1.5))\n    {\n        _3703 = (-2.0) - ax;\n    }\n    else\n    {\n        _3703 = 0.0;\n    }\n    if (_3703 > 0.0)\n    {\n        float _3717 = _3703 * 0.5;\n        d = abs(d + _3717) - _3717;\n    }\n    float _3725 = fwidth(d);\n    float _3726 = max(_3725, 9.9999997473787516355514526367188e-05);\n    float _3736 = clamp(0.5 - (d / max(shape_rs.y, _3726)), 0.0, 1.0);\n    float _3741;\n    if (shape_rs.y > _3726)\n    {\n        _3741 = (_3736 * _3736) * (3.0 - (2.0 * _3736));\n    }\n    else\n    {\n        _3741 = _3736;\n    }\n    vec4 c = color;\n    bool _3761 = (_3703 <= 0.0) && (ax > (-0.5));\n    if (_3761)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3775 = cos(ax);\n            float _3777 = sin(ax);\n            g = ((dot(_3650, vec2(_3775, _3777)) / max((abs(_3775) * _3656) + (abs(_3777) * _3658), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3692)\n        {\n            vec4 _3820 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3820;\n            vec3 param = _3820.xyz;\n            float param_1 = xform.y;\n            vec3 _3827 = fa_tex_fix(param, param_1);\n            vec4 _4760 = c;\n            _4760.x = _3827.x;\n            _4760.y = _3827.y;\n            _4760.z = _3827.z;\n            c = _4760;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3839 = scene_rgb(param_2);\n            vec4 _3864 = mix(vec4(color.xyz * color.w, color.w), vec4(_3839 * color2.w, color2.w), vec4(g));\n            float _3866 = _3864.w;\n            vec3 _3868;\n            if (_3866 > 9.9999997473787516355514526367188e-06)\n            {\n                _3868 = _3864.xyz / vec3(_3866);\n            }\n            else\n            {\n                _3868 = color.xyz;\n            }\n            c = vec4(_3868, _3866);\n        }\n    }\n    vec4 _4769 = c;\n    _4769.w = _4769.w * _3741;\n    c = _4769;\n    if (_3761 || (shape_rs.y > 0.0))\n    {\n        float _3909 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3918 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3918 + vec3(_3909 * 0.0039215688593685626983642578125);\n            vec3 _3924 = fa_srgb_to_linear(param_4);\n            vec4 _4772 = c;\n            _4772.x = _3924.x;\n            _4772.y = _3924.y;\n            _4772.z = _3924.z;\n            c = _4772;\n        }\n        else\n        {\n            vec4 _3934 = c;\n            vec3 _3937 = _3934.xyz + vec3(_3909 * 0.0039215688593685626983642578125);\n            vec4 _4779 = _3934;\n            _4779.x = _3937.x;\n            _4779.y = _3937.y;\n            _4779.z = _3937.z;\n            c = _4779;\n        }\n        vec4 _4784 = c;\n        _4784.w = clamp(_4784.w + ((_3909 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4784.w)), 0.0, 1.0);\n        c = _4784;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3425 = vec2(quad_fs_params[62].x, 0.0);\n    vec4 _3429 = textureGrad(tex_smp, fa_fx_p - _3425, fa_fx_ddx, fa_fx_ddy);\n    float _3430 = _3429.w;\n    vec4 _3442 = textureGrad(tex_smp, fa_fx_p + _3425, fa_fx_ddx, fa_fx_ddy);\n    float _3443 = _3442.w;\n    vec2 _3451 = vec2(0.0, quad_fs_params[62].y);\n    vec4 _3455 = textureGrad(tex_smp, fa_fx_p - _3451, fa_fx_ddx, fa_fx_ddy);\n    float _3456 = _3455.w;\n    vec4 _3468 = textureGrad(tex_smp, fa_fx_p + _3451, fa_fx_ddx, fa_fx_ddy);\n    float _3469 = _3468.w;\n    float _3484 = _3430 - _3443;\n    float _3487 = _3469 - _3456;\n    float _3497 = cos(params.y);\n    float _3499 = sin(params.y);\n    vec2 _3525 = ((vec2(_3497, _3499) * _3484) + ((vec2(-_3499, _3497) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3487)) / vec2(max(length(vec2(_3484, _3487)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3571 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3574 = length(_3571);\n            att = pow(clamp(1.0 - (_3574 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3571 / vec2(max(_3574, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3571;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3571;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3525, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[61].xyz) * (a0 * (1.0 - min(min(_3430, _3443), min(_3456, _3469))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _802 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _806 = _802.y;\n    return vec2(_802.x, mix(_806, 1.0 - _806, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _842 = base_mode < 0.5;\n    bool _853;\n    if (!_842)\n    {\n        _853 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _853 = _842;\n    }\n    float _854;\n    if (_853)\n    {\n        _854 = shape_half.x;\n    }\n    else\n    {\n        _854 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _854);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_scene_color(vec2 uv_1)\n{\n    if (quad_fs_params[95].x <= 0.0)\n    {\n        return vec4(0.0);\n    }\n    vec2 _771 = (uv_1 * quad_fs_params[95].xy) + quad_fs_params[95].zw;\n    float _773 = _771.y;\n    _771.y = mix(_773, 1.0 - _773, quad_fs_params[58].z);\n    return textureLod(fa_scene_tex_light_smp, clamp(_771, vec2(0.0), vec2(1.0)), 0.0);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec2 param = i.screen_uv + (vec2(fa_material[1].x + fa_material[3].x, 0.0) * quad_fs_params[58].xy);\n    s.color = vec4(mix(fa_scene_color(param).xyz, fa_material[4].xyz, vec3(fa_material[4].w)), 1.0);\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _953 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _958;\n    if (fa_fx_glyph)\n    {\n        _958 = _953.x;\n    }\n    else\n    {\n        _958 = _953.w;\n    }\n    bool _971 = p.x >= lo.x;\n    bool _979;\n    if (_971)\n    {\n        _979 = p.y >= lo.y;\n    }\n    else\n    {\n        _979 = _971;\n    }\n    bool _987;\n    if (_979)\n    {\n        _987 = p.x <= hi.x;\n    }\n    else\n    {\n        _987 = _979;\n    }\n    bool _995;\n    if (_987)\n    {\n        _995 = p.y <= hi.y;\n    }\n    else\n    {\n        _995 = _987;\n    }\n    return _995 ? _958 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1219 = floor(p);\n    vec2 _1222 = fract(p);\n    vec2 _1231 = (_1222 * _1222) * (vec2(3.0) - (_1222 * 2.0));\n    vec2 param = _1219;\n    vec2 param_1 = _1219 + vec2(1.0, 0.0);\n    float _1242 = _1231.x;\n    vec2 param_2 = _1219 + vec2(0.0, 1.0);\n    vec2 param_3 = _1219 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1242), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1242), _1231.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _1004 = float((i % 3) - 1);\n    vec2 d = vec2(_1004, float((i / 3) - 1));\n    bool _1012 = _1004 != 0.0;\n    bool _1018;\n    if (_1012)\n    {\n        _1018 = d.y != 0.0;\n    }\n    else\n    {\n        _1018 = _1012;\n    }\n    if (_1018 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1048;\n    float _1099;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _1048 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _1048 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1048;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1048) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1097 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1099 = min(m, _1097);\n            }\n            else\n            {\n                _1099 = max(m, _1097);\n            }\n            m = _1099;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1120 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1136 = (radius * float(k)) / _1120;\n        float _1143 = 1.0 - (float(k - 1) / _1120);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1136) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1143 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1120 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2289 = fa_fx_p - fa_fx_lo;\n    vec2 _2294 = _2289 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2298 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2299 = fa_fx_lo - _2298;\n    vec2 _2304 = fa_fx_hi + _2298;\n    bool _2310 = fa_fx_p.x >= _2299.x;\n    bool _2318;\n    if (_2310)\n    {\n        _2318 = fa_fx_p.y >= _2299.y;\n    }\n    else\n    {\n        _2318 = _2310;\n    }\n    bool _2326;\n    if (_2318)\n    {\n        _2326 = fa_fx_p.x <= _2304.x;\n    }\n    else\n    {\n        _2326 = _2318;\n    }\n    bool _2334;\n    if (_2326)\n    {\n        _2334 = fa_fx_p.y <= _2304.y;\n    }\n    else\n    {\n        _2334 = _2326;\n    }\n    bool inside = _2334;\n    bool _2336 = !_2334;\n    bool _2342;\n    if (_2336)\n    {\n        _2342 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2342 = _2336;\n    }\n    if (_2342)\n    {\n        vec2 _2349 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2349;\n        bool _2354 = fa_fx_in(param);\n        bool _2363;\n        if (!_2354)\n        {\n            vec2 param_1 = fa_fx_p + _2349;\n            _2363 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2363 = _2354;\n        }\n        inside = _2363;\n    }\n    float _2366;\n    if (inside)\n    {\n        _2366 = c.w;\n    }\n    else\n    {\n        _2366 = 0.0;\n    }\n    float alpha = _2366;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2299;\n    vec2 param_4 = _2304;\n    float _2383 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2289) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2426 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2433 = smoothstep(_2426, _2426 + 0.0199999995529651641845703125, n);\n        float _2437 = _2426 + fa_fx_dis_b.x;\n        alpha *= _2433;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2457 = scene_rgb(param_6);\n        rgb = mix(rgb, _2457, vec3(((1.0 - smoothstep(_2437, _2437 + 0.0199999995529651641845703125, n)) * _2433) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2496 = ((dot(_2294 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2507 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2513 = smoothstep(_2507, _2507 + 0.0199999995529651641845703125, _2496);\n        float _2517 = _2507 + fa_fx_burn_c.x;\n        alpha *= _2513;\n        vec3 _2557 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2561 = scene_rgb(param_7);\n        vec3 _2564 = mix(_2557, _2561, vec3((((1.0 - smoothstep(_2517, _2517 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2496)) * _2513) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2564;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2569 = scene_rgb(param_8);\n        rgb = mix(_2564, _2569, vec3(((1.0 - smoothstep(_2517, _2517 + 0.0199999995529651641845703125, _2496)) * _2513) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2590 = cos(fa_fx_grad_b.w);\n            float _2593 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2294 - vec2(0.5), vec2(_2590, _2593)) / ((abs(_2590) + abs(_2593)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2621 = scene_rgb(param_9);\n            rgb = mix(rgb, _2621, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2656 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2672 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2672 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2656))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2656), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2299;\n            vec2 param_14 = _2304;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2731 = scene_rgb(param_19);\n            rgb = mix(rgb, _2731, vec3((_2383 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _2750 = scene_rgb(param_20);\n            rgb = mix(rgb, _2750, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2783 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _2788 = 0.5 * _2783;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _2806 = scene_rgb(param_21);\n            rgb = mix(rgb, _2806, vec3((1.0 - smoothstep(0.0, _2788, abs(((dot(_2294 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2783, 1.0 + _2788, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _2822 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2840 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _2844 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _2844;\n            vec2 param_23 = _2299;\n            vec2 param_24 = _2304;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2840; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _2844 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2299;\n                vec2 param_29 = _2304;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2896 = ((s / (2.0 + float(_2840))) * fa_fx_shad_a.w) * _2822;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _2900 = scene_rgb(param_30);\n            acc = vec4(_2900 * _2896, _2896);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2299;\n            vec2 param_33 = _2304;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _2936 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2822;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _2940 = scene_rgb(param_37);\n            acc = vec4(_2940 * _2936, _2936) + (acc * (1.0 - _2936));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2299;\n            vec2 param_40 = _2304;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _2985 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2383)) * fa_fx_outl_a.w) * _2822;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _2989 = scene_rgb(param_45);\n            acc = vec4(_2989 * _2985, _2985) + (acc * (1.0 - _2985));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _3014 = acc;\n    vec4 _3018 = vec4(rgb * alpha, alpha) + (_3014 * (1.0 - alpha));\n    acc = _3018;\n    vec3 _3022;\n    if (_3018.w > 9.9999997473787516355514526367188e-06)\n    {\n        _3022 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _3022 = rgb;\n    }\n    return vec4(_3022, acc.w);\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3963 = fa_fx_v > 0.5;\n    if (_3963)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3975 = params.x > 31.5;\n    if (_3975)\n    {\n        mode -= 32.0;\n    }\n    float _3983 = mode;\n    bool _3985 = _3983 > 15.5;\n    if (_3985)\n    {\n        mode -= 16.0;\n    }\n    float _3993 = mode;\n    bool _3995 = _3993 > 7.5;\n    if (_3995)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3985)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3985)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _4053 = fa_fx_color();\n                vec4 _4055 = _4053 * color;\n                vec4 param_4 = _4055;\n                float param_5 = mode;\n                float _4062 = _4055.w;\n                frag_color = vec4(lit_color(param_4, param_5), _4062);\n                if (quad_fs_params[61].w > 0.5)\n                {\n                    float param_6 = _4062;\n                    float param_7 = mode;\n                    vec4 _4078 = frag_color;\n                    vec3 _4080 = _4078.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4080.x;\n                    frag_color.y = _4080.y;\n                    frag_color.z = _4080.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_3963)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4102 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4106 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4106 * _4102.xyz, color.w * _4102.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4138 = length(uv);\n                    float _4141 = fwidth(_4138);\n                    float _4142 = max(_4141, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4138) / _4142) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4138) / _4142) + 0.5, 0.0, 1.0) * clamp(((_4138 - params.y) / _4142) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4182 = clamp(1.0 - _4138, 0.0, 1.0);\n                            cov = (_4182 * _4182) * (3.0 - (2.0 * _4182));\n                        }\n                    }\n                    vec3 _4191;\n                    if (_3985)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4191 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4191 = color.xyz;\n                    }\n                    frag_color = vec4(_4191, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[59].w > 0.5)\n    {\n        vec3 e = quad_fs_params[59].xyz;\n        if (quad_fs_params[59].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[60].xy) + quad_fs_params[60].zw, fa_fx_ddx * quad_fs_params[60].xy, fa_fx_ddy * quad_fs_params[60].xy).xyz;\n            float param_12 = quad_fs_params[59].w - 2.0;\n            vec3 _4255 = fa_tex_fix(param_11, param_12);\n            e *= _4255;\n        }\n        vec4 _4259 = frag_color;\n        vec3 _4261 = _4259.xyz + e;\n        frag_color.x = _4261.x;\n        frag_color.y = _4261.y;\n        frag_color.z = _4261.z;\n    }\n    float param_13 = mode;\n    QuadInput _4271 = fa_quad_input(param_13);\n    vec4 _4594 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(fa_fx_p, _4271.color, _4271.world_pos, _4271.screen_uv, _4271.time, _4271.mode, _4271.custom, _4271.life);\n    QuadSurface param_15 = QuadSurface(_4594);\n    fragment(param_14, param_15);\n    _4594 = param_15.color;\n    frag_color = param_15.color;\n    if (_3963)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3975)\n    {\n        vec4 _4296 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4301 = scene_rgb(param_17);\n        vec3 _4305 = mix(_4296.xyz, _4301, vec3(color2.w));\n        frag_color.x = _4305.x;\n        frag_color.y = _4305.y;\n        frag_color.z = _4305.z;\n    }\n    if (_3995)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4328 = quad_fs_params[53].w > 0.0;\n    bool _4336;\n    if (!_4328)\n    {\n        _4336 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4336 = _4328;\n    }\n    if (_4336)\n    {\n        vec3 _4349 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4355 = dot(_4349, quad_fs_params[55].xyz);\n        bool _4359 = quad_fs_params[55].w > 0.5;\n        float _4360;\n        if (_4359)\n        {\n            _4360 = _4355;\n        }\n        else\n        {\n            _4360 = length(_4349);\n        }\n        float _4372 = _4360 - quad_fs_params[54].x;\n        if (_4372 > 0.0)\n        {\n            float _4381 = quad_fs_params[53].w * _4372;\n            float tau = _4381 * _4381;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4397;\n                if (_4359)\n                {\n                    _4397 = world_xy.y - (quad_fs_params[55].y * _4355);\n                }\n                else\n                {\n                    _4397 = quad_fs_params[56].y;\n                }\n                float _4418 = mix(_4397, world_xy.y, clamp(quad_fs_params[54].x / _4360, 0.0, 1.0));\n                float _4422 = world_xy.y - _4418;\n                float _4427 = _4418 - quad_fs_params[54].z;\n                float _4432 = world_xy.y - quad_fs_params[54].z;\n                bool _4435 = _4427 <= 0.0;\n                bool _4436 = !_4435;\n                bool _4442;\n                if (_4436)\n                {\n                    _4442 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4442 = _4435;\n                }\n                float _4443;\n                if (_4442)\n                {\n                    _4443 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4443 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4427, 80.0));\n                }\n                bool _4470;\n                if (_4436)\n                {\n                    _4470 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4470 = _4435;\n                }\n                float _4471;\n                if (_4470)\n                {\n                    _4471 = quad_fs_params[54].y * _4427;\n                }\n                else\n                {\n                    _4471 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4427, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4496 = _4432 <= 0.0;\n                bool _4503;\n                if (!_4496)\n                {\n                    _4503 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4503 = _4496;\n                }\n                float _4504;\n                if (_4503)\n                {\n                    _4504 = quad_fs_params[54].y * _4432;\n                }\n                else\n                {\n                    _4504 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4432, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4531;\n                if (abs(_4422) < 0.001000000047497451305389404296875)\n                {\n                    _4531 = _4443;\n                }\n                else\n                {\n                    _4531 = (_4504 - _4471) / _4422;\n                }\n                tau += (_4372 * max(_4531, 0.0));\n            }\n            vec4 _4554 = frag_color;\n            vec3 _4562 = mix(_4554.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4562.x;\n            frag_color.y = _4562.y;\n            frag_color.z = _4562.z;\n        }\n    }\n}\n\n",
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
            "inst_name": "_751",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[101];\nuniform vec4 fa_material[8];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D fa_scene_tex_light_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _106 = fa_linear_to_srgb(param);\n        c = _106;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _115 = fa_srgb_to_linear(param_1);\n            c = _115;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _191 = gl_FragCoord.xy * quad_fs_params[58].xy;\n    float _195 = _191.y;\n    return vec2(_191.x, mix(_195, 1.0 - _195, quad_fs_params[58].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _235 = base_mode < 0.5;\n    bool _246;\n    if (!_235)\n    {\n        _246 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _246 = _235;\n    }\n    float _247;\n    if (_246)\n    {\n        _247 = shape_half.x;\n    }\n    else\n    {\n        _247 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _247);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_scene_color(vec2 uv_1)\n{\n    if (quad_fs_params[95].x <= 0.0)\n    {\n        return vec4(0.0);\n    }\n    vec2 _152 = (uv_1 * quad_fs_params[95].xy) + quad_fs_params[95].zw;\n    float _155 = _152.y;\n    _152.y = mix(_155, 1.0 - _155, quad_fs_params[58].z);\n    return textureLod(fa_scene_tex_light_smp, clamp(_152, vec2(0.0), vec2(1.0)), 0.0);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec2 param = i.screen_uv + (vec2(fa_material[1].x + fa_material[3].x, 0.0) * quad_fs_params[58].xy);\n    s.color = vec4(mix(fa_scene_color(param).xyz, fa_material[4].xyz, vec3(fa_material[4].w)), 1.0);\n}\n\nvoid main()\n{\n    vec4 _330 = texture(tex_smp, uv);\n    vec3 param = _330.xyz;\n    float param_1 = xform.y;\n    vec3 _341 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_341, _330.w) * color;\n    float param_2 = 0.0;\n    vec4 _395 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_395);\n    fragment(param_3, param_4);\n    _395 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "inst_name": "_130",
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
