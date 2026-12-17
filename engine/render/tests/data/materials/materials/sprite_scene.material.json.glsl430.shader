{
  "format": "factoria.shader/1",
  "engine": "0.66.0",
  "template": "f78722a69f0cd603ead2cf49f01dae5492ac6ea0d7c99a1cfbcdc1394eb0a5a7",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[103];\nuniform vec4 fa_material[3];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 8) uniform sampler2D fa_scene_tex_light_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1164 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1174 = _1164 + vec3(dot(_1164, _1164.yzx + vec3(33.3300018310546875)));\n    return fract((_1174.x + _1174.y) * _1174.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1258 = int(fa_fx_v + 0.5);\n    int t = _1258;\n    int param = _1258;\n    vec4 _1262 = fa_fx_texel(param);\n    vec4 h0 = _1262;\n    fa_fx_glyph = _1262.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1288 = t;\n        int _1289 = _1288 + int(h0.x - 0.5);\n        t = _1289;\n        int param_2 = _1289;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1297 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1302 = fa_fx_texel(param_4);\n    t += 3;\n    int _1309 = int(h0.x + 0.5);\n    fa_fx_mask = _1309;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1302.xy;\n    vec2 cell = gcell;\n    vec2 _1324;\n    if (fa_fx_glyph)\n    {\n        _1324 = gframe.xy;\n    }\n    else\n    {\n        _1324 = _1297.xy;\n    }\n    vec2 lo = _1324;\n    vec2 _1335;\n    if (fa_fx_glyph)\n    {\n        _1335 = gframe.zw;\n    }\n    else\n    {\n        _1335 = _1297.zw;\n    }\n    vec2 hi = _1335;\n    if (h0.y > 0.5)\n    {\n        vec2 _1351 = _1297.xy;\n        vec2 _1354 = _1297.zw;\n        vec2 _1358 = floor(((uv - _1351) / _1354) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1358;\n        vec2 _1365 = _1351 + (_1358 * _1354);\n        lo = _1365;\n        hi = _1365 + _1302.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1309 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1309 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1309 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1309 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1309 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1309 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1309 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1309 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1513 = (_1309 & 256) != 0;\n    if (_1513)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1309 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1537 = (_1309 & 1024) != 0;\n    if (_1537)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1549 = (_1309 & 2048) != 0;\n    if (_1549)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1561 = (_1309 & 4096) != 0;\n    if (_1561)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1309 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1309 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1309 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1309 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1640 = (_1309 & 131072) != 0;\n    if (_1640)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1309 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1669 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1549)\n        {\n            float _1683 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1688 = (lo + hi) * 0.5;\n            p = _1688 + ((p - _1688) * vec2(1.0 / _1683, _1683));\n        }\n        if (_1640)\n        {\n            float _1708;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1708 = 1.0 - _1669.y;\n            }\n            else\n            {\n                _1708 = _1669.y;\n            }\n            float _1718 = clamp(_1708, 0.0, 1.0);\n            vec2 _4626 = p;\n            _4626.x = _4626.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1718) * _1718) * fa_fx_upp.x);\n            p = _4626;\n        }\n        if (_1537)\n        {\n            vec2 _1752 = (p - lo) / fa_fx_upp;\n            float _1757 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1761 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_1752.y * _1757) + _1761), fa_fx_wave.y * sin((_1752.x * _1757) + _1761)) * fa_fx_upp);\n        }\n        if (_1513)\n        {\n            float _1806 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_1806, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_1806 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4635 = p;\n                _4635.x = _4635.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4635;\n            }\n        }\n        if (_1561)\n        {\n            vec2 _1855 = (p - lo) / fa_fx_upp;\n            vec2 _1861 = (hi - lo) / fa_fx_upp;\n            vec2 _1880 = lo + ((floor((floor(_1855 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1883 = _1855.x;\n            bool _1884 = _1883 >= 0.0;\n            bool _1890;\n            if (_1884)\n            {\n                _1890 = _1855.y >= 0.0;\n            }\n            else\n            {\n                _1890 = _1884;\n            }\n            bool _1898;\n            if (_1890)\n            {\n                _1898 = _1883 <= _1861.x;\n            }\n            else\n            {\n                _1898 = _1890;\n            }\n            bool _1906;\n            if (_1898)\n            {\n                _1906 = _1855.y <= _1861.y;\n            }\n            else\n            {\n                _1906 = _1898;\n            }\n            vec2 _1908;\n            if (_1906)\n            {\n                vec2 _1914 = fa_fx_upp * 0.5;\n                _1908 = clamp(_1880, lo + _1914, hi - _1914);\n            }\n            else\n            {\n                _1908 = _1880;\n            }\n            p = _1908;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _693 = fa_linear_to_srgb(param);\n        c = _693;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _701 = fa_srgb_to_linear(param_1);\n            c = _701;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1930 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _1930.x);\n    }\n    vec3 param = _1930.xyz;\n    float param_1 = xform.y;\n    vec3 _1944 = fa_tex_fix(param, param_1);\n    return vec4(_1944, _1930.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1956 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1962 = _1956.x;\n    bool _1964 = p.x >= (fa_fx_lo.x - _1962);\n    bool _1975;\n    if (_1964)\n    {\n        _1975 = p.y >= (fa_fx_lo.y - _1956.y);\n    }\n    else\n    {\n        _1975 = _1964;\n    }\n    bool _1986;\n    if (_1975)\n    {\n        _1986 = p.x <= (fa_fx_hi.x + _1962);\n    }\n    else\n    {\n        _1986 = _1975;\n    }\n    bool _1997;\n    if (_1986)\n    {\n        _1997 = p.y <= (fa_fx_hi.y + _1956.y);\n    }\n    else\n    {\n        _1997 = _1986;\n    }\n    return _1997;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _738 = fa_srgb_to_linear(param);\n        c = _738;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _2011;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _2017 = fa_linear_to_srgb(param);\n            _2011 = _2017;\n        }\n        else\n        {\n            _2011 = c;\n        }\n        vec3 res = c;\n        int _2030 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2030; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2054 = fa_fx_texel(param_2);\n            vec3 param_3 = _2054.xyz;\n            vec3 _2069 = scene_rgb(param_3);\n            res = mix(res, _2069, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2011, fa_fx_texel(param_1).xyz))) * _2054.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4651 = t;\n        _4651.w = 0.0;\n        t = _4651;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2139 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2143 = fa_fx_p - _2139;\n        vec2 param_2 = _2143;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2149 = fa_fx_p + _2139;\n        vec2 param_3 = _2149;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2143;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4653 = tr;\n            _4653.w = 0.0;\n            tr = _4653;\n        }\n        vec2 param_5 = _2149;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4655 = tb;\n            _4655.w = 0.0;\n            tb = _4655;\n        }\n        float _2178 = max(t.w, max(tr.w, tb.w));\n        vec3 _2199;\n        if (_2178 > 9.9999997473787516355514526367188e-06)\n        {\n            _2199 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2178);\n        }\n        else\n        {\n            _2199 = t.xyz;\n        }\n        t = vec4(_2199, _2178);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2222 = fa_fx_recolor(param_6);\n        vec4 _4666 = t;\n        _4666.x = _2222.x;\n        _4666.y = _2222.y;\n        _4666.z = _2222.z;\n        t = _4666;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _712 = texture(tex_smp, p);\n    vec3 param = _712.xyz;\n    float param_1 = xform.y;\n    vec3 _722 = fa_tex_fix(param, param_1);\n    return vec4(_722, _712.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2234;\n    if (fa_fx_v > 0.5)\n    {\n        _2234 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2234 = tex_color(param);\n    }\n    return _2234;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3057 = (world_xy * quad_fs_params[101].xy) + quad_fs_params[101].zw;\n    vec4 _3064 = textureLod(fx_gi_tex_light_smp, _3057, 0.0);\n    float _3067 = _3057.x;\n    bool _3068 = _3067 >= 0.0;\n    bool _3074;\n    if (_3068)\n    {\n        _3074 = _3057.y >= 0.0;\n    }\n    else\n    {\n        _3074 = _3068;\n    }\n    bool _3080;\n    if (_3074)\n    {\n        _3080 = _3067 <= 1.0;\n    }\n    else\n    {\n        _3080 = _3074;\n    }\n    bool _3086;\n    if (_3080)\n    {\n        _3086 = _3057.y <= 1.0;\n    }\n    else\n    {\n        _3086 = _3080;\n    }\n    bool _3093;\n    if (_3086)\n    {\n        _3093 = _3064.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3093 = _3086;\n    }\n    vec3 _3094;\n    if (_3093)\n    {\n        _3094 = (_3064.xyz / vec3(_3064.w)) * quad_fs_params[102].x;\n    }\n    else\n    {\n        _3094 = vec3(0.0);\n    }\n    return _3094;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _203 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_203.x * 255.0) + 0.5) * 256.0) + floor((_203.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _305 = floor(tt);\n    float _315 = _305 - (1024.0 * floor(_305 * 0.0009765625));\n    float _318 = _315 + 1.0;\n    float i1 = _318;\n    if (_318 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _315;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _305);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _355 = length(d);\n    float result = 1.0;\n    if (_355 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _366 = atan(d.y, d.x);\n        float a = _366;\n        float _369;\n        if (_366 < 0.0)\n        {\n            _369 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _369 = a;\n        }\n        a = _369;\n        float _379 = _369 * 162.9746551513671875;\n        float _388 = min((size * 10.0) / _355, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _414 = floor(_379 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _388));\n            float param = v;\n            float param_1 = _414 - (1024.0 * floor(_414 * 0.0009765625));\n            float _428 = shadow_texel(param, param_1) * radius;\n            if (_428 < _355)\n            {\n                sum += _428;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _460 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _355)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _478 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _484 = 1.0 - (0.800000011920928955078125 * abs(_478));\n                float param_2 = v;\n                float param_3 = _379 + (_478 * _460);\n                float param_4 = _355;\n                float param_5 = radius;\n                acc += (_484 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _484;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _227 = length(d);\n    if (_227 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _240 = atan(d.y, d.x);\n    float a = _240;\n    float _243;\n    if (_240 < 0.0)\n    {\n        _243 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _243 = a;\n    }\n    a = _243;\n    float _255 = _243 * 162.9746551513671875;\n    float _260 = min(floor(_255), 1023.0);\n    float _267 = _260 + 1.0;\n    float i1 = _267;\n    if (_267 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _260;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _227) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _227) + 0.5, 0.0, 1.0), _255 - _260);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _565 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _569 = _565.x + 0.5;\n    vec2 c = vec2(_569, 0.5 - _565.y);\n    bool _577 = _569 >= 0.0;\n    bool _583;\n    if (_577)\n    {\n        _583 = c.x <= 1.0;\n    }\n    else\n    {\n        _583 = _577;\n    }\n    bool _589;\n    if (_583)\n    {\n        _589 = c.y >= 0.0;\n    }\n    else\n    {\n        _589 = _583;\n    }\n    bool _595;\n    if (_589)\n    {\n        _595 = c.y <= 1.0;\n    }\n    else\n    {\n        _595 = _589;\n    }\n    vec2 _597 = c;\n    vec2 _602 = clamp(_597, vec2(0.001953125), vec2(0.998046875));\n    c = _602;\n    return vec3(cell.x + (_602.x * cell.w), cell.y + (_602.y * cell.z), float(_595));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 65].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 65];\n    vec4 param_1 = quad_fs_params[i * 1 + 81];\n    vec2 param_2 = d;\n    vec3 _3032 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _3032.xy, 0.0);\n    return cookie_value(param_3) * _3032.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3116 = quad_fs_params[0].y > 0.5;\n    if (_3116)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3152 = fa_tex_fix(param, param_1);\n        vec3 _3155 = (_3152 * 2.0) - vec3(1.0);\n        float _3162 = cos(params.y);\n        float _3164 = sin(params.y);\n        n = normalize(vec3((vec2(_3162, _3164) * _3155.x) + ((vec2(-_3164, _3162) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3155.y), max(_3155.z, 0.0500000007450580596923828125)));\n    }\n    bool _3197 = !_3116;\n    bool _3203;\n    if (_3197)\n    {\n        _3203 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3203 = _3197;\n    }\n    vec3 _3206;\n    if (_3203)\n    {\n        _3206 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3206 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3206;\n    if (quad_fs_params[102].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3231;\n    if (_3203)\n    {\n        _3231 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3231 = _3203;\n    }\n    if (_3231)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3357;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3268;\n        if (!_3203)\n        {\n            _3268 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3268 = _3203;\n        }\n        if (_3268)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3294 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3294) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3313 = vec3(_3294, quad_fs_params[i * 1 + 5].z);\n            l = _3313 / vec3(max(length(_3313), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3294;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3294;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3116)\n        {\n            _3357 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3357 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3357));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3616 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3620 = uv * _3616;\n    float _3626 = _3616.x;\n    float _3628 = _3616.y;\n    float _3630 = clamp(shape_rs.x, 0.0, min(_3626, _3628));\n    vec2 _3641 = (abs(_3620) - _3616) + vec2(_3630);\n    float d = (length(max(_3641, vec2(0.0))) + min(max(_3641.x, _3641.y), 0.0)) - _3630;\n    float ax = params.y;\n    bool _3662 = params.y > 15.0;\n    if (_3662)\n    {\n        ax -= 20.0;\n    }\n    float _3673;\n    if (ax <= (-1.5))\n    {\n        _3673 = (-2.0) - ax;\n    }\n    else\n    {\n        _3673 = 0.0;\n    }\n    if (_3673 > 0.0)\n    {\n        float _3687 = _3673 * 0.5;\n        d = abs(d + _3687) - _3687;\n    }\n    float _3695 = fwidth(d);\n    float _3696 = max(_3695, 9.9999997473787516355514526367188e-05);\n    float _3706 = clamp(0.5 - (d / max(shape_rs.y, _3696)), 0.0, 1.0);\n    float _3711;\n    if (shape_rs.y > _3696)\n    {\n        _3711 = (_3706 * _3706) * (3.0 - (2.0 * _3706));\n    }\n    else\n    {\n        _3711 = _3706;\n    }\n    vec4 c = color;\n    bool _3731 = (_3673 <= 0.0) && (ax > (-0.5));\n    if (_3731)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3745 = cos(ax);\n            float _3747 = sin(ax);\n            g = ((dot(_3620, vec2(_3745, _3747)) / max((abs(_3745) * _3626) + (abs(_3747) * _3628), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3662)\n        {\n            vec4 _3790 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3790;\n            vec3 param = _3790.xyz;\n            float param_1 = xform.y;\n            vec3 _3797 = fa_tex_fix(param, param_1);\n            vec4 _4731 = c;\n            _4731.x = _3797.x;\n            _4731.y = _3797.y;\n            _4731.z = _3797.z;\n            c = _4731;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3809 = scene_rgb(param_2);\n            vec4 _3834 = mix(vec4(color.xyz * color.w, color.w), vec4(_3809 * color2.w, color2.w), vec4(g));\n            float _3836 = _3834.w;\n            vec3 _3838;\n            if (_3836 > 9.9999997473787516355514526367188e-06)\n            {\n                _3838 = _3834.xyz / vec3(_3836);\n            }\n            else\n            {\n                _3838 = color.xyz;\n            }\n            c = vec4(_3838, _3836);\n        }\n    }\n    vec4 _4740 = c;\n    _4740.w = _4740.w * _3711;\n    c = _4740;\n    if (_3731 || (shape_rs.y > 0.0))\n    {\n        float _3879 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3888 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3888 + vec3(_3879 * 0.0039215688593685626983642578125);\n            vec3 _3894 = fa_srgb_to_linear(param_4);\n            vec4 _4743 = c;\n            _4743.x = _3894.x;\n            _4743.y = _3894.y;\n            _4743.z = _3894.z;\n            c = _4743;\n        }\n        else\n        {\n            vec4 _3904 = c;\n            vec3 _3907 = _3904.xyz + vec3(_3879 * 0.0039215688593685626983642578125);\n            vec4 _4750 = _3904;\n            _4750.x = _3907.x;\n            _4750.y = _3907.y;\n            _4750.z = _3907.z;\n            c = _4750;\n        }\n        vec4 _4755 = c;\n        _4755.w = clamp(_4755.w + ((_3879 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4755.w)), 0.0, 1.0);\n        c = _4755;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3394 = vec2(quad_fs_params[64].x, 0.0);\n    vec4 _3398 = textureGrad(tex_smp, fa_fx_p - _3394, fa_fx_ddx, fa_fx_ddy);\n    float _3399 = _3398.w;\n    vec4 _3411 = textureGrad(tex_smp, fa_fx_p + _3394, fa_fx_ddx, fa_fx_ddy);\n    float _3412 = _3411.w;\n    vec2 _3420 = vec2(0.0, quad_fs_params[64].y);\n    vec4 _3424 = textureGrad(tex_smp, fa_fx_p - _3420, fa_fx_ddx, fa_fx_ddy);\n    float _3425 = _3424.w;\n    vec4 _3437 = textureGrad(tex_smp, fa_fx_p + _3420, fa_fx_ddx, fa_fx_ddy);\n    float _3438 = _3437.w;\n    float _3453 = _3399 - _3412;\n    float _3456 = _3438 - _3425;\n    float _3466 = cos(params.y);\n    float _3468 = sin(params.y);\n    vec2 _3494 = ((vec2(_3466, _3468) * _3453) + ((vec2(-_3468, _3466) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3456)) / vec2(max(length(vec2(_3453, _3456)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3540 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3543 = length(_3540);\n            att = pow(clamp(1.0 - (_3543 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3540 / vec2(max(_3543, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3540;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3540;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3494, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[63].xyz) * (a0 * (1.0 - min(min(_3399, _3412), min(_3425, _3438))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _802 = gl_FragCoord.xy * quad_fs_params[60].xy;\n    float _806 = _802.y;\n    return vec2(_802.x, mix(_806, 1.0 - _806, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _842 = base_mode < 0.5;\n    bool _853;\n    if (!_842)\n    {\n        _853 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _853 = _842;\n    }\n    float _854;\n    if (_853)\n    {\n        _854 = shape_half.x;\n    }\n    else\n    {\n        _854 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _854);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_scene_color(vec2 uv_1)\n{\n    if (quad_fs_params[97].x <= 0.0)\n    {\n        return vec4(0.0);\n    }\n    vec2 _771 = (uv_1 * quad_fs_params[97].xy) + quad_fs_params[97].zw;\n    float _773 = _771.y;\n    _771.y = mix(_773, 1.0 - _773, quad_fs_params[60].z);\n    return textureLod(fa_scene_tex_light_smp, clamp(_771, vec2(0.0), vec2(1.0)), 0.0);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec2 param = i.screen_uv + vec2(fa_material[1].x, fa_material[2].x);\n    s.color = vec4(mix(s.color.xyz, fa_scene_color(param).xyz, vec3(fa_material[0].x)), s.color.w);\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _922 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _927;\n    if (fa_fx_glyph)\n    {\n        _927 = _922.x;\n    }\n    else\n    {\n        _927 = _922.w;\n    }\n    bool _940 = p.x >= lo.x;\n    bool _948;\n    if (_940)\n    {\n        _948 = p.y >= lo.y;\n    }\n    else\n    {\n        _948 = _940;\n    }\n    bool _956;\n    if (_948)\n    {\n        _956 = p.x <= hi.x;\n    }\n    else\n    {\n        _956 = _948;\n    }\n    bool _964;\n    if (_956)\n    {\n        _964 = p.y <= hi.y;\n    }\n    else\n    {\n        _964 = _956;\n    }\n    return _964 ? _927 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1188 = floor(p);\n    vec2 _1191 = fract(p);\n    vec2 _1200 = (_1191 * _1191) * (vec2(3.0) - (_1191 * 2.0));\n    vec2 param = _1188;\n    vec2 param_1 = _1188 + vec2(1.0, 0.0);\n    float _1211 = _1200.x;\n    vec2 param_2 = _1188 + vec2(0.0, 1.0);\n    vec2 param_3 = _1188 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1211), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1211), _1200.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _973 = float((i % 3) - 1);\n    vec2 d = vec2(_973, float((i / 3) - 1));\n    bool _981 = _973 != 0.0;\n    bool _987;\n    if (_981)\n    {\n        _987 = d.y != 0.0;\n    }\n    else\n    {\n        _987 = _981;\n    }\n    if (_987 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1017;\n    float _1068;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _1017 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _1017 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1017;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1017) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1066 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1068 = min(m, _1066);\n            }\n            else\n            {\n                _1068 = max(m, _1066);\n            }\n            m = _1068;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1089 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1105 = (radius * float(k)) / _1089;\n        float _1112 = 1.0 - (float(k - 1) / _1089);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1105) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1112 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1089 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2258 = fa_fx_p - fa_fx_lo;\n    vec2 _2263 = _2258 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2267 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2268 = fa_fx_lo - _2267;\n    vec2 _2273 = fa_fx_hi + _2267;\n    bool _2279 = fa_fx_p.x >= _2268.x;\n    bool _2287;\n    if (_2279)\n    {\n        _2287 = fa_fx_p.y >= _2268.y;\n    }\n    else\n    {\n        _2287 = _2279;\n    }\n    bool _2295;\n    if (_2287)\n    {\n        _2295 = fa_fx_p.x <= _2273.x;\n    }\n    else\n    {\n        _2295 = _2287;\n    }\n    bool _2303;\n    if (_2295)\n    {\n        _2303 = fa_fx_p.y <= _2273.y;\n    }\n    else\n    {\n        _2303 = _2295;\n    }\n    bool inside = _2303;\n    bool _2305 = !_2303;\n    bool _2311;\n    if (_2305)\n    {\n        _2311 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2311 = _2305;\n    }\n    if (_2311)\n    {\n        vec2 _2318 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2318;\n        bool _2323 = fa_fx_in(param);\n        bool _2332;\n        if (!_2323)\n        {\n            vec2 param_1 = fa_fx_p + _2318;\n            _2332 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2332 = _2323;\n        }\n        inside = _2332;\n    }\n    float _2335;\n    if (inside)\n    {\n        _2335 = c.w;\n    }\n    else\n    {\n        _2335 = 0.0;\n    }\n    float alpha = _2335;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2268;\n    vec2 param_4 = _2273;\n    float _2352 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2258) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2395 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2402 = smoothstep(_2395, _2395 + 0.0199999995529651641845703125, n);\n        float _2406 = _2395 + fa_fx_dis_b.x;\n        alpha *= _2402;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2426 = scene_rgb(param_6);\n        rgb = mix(rgb, _2426, vec3(((1.0 - smoothstep(_2406, _2406 + 0.0199999995529651641845703125, n)) * _2402) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2465 = ((dot(_2263 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2476 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2482 = smoothstep(_2476, _2476 + 0.0199999995529651641845703125, _2465);\n        float _2486 = _2476 + fa_fx_burn_c.x;\n        alpha *= _2482;\n        vec3 _2526 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2530 = scene_rgb(param_7);\n        vec3 _2533 = mix(_2526, _2530, vec3((((1.0 - smoothstep(_2486, _2486 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2465)) * _2482) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2533;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2538 = scene_rgb(param_8);\n        rgb = mix(_2533, _2538, vec3(((1.0 - smoothstep(_2486, _2486 + 0.0199999995529651641845703125, _2465)) * _2482) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2559 = cos(fa_fx_grad_b.w);\n            float _2562 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2263 - vec2(0.5), vec2(_2559, _2562)) / ((abs(_2559) + abs(_2562)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2590 = scene_rgb(param_9);\n            rgb = mix(rgb, _2590, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2625 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2641 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2641 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2625))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2625), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2268;\n            vec2 param_14 = _2273;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2700 = scene_rgb(param_19);\n            rgb = mix(rgb, _2700, vec3((_2352 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _2719 = scene_rgb(param_20);\n            rgb = mix(rgb, _2719, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2752 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _2757 = 0.5 * _2752;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _2775 = scene_rgb(param_21);\n            rgb = mix(rgb, _2775, vec3((1.0 - smoothstep(0.0, _2757, abs(((dot(_2263 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2752, 1.0 + _2757, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _2791 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2809 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _2813 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _2813;\n            vec2 param_23 = _2268;\n            vec2 param_24 = _2273;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2809; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _2813 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2268;\n                vec2 param_29 = _2273;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2865 = ((s / (2.0 + float(_2809))) * fa_fx_shad_a.w) * _2791;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _2869 = scene_rgb(param_30);\n            acc = vec4(_2869 * _2865, _2865);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2268;\n            vec2 param_33 = _2273;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _2905 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2791;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _2909 = scene_rgb(param_37);\n            acc = vec4(_2909 * _2905, _2905) + (acc * (1.0 - _2905));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2268;\n            vec2 param_40 = _2273;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _2954 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2352)) * fa_fx_outl_a.w) * _2791;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _2958 = scene_rgb(param_45);\n            acc = vec4(_2958 * _2954, _2954) + (acc * (1.0 - _2954));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _2983 = acc;\n    vec4 _2987 = vec4(rgb * alpha, alpha) + (_2983 * (1.0 - alpha));\n    acc = _2987;\n    vec3 _2991;\n    if (_2987.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2991 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _2991 = rgb;\n    }\n    return vec4(_2991, acc.w);\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3933 = fa_fx_v > 0.5;\n    if (_3933)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3945 = params.x > 31.5;\n    if (_3945)\n    {\n        mode -= 32.0;\n    }\n    float _3953 = mode;\n    bool _3955 = _3953 > 15.5;\n    if (_3955)\n    {\n        mode -= 16.0;\n    }\n    float _3963 = mode;\n    bool _3965 = _3963 > 7.5;\n    if (_3965)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3955)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3955)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _4023 = fa_fx_color();\n                vec4 _4025 = _4023 * color;\n                vec4 param_4 = _4025;\n                float param_5 = mode;\n                float _4032 = _4025.w;\n                frag_color = vec4(lit_color(param_4, param_5), _4032);\n                if (quad_fs_params[63].w > 0.5)\n                {\n                    float param_6 = _4032;\n                    float param_7 = mode;\n                    vec4 _4048 = frag_color;\n                    vec3 _4050 = _4048.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4050.x;\n                    frag_color.y = _4050.y;\n                    frag_color.z = _4050.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_3933)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4072 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4076 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4076 * _4072.xyz, color.w * _4072.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4108 = length(uv);\n                    float _4111 = fwidth(_4108);\n                    float _4112 = max(_4111, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4108) / _4112) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4108) / _4112) + 0.5, 0.0, 1.0) * clamp(((_4108 - params.y) / _4112) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4152 = clamp(1.0 - _4108, 0.0, 1.0);\n                            cov = (_4152 * _4152) * (3.0 - (2.0 * _4152));\n                        }\n                    }\n                    vec3 _4161;\n                    if (_3955)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4161 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4161 = color.xyz;\n                    }\n                    frag_color = vec4(_4161, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[61].w > 0.5)\n    {\n        vec3 e = quad_fs_params[61].xyz;\n        if (quad_fs_params[61].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[62].xy) + quad_fs_params[62].zw, fa_fx_ddx * quad_fs_params[62].xy, fa_fx_ddy * quad_fs_params[62].xy).xyz;\n            float param_12 = quad_fs_params[61].w - 2.0;\n            vec3 _4225 = fa_tex_fix(param_11, param_12);\n            e *= _4225;\n        }\n        vec4 _4229 = frag_color;\n        vec3 _4231 = _4229.xyz + e;\n        frag_color.x = _4231.x;\n        frag_color.y = _4231.y;\n        frag_color.z = _4231.z;\n    }\n    float param_13 = mode;\n    QuadInput _4241 = fa_quad_input(param_13);\n    vec4 _4565 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(fa_fx_p, _4241.color, _4241.world_pos, _4241.screen_uv, _4241.time, _4241.mode, _4241.custom, _4241.life);\n    QuadSurface param_15 = QuadSurface(_4565);\n    fragment(param_14, param_15);\n    _4565 = param_15.color;\n    frag_color = param_15.color;\n    if (_3933)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3945)\n    {\n        vec4 _4266 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4271 = scene_rgb(param_17);\n        vec3 _4275 = mix(_4266.xyz, _4271, vec3(color2.w));\n        frag_color.x = _4275.x;\n        frag_color.y = _4275.y;\n        frag_color.z = _4275.z;\n    }\n    if (_3965)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4298 = quad_fs_params[53].w > 0.0;\n    bool _4306;\n    if (!_4298)\n    {\n        _4306 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4306 = _4298;\n    }\n    if (_4306)\n    {\n        vec3 _4320 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4326 = dot(_4320, quad_fs_params[55].xyz);\n        bool _4330 = quad_fs_params[55].w > 0.5;\n        float _4331;\n        if (_4330)\n        {\n            _4331 = _4326;\n        }\n        else\n        {\n            _4331 = length(_4320);\n        }\n        float _4343 = _4331 - quad_fs_params[54].x;\n        if (_4343 > 0.0)\n        {\n            float _4352 = quad_fs_params[53].w * _4343;\n            float tau = _4352 * _4352;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4368;\n                if (_4330)\n                {\n                    _4368 = world_xy.y - (quad_fs_params[55].y * _4326);\n                }\n                else\n                {\n                    _4368 = quad_fs_params[56].y;\n                }\n                float _4389 = mix(_4368, world_xy.y, clamp(quad_fs_params[54].x / _4331, 0.0, 1.0));\n                float _4393 = world_xy.y - _4389;\n                float _4398 = _4389 - quad_fs_params[54].z;\n                float _4403 = world_xy.y - quad_fs_params[54].z;\n                bool _4406 = _4398 <= 0.0;\n                bool _4407 = !_4406;\n                bool _4413;\n                if (_4407)\n                {\n                    _4413 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4413 = _4406;\n                }\n                float _4414;\n                if (_4413)\n                {\n                    _4414 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4414 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4398, 80.0));\n                }\n                bool _4441;\n                if (_4407)\n                {\n                    _4441 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4441 = _4406;\n                }\n                float _4442;\n                if (_4441)\n                {\n                    _4442 = quad_fs_params[54].y * _4398;\n                }\n                else\n                {\n                    _4442 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4398, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4467 = _4403 <= 0.0;\n                bool _4474;\n                if (!_4467)\n                {\n                    _4474 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4474 = _4467;\n                }\n                float _4475;\n                if (_4474)\n                {\n                    _4475 = quad_fs_params[54].y * _4403;\n                }\n                else\n                {\n                    _4475 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4403, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4502;\n                if (abs(_4393) < 0.001000000047497451305389404296875)\n                {\n                    _4502 = _4414;\n                }\n                else\n                {\n                    _4502 = (_4475 - _4442) / _4393;\n                }\n                tau += (_4343 * max(_4502, 0.0));\n            }\n            vec4 _4525 = frag_color;\n            vec3 _4533 = mix(_4525.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4533.x;\n            frag_color.y = _4533.y;\n            frag_color.z = _4533.z;\n        }\n    }\n}\n\n",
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
            "inst_name": "_871",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[103];\nuniform vec4 fa_material[3];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D fa_scene_tex_light_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _106 = fa_linear_to_srgb(param);\n        c = _106;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _115 = fa_srgb_to_linear(param_1);\n            c = _115;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _191 = gl_FragCoord.xy * quad_fs_params[60].xy;\n    float _195 = _191.y;\n    return vec2(_191.x, mix(_195, 1.0 - _195, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _235 = base_mode < 0.5;\n    bool _246;\n    if (!_235)\n    {\n        _246 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _246 = _235;\n    }\n    float _247;\n    if (_246)\n    {\n        _247 = shape_half.x;\n    }\n    else\n    {\n        _247 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _247);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_scene_color(vec2 uv_1)\n{\n    if (quad_fs_params[97].x <= 0.0)\n    {\n        return vec4(0.0);\n    }\n    vec2 _152 = (uv_1 * quad_fs_params[97].xy) + quad_fs_params[97].zw;\n    float _155 = _152.y;\n    _152.y = mix(_155, 1.0 - _155, quad_fs_params[60].z);\n    return textureLod(fa_scene_tex_light_smp, clamp(_152, vec2(0.0), vec2(1.0)), 0.0);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec2 param = i.screen_uv + vec2(fa_material[1].x, fa_material[2].x);\n    s.color = vec4(mix(s.color.xyz, fa_scene_color(param).xyz, vec3(fa_material[0].x)), s.color.w);\n}\n\nvoid main()\n{\n    vec4 _298 = texture(tex_smp, uv);\n    vec3 param = _298.xyz;\n    float param_1 = xform.y;\n    vec3 _309 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_309, _298.w) * color;\n    float param_2 = 0.0;\n    vec4 _363 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_363);\n    fragment(param_3, param_4);\n    _363 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "inst_name": "_265",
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
