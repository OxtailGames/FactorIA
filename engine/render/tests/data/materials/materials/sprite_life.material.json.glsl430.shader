{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "7c25637663261de49f6c7be2073caa7aa3ae76391f68175a44a2b78cdab8a4f2",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nuniform vec4 vs_params[8];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _171 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _176 = _171;\n        _176.x = _82.x;\n        _176.y = _82.y;\n        _176.z = _82.z;\n        _171 = _176;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _171;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[103];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1106 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1116 = _1106 + vec3(dot(_1106, _1106.yzx + vec3(33.3300018310546875)));\n    return fract((_1116.x + _1116.y) * _1116.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1201 = int(fa_fx_v + 0.5);\n    int t = _1201;\n    int param = _1201;\n    vec4 _1205 = fa_fx_texel(param);\n    vec4 h0 = _1205;\n    fa_fx_glyph = _1205.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1232 = t;\n        int _1233 = _1232 + int(h0.x - 0.5);\n        t = _1233;\n        int param_2 = _1233;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1241 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1246 = fa_fx_texel(param_4);\n    t += 3;\n    int _1253 = int(h0.x + 0.5);\n    fa_fx_mask = _1253;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1246.xy;\n    vec2 cell = gcell;\n    vec2 _1268;\n    if (fa_fx_glyph)\n    {\n        _1268 = gframe.xy;\n    }\n    else\n    {\n        _1268 = _1241.xy;\n    }\n    vec2 lo = _1268;\n    vec2 _1279;\n    if (fa_fx_glyph)\n    {\n        _1279 = gframe.zw;\n    }\n    else\n    {\n        _1279 = _1241.zw;\n    }\n    vec2 hi = _1279;\n    if (h0.y > 0.5)\n    {\n        vec2 _1295 = _1241.xy;\n        vec2 _1298 = _1241.zw;\n        vec2 _1302 = floor(((uv - _1295) / _1298) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1302;\n        vec2 _1309 = _1295 + (_1302 * _1298);\n        lo = _1309;\n        hi = _1309 + _1246.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1253 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1253 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1253 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1253 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1253 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1253 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1253 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1253 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1457 = (_1253 & 256) != 0;\n    if (_1457)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1253 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1481 = (_1253 & 1024) != 0;\n    if (_1481)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1493 = (_1253 & 2048) != 0;\n    if (_1493)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1505 = (_1253 & 4096) != 0;\n    if (_1505)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1253 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1253 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1253 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1253 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1584 = (_1253 & 131072) != 0;\n    if (_1584)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1253 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1613 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1493)\n        {\n            float _1627 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1632 = (lo + hi) * 0.5;\n            p = _1632 + ((p - _1632) * vec2(1.0 / _1627, _1627));\n        }\n        if (_1584)\n        {\n            float _1652;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1652 = 1.0 - _1613.y;\n            }\n            else\n            {\n                _1652 = _1613.y;\n            }\n            float _1662 = clamp(_1652, 0.0, 1.0);\n            vec2 _4572 = p;\n            _4572.x = _4572.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1662) * _1662) * fa_fx_upp.x);\n            p = _4572;\n        }\n        if (_1481)\n        {\n            vec2 _1696 = (p - lo) / fa_fx_upp;\n            float _1701 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1705 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_1696.y * _1701) + _1705), fa_fx_wave.y * sin((_1696.x * _1701) + _1705)) * fa_fx_upp);\n        }\n        if (_1457)\n        {\n            float _1750 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_1750, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_1750 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4581 = p;\n                _4581.x = _4581.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4581;\n            }\n        }\n        if (_1505)\n        {\n            vec2 _1799 = (p - lo) / fa_fx_upp;\n            vec2 _1805 = (hi - lo) / fa_fx_upp;\n            vec2 _1824 = lo + ((floor((floor(_1799 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1827 = _1799.x;\n            bool _1828 = _1827 >= 0.0;\n            bool _1834;\n            if (_1828)\n            {\n                _1834 = _1799.y >= 0.0;\n            }\n            else\n            {\n                _1834 = _1828;\n            }\n            bool _1842;\n            if (_1834)\n            {\n                _1842 = _1827 <= _1805.x;\n            }\n            else\n            {\n                _1842 = _1834;\n            }\n            bool _1850;\n            if (_1842)\n            {\n                _1850 = _1799.y <= _1805.y;\n            }\n            else\n            {\n                _1850 = _1842;\n            }\n            vec2 _1852;\n            if (_1850)\n            {\n                vec2 _1858 = fa_fx_upp * 0.5;\n                _1852 = clamp(_1824, lo + _1858, hi - _1858);\n            }\n            else\n            {\n                _1852 = _1824;\n            }\n            p = _1852;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _690 = fa_linear_to_srgb(param);\n        c = _690;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _698 = fa_srgb_to_linear(param_1);\n            c = _698;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1874 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _1874.x);\n    }\n    vec3 param = _1874.xyz;\n    float param_1 = xform.y;\n    vec3 _1888 = fa_tex_fix(param, param_1);\n    return vec4(_1888, _1874.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1900 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1906 = _1900.x;\n    bool _1908 = p.x >= (fa_fx_lo.x - _1906);\n    bool _1919;\n    if (_1908)\n    {\n        _1919 = p.y >= (fa_fx_lo.y - _1900.y);\n    }\n    else\n    {\n        _1919 = _1908;\n    }\n    bool _1930;\n    if (_1919)\n    {\n        _1930 = p.x <= (fa_fx_hi.x + _1906);\n    }\n    else\n    {\n        _1930 = _1919;\n    }\n    bool _1941;\n    if (_1930)\n    {\n        _1941 = p.y <= (fa_fx_hi.y + _1900.y);\n    }\n    else\n    {\n        _1941 = _1930;\n    }\n    return _1941;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _735 = fa_srgb_to_linear(param);\n        c = _735;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _1955;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _1961 = fa_linear_to_srgb(param);\n            _1955 = _1961;\n        }\n        else\n        {\n            _1955 = c;\n        }\n        vec3 res = c;\n        int _1974 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _1974; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _1998 = fa_fx_texel(param_2);\n            vec3 param_3 = _1998.xyz;\n            vec3 _2013 = scene_rgb(param_3);\n            res = mix(res, _2013, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1955, fa_fx_texel(param_1).xyz))) * _1998.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4597 = t;\n        _4597.w = 0.0;\n        t = _4597;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2083 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2087 = fa_fx_p - _2083;\n        vec2 param_2 = _2087;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2093 = fa_fx_p + _2083;\n        vec2 param_3 = _2093;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2087;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4599 = tr;\n            _4599.w = 0.0;\n            tr = _4599;\n        }\n        vec2 param_5 = _2093;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4601 = tb;\n            _4601.w = 0.0;\n            tb = _4601;\n        }\n        float _2122 = max(t.w, max(tr.w, tb.w));\n        vec3 _2143;\n        if (_2122 > 9.9999997473787516355514526367188e-06)\n        {\n            _2143 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2122);\n        }\n        else\n        {\n            _2143 = t.xyz;\n        }\n        t = vec4(_2143, _2122);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2166 = fa_fx_recolor(param_6);\n        vec4 _4612 = t;\n        _4612.x = _2166.x;\n        _4612.y = _2166.y;\n        _4612.z = _2166.z;\n        t = _4612;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _709 = texture(tex_smp, p);\n    vec3 param = _709.xyz;\n    float param_1 = xform.y;\n    vec3 _719 = fa_tex_fix(param, param_1);\n    return vec4(_719, _709.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2178;\n    if (fa_fx_v > 0.5)\n    {\n        _2178 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2178 = tex_color(param);\n    }\n    return _2178;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3002 = (world_xy * quad_fs_params[101].xy) + quad_fs_params[101].zw;\n    vec4 _3009 = textureLod(fx_gi_tex_light_smp, _3002, 0.0);\n    float _3012 = _3002.x;\n    bool _3013 = _3012 >= 0.0;\n    bool _3019;\n    if (_3013)\n    {\n        _3019 = _3002.y >= 0.0;\n    }\n    else\n    {\n        _3019 = _3013;\n    }\n    bool _3025;\n    if (_3019)\n    {\n        _3025 = _3012 <= 1.0;\n    }\n    else\n    {\n        _3025 = _3019;\n    }\n    bool _3031;\n    if (_3025)\n    {\n        _3031 = _3002.y <= 1.0;\n    }\n    else\n    {\n        _3031 = _3025;\n    }\n    bool _3038;\n    if (_3031)\n    {\n        _3038 = _3009.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3038 = _3031;\n    }\n    vec3 _3039;\n    if (_3038)\n    {\n        _3039 = (_3009.xyz / vec3(_3009.w)) * quad_fs_params[102].x;\n    }\n    else\n    {\n        _3039 = vec3(0.0);\n    }\n    return _3039;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _200 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_200.x * 255.0) + 0.5) * 256.0) + floor((_200.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _302 = floor(tt);\n    float _312 = _302 - (1024.0 * floor(_302 * 0.0009765625));\n    float _315 = _312 + 1.0;\n    float i1 = _315;\n    if (_315 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _312;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _302);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _352 = length(d);\n    float result = 1.0;\n    if (_352 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _363 = atan(d.y, d.x);\n        float a = _363;\n        float _366;\n        if (_363 < 0.0)\n        {\n            _366 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _366 = a;\n        }\n        a = _366;\n        float _376 = _366 * 162.9746551513671875;\n        float _385 = min((size * 10.0) / _352, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _411 = floor(_376 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _385));\n            float param = v;\n            float param_1 = _411 - (1024.0 * floor(_411 * 0.0009765625));\n            float _425 = shadow_texel(param, param_1) * radius;\n            if (_425 < _352)\n            {\n                sum += _425;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _457 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _352)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _475 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _481 = 1.0 - (0.800000011920928955078125 * abs(_475));\n                float param_2 = v;\n                float param_3 = _376 + (_475 * _457);\n                float param_4 = _352;\n                float param_5 = radius;\n                acc += (_481 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _481;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _224 = length(d);\n    if (_224 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _237 = atan(d.y, d.x);\n    float a = _237;\n    float _240;\n    if (_237 < 0.0)\n    {\n        _240 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _240 = a;\n    }\n    a = _240;\n    float _252 = _240 * 162.9746551513671875;\n    float _257 = min(floor(_252), 1023.0);\n    float _264 = _257 + 1.0;\n    float i1 = _264;\n    if (_264 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _257;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _224) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _224) + 0.5, 0.0, 1.0), _252 - _257);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _562 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _566 = _562.x + 0.5;\n    vec2 c = vec2(_566, 0.5 - _562.y);\n    bool _574 = _566 >= 0.0;\n    bool _580;\n    if (_574)\n    {\n        _580 = c.x <= 1.0;\n    }\n    else\n    {\n        _580 = _574;\n    }\n    bool _586;\n    if (_580)\n    {\n        _586 = c.y >= 0.0;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y <= 1.0;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    vec2 _594 = c;\n    vec2 _599 = clamp(_594, vec2(0.001953125), vec2(0.998046875));\n    c = _599;\n    return vec3(cell.x + (_599.x * cell.w), cell.y + (_599.y * cell.z), float(_592));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 65].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 65];\n    vec4 param_1 = quad_fs_params[i * 1 + 81];\n    vec2 param_2 = d;\n    vec3 _2976 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _2976.xy, 0.0);\n    return cookie_value(param_3) * _2976.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3061 = quad_fs_params[0].y > 0.5;\n    if (_3061)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3097 = fa_tex_fix(param, param_1);\n        vec3 _3100 = (_3097 * 2.0) - vec3(1.0);\n        float _3107 = cos(params.y);\n        float _3109 = sin(params.y);\n        n = normalize(vec3((vec2(_3107, _3109) * _3100.x) + ((vec2(-_3109, _3107) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3100.y), max(_3100.z, 0.0500000007450580596923828125)));\n    }\n    bool _3142 = !_3061;\n    bool _3148;\n    if (_3142)\n    {\n        _3148 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3148 = _3142;\n    }\n    vec3 _3151;\n    if (_3148)\n    {\n        _3151 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3151 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3151;\n    if (quad_fs_params[102].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3176;\n    if (_3148)\n    {\n        _3176 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3176 = _3148;\n    }\n    if (_3176)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3302;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3213;\n        if (!_3148)\n        {\n            _3213 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3213 = _3148;\n        }\n        if (_3213)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3239 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3239) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3258 = vec3(_3239, quad_fs_params[i * 1 + 5].z);\n            l = _3258 / vec3(max(length(_3258), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3239;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3239;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3061)\n        {\n            _3302 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3302 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3302));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3561 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3565 = uv * _3561;\n    float _3571 = _3561.x;\n    float _3573 = _3561.y;\n    float _3575 = clamp(shape_rs.x, 0.0, min(_3571, _3573));\n    vec2 _3586 = (abs(_3565) - _3561) + vec2(_3575);\n    float d = (length(max(_3586, vec2(0.0))) + min(max(_3586.x, _3586.y), 0.0)) - _3575;\n    float ax = params.y;\n    bool _3607 = params.y > 15.0;\n    if (_3607)\n    {\n        ax -= 20.0;\n    }\n    float _3618;\n    if (ax <= (-1.5))\n    {\n        _3618 = (-2.0) - ax;\n    }\n    else\n    {\n        _3618 = 0.0;\n    }\n    if (_3618 > 0.0)\n    {\n        float _3632 = _3618 * 0.5;\n        d = abs(d + _3632) - _3632;\n    }\n    float _3640 = fwidth(d);\n    float _3641 = max(_3640, 9.9999997473787516355514526367188e-05);\n    float _3651 = clamp(0.5 - (d / max(shape_rs.y, _3641)), 0.0, 1.0);\n    float _3656;\n    if (shape_rs.y > _3641)\n    {\n        _3656 = (_3651 * _3651) * (3.0 - (2.0 * _3651));\n    }\n    else\n    {\n        _3656 = _3651;\n    }\n    vec4 c = color;\n    bool _3676 = (_3618 <= 0.0) && (ax > (-0.5));\n    if (_3676)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3690 = cos(ax);\n            float _3692 = sin(ax);\n            g = ((dot(_3565, vec2(_3690, _3692)) / max((abs(_3690) * _3571) + (abs(_3692) * _3573), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3607)\n        {\n            vec4 _3735 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3735;\n            vec3 param = _3735.xyz;\n            float param_1 = xform.y;\n            vec3 _3742 = fa_tex_fix(param, param_1);\n            vec4 _4677 = c;\n            _4677.x = _3742.x;\n            _4677.y = _3742.y;\n            _4677.z = _3742.z;\n            c = _4677;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3754 = scene_rgb(param_2);\n            vec4 _3779 = mix(vec4(color.xyz * color.w, color.w), vec4(_3754 * color2.w, color2.w), vec4(g));\n            float _3781 = _3779.w;\n            vec3 _3783;\n            if (_3781 > 9.9999997473787516355514526367188e-06)\n            {\n                _3783 = _3779.xyz / vec3(_3781);\n            }\n            else\n            {\n                _3783 = color.xyz;\n            }\n            c = vec4(_3783, _3781);\n        }\n    }\n    vec4 _4686 = c;\n    _4686.w = _4686.w * _3656;\n    c = _4686;\n    if (_3676 || (shape_rs.y > 0.0))\n    {\n        float _3828 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3837 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3837 + vec3(_3828 * 0.0039215688593685626983642578125);\n            vec3 _3843 = fa_srgb_to_linear(param_4);\n            vec4 _4689 = c;\n            _4689.x = _3843.x;\n            _4689.y = _3843.y;\n            _4689.z = _3843.z;\n            c = _4689;\n        }\n        else\n        {\n            vec4 _3853 = c;\n            vec3 _3856 = _3853.xyz + vec3(_3828 * 0.0039215688593685626983642578125);\n            vec4 _4696 = _3853;\n            _4696.x = _3856.x;\n            _4696.y = _3856.y;\n            _4696.z = _3856.z;\n            c = _4696;\n        }\n        vec4 _4701 = c;\n        _4701.w = clamp(_4701.w + ((_3828 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4701.w)), 0.0, 1.0);\n        c = _4701;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3339 = vec2(quad_fs_params[64].x, 0.0);\n    vec4 _3343 = textureGrad(tex_smp, fa_fx_p - _3339, fa_fx_ddx, fa_fx_ddy);\n    float _3344 = _3343.w;\n    vec4 _3356 = textureGrad(tex_smp, fa_fx_p + _3339, fa_fx_ddx, fa_fx_ddy);\n    float _3357 = _3356.w;\n    vec2 _3365 = vec2(0.0, quad_fs_params[64].y);\n    vec4 _3369 = textureGrad(tex_smp, fa_fx_p - _3365, fa_fx_ddx, fa_fx_ddy);\n    float _3370 = _3369.w;\n    vec4 _3382 = textureGrad(tex_smp, fa_fx_p + _3365, fa_fx_ddx, fa_fx_ddy);\n    float _3383 = _3382.w;\n    float _3398 = _3344 - _3357;\n    float _3401 = _3383 - _3370;\n    float _3411 = cos(params.y);\n    float _3413 = sin(params.y);\n    vec2 _3439 = ((vec2(_3411, _3413) * _3398) + ((vec2(-_3413, _3411) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3401)) / vec2(max(length(vec2(_3398, _3401)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3485 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3488 = length(_3485);\n            att = pow(clamp(1.0 - (_3488 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3485 / vec2(max(_3488, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3485;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3485;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3439, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[63].xyz) * (a0 * (1.0 - min(min(_3344, _3357), min(_3370, _3383))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _764 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _768 = _764.y;\n    return vec2(_764.x, mix(_768, 1.0 - _768, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _805 = base_mode < 0.5;\n    bool _816;\n    if (!_805)\n    {\n        _816 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _816 = _805;\n    }\n    float _817;\n    if (_816)\n    {\n        _817 = shape_half.x;\n    }\n    else\n    {\n        _817 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _817);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = i.life;\n    s.color.y = i.life;\n    s.color.z = i.life;\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _863 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _868;\n    if (fa_fx_glyph)\n    {\n        _868 = _863.x;\n    }\n    else\n    {\n        _868 = _863.w;\n    }\n    bool _881 = p.x >= lo.x;\n    bool _889;\n    if (_881)\n    {\n        _889 = p.y >= lo.y;\n    }\n    else\n    {\n        _889 = _881;\n    }\n    bool _897;\n    if (_889)\n    {\n        _897 = p.x <= hi.x;\n    }\n    else\n    {\n        _897 = _889;\n    }\n    bool _905;\n    if (_897)\n    {\n        _905 = p.y <= hi.y;\n    }\n    else\n    {\n        _905 = _897;\n    }\n    return _905 ? _868 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1130 = floor(p);\n    vec2 _1133 = fract(p);\n    vec2 _1142 = (_1133 * _1133) * (vec2(3.0) - (_1133 * 2.0));\n    vec2 param = _1130;\n    vec2 param_1 = _1130 + vec2(1.0, 0.0);\n    float _1153 = _1142.x;\n    vec2 param_2 = _1130 + vec2(0.0, 1.0);\n    vec2 param_3 = _1130 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1153), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1153), _1142.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _914 = float((i % 3) - 1);\n    vec2 d = vec2(_914, float((i / 3) - 1));\n    bool _922 = _914 != 0.0;\n    bool _928;\n    if (_922)\n    {\n        _928 = d.y != 0.0;\n    }\n    else\n    {\n        _928 = _922;\n    }\n    if (_928 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _958;\n    float _1010;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _958 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _958 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _958;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _958) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1008 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1010 = min(m, _1008);\n            }\n            else\n            {\n                _1010 = max(m, _1008);\n            }\n            m = _1010;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1031 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1047 = (radius * float(k)) / _1031;\n        float _1054 = 1.0 - (float(k - 1) / _1031);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1047) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1054 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1031 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2202 = fa_fx_p - fa_fx_lo;\n    vec2 _2207 = _2202 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2211 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2212 = fa_fx_lo - _2211;\n    vec2 _2217 = fa_fx_hi + _2211;\n    bool _2223 = fa_fx_p.x >= _2212.x;\n    bool _2231;\n    if (_2223)\n    {\n        _2231 = fa_fx_p.y >= _2212.y;\n    }\n    else\n    {\n        _2231 = _2223;\n    }\n    bool _2239;\n    if (_2231)\n    {\n        _2239 = fa_fx_p.x <= _2217.x;\n    }\n    else\n    {\n        _2239 = _2231;\n    }\n    bool _2247;\n    if (_2239)\n    {\n        _2247 = fa_fx_p.y <= _2217.y;\n    }\n    else\n    {\n        _2247 = _2239;\n    }\n    bool inside = _2247;\n    bool _2249 = !_2247;\n    bool _2255;\n    if (_2249)\n    {\n        _2255 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2255 = _2249;\n    }\n    if (_2255)\n    {\n        vec2 _2262 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2262;\n        bool _2267 = fa_fx_in(param);\n        bool _2276;\n        if (!_2267)\n        {\n            vec2 param_1 = fa_fx_p + _2262;\n            _2276 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2276 = _2267;\n        }\n        inside = _2276;\n    }\n    float _2279;\n    if (inside)\n    {\n        _2279 = c.w;\n    }\n    else\n    {\n        _2279 = 0.0;\n    }\n    float alpha = _2279;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2212;\n    vec2 param_4 = _2217;\n    float _2296 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2202) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2339 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2346 = smoothstep(_2339, _2339 + 0.0199999995529651641845703125, n);\n        float _2350 = _2339 + fa_fx_dis_b.x;\n        alpha *= _2346;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2370 = scene_rgb(param_6);\n        rgb = mix(rgb, _2370, vec3(((1.0 - smoothstep(_2350, _2350 + 0.0199999995529651641845703125, n)) * _2346) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2409 = ((dot(_2207 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2420 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2426 = smoothstep(_2420, _2420 + 0.0199999995529651641845703125, _2409);\n        float _2430 = _2420 + fa_fx_burn_c.x;\n        alpha *= _2426;\n        vec3 _2470 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2474 = scene_rgb(param_7);\n        vec3 _2477 = mix(_2470, _2474, vec3((((1.0 - smoothstep(_2430, _2430 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2409)) * _2426) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2477;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2482 = scene_rgb(param_8);\n        rgb = mix(_2477, _2482, vec3(((1.0 - smoothstep(_2430, _2430 + 0.0199999995529651641845703125, _2409)) * _2426) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2503 = cos(fa_fx_grad_b.w);\n            float _2506 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2207 - vec2(0.5), vec2(_2503, _2506)) / ((abs(_2503) + abs(_2506)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2534 = scene_rgb(param_9);\n            rgb = mix(rgb, _2534, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2569 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2585 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2585 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2569))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2569), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2212;\n            vec2 param_14 = _2217;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2644 = scene_rgb(param_19);\n            rgb = mix(rgb, _2644, vec3((_2296 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _2663 = scene_rgb(param_20);\n            rgb = mix(rgb, _2663, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2696 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _2701 = 0.5 * _2696;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _2719 = scene_rgb(param_21);\n            rgb = mix(rgb, _2719, vec3((1.0 - smoothstep(0.0, _2701, abs(((dot(_2207 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2696, 1.0 + _2701, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _2735 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2753 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _2757 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _2757;\n            vec2 param_23 = _2212;\n            vec2 param_24 = _2217;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2753; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _2757 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2212;\n                vec2 param_29 = _2217;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2809 = ((s / (2.0 + float(_2753))) * fa_fx_shad_a.w) * _2735;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _2813 = scene_rgb(param_30);\n            acc = vec4(_2813 * _2809, _2809);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2212;\n            vec2 param_33 = _2217;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _2849 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2735;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _2853 = scene_rgb(param_37);\n            acc = vec4(_2853 * _2849, _2849) + (acc * (1.0 - _2849));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2212;\n            vec2 param_40 = _2217;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _2898 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2296)) * fa_fx_outl_a.w) * _2735;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _2902 = scene_rgb(param_45);\n            acc = vec4(_2902 * _2898, _2898) + (acc * (1.0 - _2898));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _2927 = acc;\n    vec4 _2931 = vec4(rgb * alpha, alpha) + (_2927 * (1.0 - alpha));\n    acc = _2931;\n    vec3 _2935;\n    if (_2931.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2935 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _2935 = rgb;\n    }\n    return vec4(_2935, acc.w);\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3882 = fa_fx_v > 0.5;\n    if (_3882)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3894 = params.x > 31.5;\n    if (_3894)\n    {\n        mode -= 32.0;\n    }\n    float _3902 = mode;\n    bool _3904 = _3902 > 15.5;\n    if (_3904)\n    {\n        mode -= 16.0;\n    }\n    float _3912 = mode;\n    bool _3914 = _3912 > 7.5;\n    if (_3914)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3904)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3904)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _3972 = fa_fx_color();\n                vec4 _3974 = _3972 * color;\n                vec4 param_4 = _3974;\n                float param_5 = mode;\n                float _3981 = _3974.w;\n                frag_color = vec4(lit_color(param_4, param_5), _3981);\n                if (quad_fs_params[63].w > 0.5)\n                {\n                    float param_6 = _3981;\n                    float param_7 = mode;\n                    vec4 _3997 = frag_color;\n                    vec3 _3999 = _3997.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _3999.x;\n                    frag_color.y = _3999.y;\n                    frag_color.z = _3999.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_3882)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4021 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4025 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4025 * _4021.xyz, color.w * _4021.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4057 = length(uv);\n                    float _4060 = fwidth(_4057);\n                    float _4061 = max(_4060, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4057) / _4061) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4057) / _4061) + 0.5, 0.0, 1.0) * clamp(((_4057 - params.y) / _4061) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4101 = clamp(1.0 - _4057, 0.0, 1.0);\n                            cov = (_4101 * _4101) * (3.0 - (2.0 * _4101));\n                        }\n                    }\n                    vec3 _4110;\n                    if (_3904)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4110 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4110 = color.xyz;\n                    }\n                    frag_color = vec4(_4110, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[61].w > 0.5)\n    {\n        vec3 e = quad_fs_params[61].xyz;\n        if (quad_fs_params[61].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[62].xy) + quad_fs_params[62].zw, fa_fx_ddx * quad_fs_params[62].xy, fa_fx_ddy * quad_fs_params[62].xy).xyz;\n            float param_12 = quad_fs_params[61].w - 2.0;\n            vec3 _4174 = fa_tex_fix(param_11, param_12);\n            e *= _4174;\n        }\n        vec4 _4178 = frag_color;\n        vec3 _4180 = _4178.xyz + e;\n        frag_color.x = _4180.x;\n        frag_color.y = _4180.y;\n        frag_color.z = _4180.z;\n    }\n    float param_13 = mode;\n    QuadInput _4190 = fa_quad_input(param_13);\n    vec4 _4515 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(fa_fx_p, _4190.color, _4190.world_pos, _4190.screen_uv, _4190.time, _4190.mode, _4190.custom, _4190.life);\n    QuadSurface param_15 = QuadSurface(_4515);\n    fragment(param_14, param_15);\n    _4515 = param_15.color;\n    frag_color = param_15.color;\n    if (_3882)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3894)\n    {\n        vec4 _4215 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4220 = scene_rgb(param_17);\n        vec3 _4224 = mix(_4215.xyz, _4220, vec3(color2.w));\n        frag_color.x = _4224.x;\n        frag_color.y = _4224.y;\n        frag_color.z = _4224.z;\n    }\n    if (_3914)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4247 = quad_fs_params[53].w > 0.0;\n    bool _4255;\n    if (!_4247)\n    {\n        _4255 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4255 = _4247;\n    }\n    if (_4255)\n    {\n        vec3 _4269 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4275 = dot(_4269, quad_fs_params[55].xyz);\n        bool _4279 = quad_fs_params[55].w > 0.5;\n        float _4280;\n        if (_4279)\n        {\n            _4280 = _4275;\n        }\n        else\n        {\n            _4280 = length(_4269);\n        }\n        float _4292 = _4280 - quad_fs_params[54].x;\n        if (_4292 > 0.0)\n        {\n            float _4301 = quad_fs_params[53].w * _4292;\n            float tau = _4301 * _4301;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4317;\n                if (_4279)\n                {\n                    _4317 = world_xy.y - (quad_fs_params[55].y * _4275);\n                }\n                else\n                {\n                    _4317 = quad_fs_params[56].y;\n                }\n                float _4338 = mix(_4317, world_xy.y, clamp(quad_fs_params[54].x / _4280, 0.0, 1.0));\n                float _4342 = world_xy.y - _4338;\n                float _4347 = _4338 - quad_fs_params[54].z;\n                float _4352 = world_xy.y - quad_fs_params[54].z;\n                bool _4355 = _4347 <= 0.0;\n                bool _4356 = !_4355;\n                bool _4362;\n                if (_4356)\n                {\n                    _4362 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4362 = _4355;\n                }\n                float _4363;\n                if (_4362)\n                {\n                    _4363 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4363 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4347, 80.0));\n                }\n                bool _4390;\n                if (_4356)\n                {\n                    _4390 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4390 = _4355;\n                }\n                float _4391;\n                if (_4390)\n                {\n                    _4391 = quad_fs_params[54].y * _4347;\n                }\n                else\n                {\n                    _4391 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4347, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4416 = _4352 <= 0.0;\n                bool _4423;\n                if (!_4416)\n                {\n                    _4423 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4423 = _4416;\n                }\n                float _4424;\n                if (_4423)\n                {\n                    _4424 = quad_fs_params[54].y * _4352;\n                }\n                else\n                {\n                    _4424 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4352, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4451;\n                if (abs(_4342) < 0.001000000047497451305389404296875)\n                {\n                    _4451 = _4363;\n                }\n                else\n                {\n                    _4451 = (_4424 - _4391) / _4342;\n                }\n                tau += (_4292 * max(_4451, 0.0));\n            }\n            vec4 _4474 = frag_color;\n            vec3 _4482 = mix(_4474.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4482.x;\n            frag_color.y = _4482.y;\n            frag_color.z = _4482.z;\n        }\n    }\n}\n\n",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[103];\nlayout(binding = 0) uniform sampler2D tex_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _143 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _149 = _143.y;\n    return vec2(_143.x, mix(_149, 1.0 - _149, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _192 = base_mode < 0.5;\n    bool _203;\n    if (!_192)\n    {\n        _203 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _203 = _192;\n    }\n    float _204;\n    if (_203)\n    {\n        _204 = shape_half.x;\n    }\n    else\n    {\n        _204 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _204);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = i.life;\n    s.color.y = i.life;\n    s.color.z = i.life;\n}\n\nvoid main()\n{\n    vec4 _238 = texture(tex_smp, uv);\n    vec3 param = _238.xyz;\n    float param_1 = xform.y;\n    vec3 _249 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_249, _238.w) * color;\n    float param_2 = 0.0;\n    vec4 _305 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_305);\n    fragment(param_3, param_4);\n    _305 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
