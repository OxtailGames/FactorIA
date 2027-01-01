{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "b5574d07b91d663032e15fb72c1ebfe85f7561d5e467ae21e59bb2be72a59635",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[107];\nuniform vec4 fa_material[3];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 8) uniform sampler2D fa_scene_tex_light_smp;\nlayout(binding = 9) uniform sampler2D fa_fg_tex_shadow_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1457 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1467 = _1457 + vec3(dot(_1457, _1457.yzx + vec3(33.3300018310546875)));\n    return fract((_1467.x + _1467.y) * _1467.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1551 = int(fa_fx_v + 0.5);\n    int t = _1551;\n    int param = _1551;\n    vec4 _1555 = fa_fx_texel(param);\n    vec4 h0 = _1555;\n    fa_fx_glyph = _1555.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1581 = t;\n        int _1582 = _1581 + int(h0.x - 0.5);\n        t = _1582;\n        int param_2 = _1582;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1590 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1595 = fa_fx_texel(param_4);\n    t += 3;\n    int _1602 = int(h0.x + 0.5);\n    fa_fx_mask = _1602;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1595.xy;\n    vec2 cell = gcell;\n    vec2 _1617;\n    if (fa_fx_glyph)\n    {\n        _1617 = gframe.xy;\n    }\n    else\n    {\n        _1617 = _1590.xy;\n    }\n    vec2 lo = _1617;\n    vec2 _1628;\n    if (fa_fx_glyph)\n    {\n        _1628 = gframe.zw;\n    }\n    else\n    {\n        _1628 = _1590.zw;\n    }\n    vec2 hi = _1628;\n    if (h0.y > 0.5)\n    {\n        vec2 _1644 = _1590.xy;\n        vec2 _1647 = _1590.zw;\n        vec2 _1651 = floor(((uv - _1644) / _1647) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1651;\n        vec2 _1658 = _1644 + (_1651 * _1647);\n        lo = _1658;\n        hi = _1658 + _1595.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1602 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1602 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1602 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1602 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1602 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1602 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1602 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1602 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1806 = (_1602 & 256) != 0;\n    if (_1806)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1602 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1830 = (_1602 & 1024) != 0;\n    if (_1830)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1842 = (_1602 & 2048) != 0;\n    if (_1842)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1854 = (_1602 & 4096) != 0;\n    if (_1854)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1602 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1602 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1602 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1602 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1933 = (_1602 & 131072) != 0;\n    if (_1933)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1602 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1962 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1842)\n        {\n            float _1976 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1981 = (lo + hi) * 0.5;\n            p = _1981 + ((p - _1981) * vec2(1.0 / _1976, _1976));\n        }\n        if (_1933)\n        {\n            float _2001;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _2001 = 1.0 - _1962.y;\n            }\n            else\n            {\n                _2001 = _1962.y;\n            }\n            float _2011 = clamp(_2001, 0.0, 1.0);\n            vec2 _5013 = p;\n            _5013.x = _5013.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _2011) * _2011) * fa_fx_upp.x);\n            p = _5013;\n        }\n        if (_1830)\n        {\n            vec2 _2045 = (p - lo) / fa_fx_upp;\n            float _2050 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _2054 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_2045.y * _2050) + _2054), fa_fx_wave.y * sin((_2045.x * _2050) + _2054)) * fa_fx_upp);\n        }\n        if (_1806)\n        {\n            float _2099 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_2099, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_2099 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _5022 = p;\n                _5022.x = _5022.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _5022;\n            }\n        }\n        if (_1854)\n        {\n            vec2 _2148 = (p - lo) / fa_fx_upp;\n            vec2 _2154 = (hi - lo) / fa_fx_upp;\n            vec2 _2173 = lo + ((floor((floor(_2148 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _2176 = _2148.x;\n            bool _2177 = _2176 >= 0.0;\n            bool _2183;\n            if (_2177)\n            {\n                _2183 = _2148.y >= 0.0;\n            }\n            else\n            {\n                _2183 = _2177;\n            }\n            bool _2191;\n            if (_2183)\n            {\n                _2191 = _2176 <= _2154.x;\n            }\n            else\n            {\n                _2191 = _2183;\n            }\n            bool _2199;\n            if (_2191)\n            {\n                _2199 = _2148.y <= _2154.y;\n            }\n            else\n            {\n                _2199 = _2191;\n            }\n            vec2 _2201;\n            if (_2199)\n            {\n                vec2 _2207 = fa_fx_upp * 0.5;\n                _2201 = clamp(_2173, lo + _2207, hi - _2207);\n            }\n            else\n            {\n                _2201 = _2173;\n            }\n            p = _2201;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _985 = fa_linear_to_srgb(param);\n        c = _985;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _993 = fa_srgb_to_linear(param_1);\n            c = _993;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _2223 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _2223.x);\n    }\n    vec3 param = _2223.xyz;\n    float param_1 = xform.y;\n    vec3 _2237 = fa_tex_fix(param, param_1);\n    return vec4(_2237, _2223.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _2249 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _2255 = _2249.x;\n    bool _2257 = p.x >= (fa_fx_lo.x - _2255);\n    bool _2268;\n    if (_2257)\n    {\n        _2268 = p.y >= (fa_fx_lo.y - _2249.y);\n    }\n    else\n    {\n        _2268 = _2257;\n    }\n    bool _2279;\n    if (_2268)\n    {\n        _2279 = p.x <= (fa_fx_hi.x + _2255);\n    }\n    else\n    {\n        _2279 = _2268;\n    }\n    bool _2290;\n    if (_2279)\n    {\n        _2290 = p.y <= (fa_fx_hi.y + _2249.y);\n    }\n    else\n    {\n        _2290 = _2279;\n    }\n    return _2290;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _1030 = fa_srgb_to_linear(param);\n        c = _1030;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _2304;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _2310 = fa_linear_to_srgb(param);\n            _2304 = _2310;\n        }\n        else\n        {\n            _2304 = c;\n        }\n        vec3 res = c;\n        int _2323 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2323; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2347 = fa_fx_texel(param_2);\n            vec3 param_3 = _2347.xyz;\n            vec3 _2362 = scene_rgb(param_3);\n            res = mix(res, _2362, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2304, fa_fx_texel(param_1).xyz))) * _2347.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _5038 = t;\n        _5038.w = 0.0;\n        t = _5038;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2432 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2436 = fa_fx_p - _2432;\n        vec2 param_2 = _2436;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2442 = fa_fx_p + _2432;\n        vec2 param_3 = _2442;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2436;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _5040 = tr;\n            _5040.w = 0.0;\n            tr = _5040;\n        }\n        vec2 param_5 = _2442;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _5042 = tb;\n            _5042.w = 0.0;\n            tb = _5042;\n        }\n        float _2471 = max(t.w, max(tr.w, tb.w));\n        vec3 _2492;\n        if (_2471 > 9.9999997473787516355514526367188e-06)\n        {\n            _2492 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2471);\n        }\n        else\n        {\n            _2492 = t.xyz;\n        }\n        t = vec4(_2492, _2471);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2515 = fa_fx_recolor(param_6);\n        vec4 _5053 = t;\n        _5053.x = _2515.x;\n        _5053.y = _2515.y;\n        _5053.z = _2515.z;\n        t = _5053;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _1004 = texture(tex_smp, p);\n    vec3 param = _1004.xyz;\n    float param_1 = xform.y;\n    vec3 _1014 = fa_tex_fix(param, param_1);\n    return vec4(_1014, _1004.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2527;\n    if (fa_fx_v > 0.5)\n    {\n        _2527 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2527 = tex_color(param);\n    }\n    return _2527;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3350 = (world_xy * quad_fs_params[101].xy) + quad_fs_params[101].zw;\n    vec4 _3357 = textureLod(fx_gi_tex_light_smp, _3350, 0.0);\n    float _3360 = _3350.x;\n    bool _3361 = _3360 >= 0.0;\n    bool _3367;\n    if (_3361)\n    {\n        _3367 = _3350.y >= 0.0;\n    }\n    else\n    {\n        _3367 = _3361;\n    }\n    bool _3373;\n    if (_3367)\n    {\n        _3373 = _3360 <= 1.0;\n    }\n    else\n    {\n        _3373 = _3367;\n    }\n    bool _3379;\n    if (_3373)\n    {\n        _3379 = _3350.y <= 1.0;\n    }\n    else\n    {\n        _3379 = _3373;\n    }\n    bool _3386;\n    if (_3379)\n    {\n        _3386 = _3357.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3386 = _3379;\n    }\n    vec3 _3387;\n    if (_3386)\n    {\n        _3387 = (_3357.xyz / vec3(_3357.w)) * quad_fs_params[102].x;\n    }\n    else\n    {\n        _3387 = vec3(0.0);\n    }\n    return _3387;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _504 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_504.x * 255.0) + 0.5) * 256.0) + floor((_504.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _601 = floor(tt);\n    float _611 = _601 - (1024.0 * floor(_601 * 0.0009765625));\n    float _614 = _611 + 1.0;\n    float i1 = _614;\n    if (_614 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _611;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _601);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _651 = length(d);\n    float result = 1.0;\n    if (_651 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _662 = atan(d.y, d.x);\n        float a = _662;\n        float _665;\n        if (_662 < 0.0)\n        {\n            _665 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _665 = a;\n        }\n        a = _665;\n        float _675 = _665 * 162.9746551513671875;\n        float _684 = min((size * 10.0) / _651, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _709 = floor(_675 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _684));\n            float param = v;\n            float param_1 = _709 - (1024.0 * floor(_709 * 0.0009765625));\n            float _723 = shadow_texel(param, param_1) * radius;\n            if (_723 < _651)\n            {\n                sum += _723;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _754 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _651)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _772 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _778 = 1.0 - (0.800000011920928955078125 * abs(_772));\n                float param_2 = v;\n                float param_3 = _675 + (_772 * _754);\n                float param_4 = _651;\n                float param_5 = radius;\n                acc += (_778 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _778;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _525 = length(d);\n    if (_525 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _536 = atan(d.y, d.x);\n    float a = _536;\n    float _539;\n    if (_536 < 0.0)\n    {\n        _539 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _539 = a;\n    }\n    a = _539;\n    float _551 = _539 * 162.9746551513671875;\n    float _556 = min(floor(_551), 1023.0);\n    float _563 = _556 + 1.0;\n    float i1 = _563;\n    if (_563 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _556;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _525) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _525) + 0.5, 0.0, 1.0), _551 - _556);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _858 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _862 = _858.x + 0.5;\n    vec2 c = vec2(_862, 0.5 - _858.y);\n    bool _870 = _862 >= 0.0;\n    bool _876;\n    if (_870)\n    {\n        _876 = c.x <= 1.0;\n    }\n    else\n    {\n        _876 = _870;\n    }\n    bool _882;\n    if (_876)\n    {\n        _882 = c.y >= 0.0;\n    }\n    else\n    {\n        _882 = _876;\n    }\n    bool _888;\n    if (_882)\n    {\n        _888 = c.y <= 1.0;\n    }\n    else\n    {\n        _888 = _882;\n    }\n    vec2 _890 = c;\n    vec2 _895 = clamp(_890, vec2(0.001953125), vec2(0.998046875));\n    c = _895;\n    return vec3(cell.x + (_895.x * cell.w), cell.y + (_895.y * cell.z), float(_888));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 65].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 65];\n    vec4 param_1 = quad_fs_params[i * 1 + 81];\n    vec2 param_2 = d;\n    vec3 _3325 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _3325.xy, 0.0);\n    return cookie_value(param_3) * _3325.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3409 = quad_fs_params[0].y > 0.5;\n    if (_3409)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3445 = fa_tex_fix(param, param_1);\n        vec3 _3448 = (_3445 * 2.0) - vec3(1.0);\n        float _3455 = cos(params.y);\n        float _3457 = sin(params.y);\n        n = normalize(vec3((vec2(_3455, _3457) * _3448.x) + ((vec2(-_3457, _3455) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3448.y), max(_3448.z, 0.0500000007450580596923828125)));\n    }\n    bool _3490 = !_3409;\n    bool _3496;\n    if (_3490)\n    {\n        _3496 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3496 = _3490;\n    }\n    vec3 _3499;\n    if (_3496)\n    {\n        _3499 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3499 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3499;\n    if (quad_fs_params[102].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3524;\n    if (_3496)\n    {\n        _3524 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3524 = _3496;\n    }\n    if (_3524)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3650;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3561;\n        if (!_3496)\n        {\n            _3561 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3561 = _3496;\n        }\n        if (_3561)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3587 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3587) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3606 = vec3(_3587, quad_fs_params[i * 1 + 5].z);\n            l = _3606 / vec3(max(length(_3606), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3587;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3587;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3409)\n        {\n            _3650 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3650 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3650));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3909 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3913 = uv * _3909;\n    float _3919 = _3909.x;\n    float _3921 = _3909.y;\n    float _3923 = clamp(shape_rs.x, 0.0, min(_3919, _3921));\n    vec2 _3934 = (abs(_3913) - _3909) + vec2(_3923);\n    float d = (length(max(_3934, vec2(0.0))) + min(max(_3934.x, _3934.y), 0.0)) - _3923;\n    float ax = params.y;\n    bool _3955 = params.y > 15.0;\n    if (_3955)\n    {\n        ax -= 20.0;\n    }\n    float _3966;\n    if (ax <= (-1.5))\n    {\n        _3966 = (-2.0) - ax;\n    }\n    else\n    {\n        _3966 = 0.0;\n    }\n    if (_3966 > 0.0)\n    {\n        float _3980 = _3966 * 0.5;\n        d = abs(d + _3980) - _3980;\n    }\n    float _3988 = fwidth(d);\n    float _3989 = max(_3988, 9.9999997473787516355514526367188e-05);\n    float _3999 = clamp(0.5 - (d / max(shape_rs.y, _3989)), 0.0, 1.0);\n    float _4004;\n    if (shape_rs.y > _3989)\n    {\n        _4004 = (_3999 * _3999) * (3.0 - (2.0 * _3999));\n    }\n    else\n    {\n        _4004 = _3999;\n    }\n    vec4 c = color;\n    bool _4024 = (_3966 <= 0.0) && (ax > (-0.5));\n    if (_4024)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _4038 = cos(ax);\n            float _4040 = sin(ax);\n            g = ((dot(_3913, vec2(_4038, _4040)) / max((abs(_4038) * _3919) + (abs(_4040) * _3921), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3955)\n        {\n            vec4 _4083 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _4083;\n            vec3 param = _4083.xyz;\n            float param_1 = xform.y;\n            vec3 _4090 = fa_tex_fix(param, param_1);\n            vec4 _5118 = c;\n            _5118.x = _4090.x;\n            _5118.y = _4090.y;\n            _5118.z = _4090.z;\n            c = _5118;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _4102 = scene_rgb(param_2);\n            vec4 _4127 = mix(vec4(color.xyz * color.w, color.w), vec4(_4102 * color2.w, color2.w), vec4(g));\n            float _4129 = _4127.w;\n            vec3 _4131;\n            if (_4129 > 9.9999997473787516355514526367188e-06)\n            {\n                _4131 = _4127.xyz / vec3(_4129);\n            }\n            else\n            {\n                _4131 = color.xyz;\n            }\n            c = vec4(_4131, _4129);\n        }\n    }\n    vec4 _5127 = c;\n    _5127.w = _5127.w * _4004;\n    c = _5127;\n    if (_4024 || (shape_rs.y > 0.0))\n    {\n        float _4176 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _4185 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _4185 + vec3(_4176 * 0.0039215688593685626983642578125);\n            vec3 _4191 = fa_srgb_to_linear(param_4);\n            vec4 _5130 = c;\n            _5130.x = _4191.x;\n            _5130.y = _4191.y;\n            _5130.z = _4191.z;\n            c = _5130;\n        }\n        else\n        {\n            vec4 _4201 = c;\n            vec3 _4204 = _4201.xyz + vec3(_4176 * 0.0039215688593685626983642578125);\n            vec4 _5137 = _4201;\n            _5137.x = _4204.x;\n            _5137.y = _4204.y;\n            _5137.z = _4204.z;\n            c = _5137;\n        }\n        vec4 _5142 = c;\n        _5142.w = clamp(_5142.w + ((_4176 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _5142.w)), 0.0, 1.0);\n        c = _5142;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3687 = vec2(quad_fs_params[64].x, 0.0);\n    vec4 _3691 = textureGrad(tex_smp, fa_fx_p - _3687, fa_fx_ddx, fa_fx_ddy);\n    float _3692 = _3691.w;\n    vec4 _3704 = textureGrad(tex_smp, fa_fx_p + _3687, fa_fx_ddx, fa_fx_ddy);\n    float _3705 = _3704.w;\n    vec2 _3713 = vec2(0.0, quad_fs_params[64].y);\n    vec4 _3717 = textureGrad(tex_smp, fa_fx_p - _3713, fa_fx_ddx, fa_fx_ddy);\n    float _3718 = _3717.w;\n    vec4 _3730 = textureGrad(tex_smp, fa_fx_p + _3713, fa_fx_ddx, fa_fx_ddy);\n    float _3731 = _3730.w;\n    float _3746 = _3692 - _3705;\n    float _3749 = _3731 - _3718;\n    float _3759 = cos(params.y);\n    float _3761 = sin(params.y);\n    vec2 _3787 = ((vec2(_3759, _3761) * _3746) + ((vec2(-_3761, _3759) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3749)) / vec2(max(length(vec2(_3746, _3749)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3833 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3836 = length(_3833);\n            att = pow(clamp(1.0 - (_3836 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3833 / vec2(max(_3836, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3833;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3833;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3787, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[63].xyz) * (a0 * (1.0 - min(min(_3692, _3705), min(_3718, _3731))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _1096 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _1100 = _1096.y;\n    return vec2(_1096.x, mix(_1100, 1.0 - _1100, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _1136 = base_mode < 0.5;\n    bool _1147;\n    if (!_1136)\n    {\n        _1147 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _1147 = _1136;\n    }\n    float _1148;\n    if (_1147)\n    {\n        _1148 = shape_half.x;\n    }\n    else\n    {\n        _1148 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _1148);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_scene_color(vec2 uv_1)\n{\n    if (quad_fs_params[97].x <= 0.0)\n    {\n        return vec4(0.0);\n    }\n    vec2 _1062 = (uv_1 * quad_fs_params[97].xy) + quad_fs_params[97].zw;\n    float _1064 = _1062.y;\n    _1062.y = mix(_1064, 1.0 - _1064, quad_fs_params[60].z);\n    return textureLod(fa_scene_tex_light_smp, clamp(_1062, vec2(0.0), vec2(1.0)), 0.0);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec2 param = i.screen_uv + vec2(fa_material[1].x, fa_material[2].x);\n    s.color = vec4(mix(s.color.xyz, fa_scene_color(param).xyz, vec3(fa_material[0].x)), s.color.w);\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _1215 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _1220;\n    if (fa_fx_glyph)\n    {\n        _1220 = _1215.x;\n    }\n    else\n    {\n        _1220 = _1215.w;\n    }\n    bool _1233 = p.x >= lo.x;\n    bool _1241;\n    if (_1233)\n    {\n        _1241 = p.y >= lo.y;\n    }\n    else\n    {\n        _1241 = _1233;\n    }\n    bool _1249;\n    if (_1241)\n    {\n        _1249 = p.x <= hi.x;\n    }\n    else\n    {\n        _1249 = _1241;\n    }\n    bool _1257;\n    if (_1249)\n    {\n        _1257 = p.y <= hi.y;\n    }\n    else\n    {\n        _1257 = _1249;\n    }\n    return _1257 ? _1220 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1481 = floor(p);\n    vec2 _1484 = fract(p);\n    vec2 _1493 = (_1484 * _1484) * (vec2(3.0) - (_1484 * 2.0));\n    vec2 param = _1481;\n    vec2 param_1 = _1481 + vec2(1.0, 0.0);\n    float _1504 = _1493.x;\n    vec2 param_2 = _1481 + vec2(0.0, 1.0);\n    vec2 param_3 = _1481 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1504), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1504), _1493.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _1266 = float((i % 3) - 1);\n    vec2 d = vec2(_1266, float((i / 3) - 1));\n    bool _1274 = _1266 != 0.0;\n    bool _1280;\n    if (_1274)\n    {\n        _1280 = d.y != 0.0;\n    }\n    else\n    {\n        _1280 = _1274;\n    }\n    if (_1280 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1310;\n    float _1361;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _1310 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _1310 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1310;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1310) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1359 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1361 = min(m, _1359);\n            }\n            else\n            {\n                _1361 = max(m, _1359);\n            }\n            m = _1361;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1382 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1398 = (radius * float(k)) / _1382;\n        float _1405 = 1.0 - (float(k - 1) / _1382);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1398) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1405 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1382 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2551 = fa_fx_p - fa_fx_lo;\n    vec2 _2556 = _2551 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2560 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2561 = fa_fx_lo - _2560;\n    vec2 _2566 = fa_fx_hi + _2560;\n    bool _2572 = fa_fx_p.x >= _2561.x;\n    bool _2580;\n    if (_2572)\n    {\n        _2580 = fa_fx_p.y >= _2561.y;\n    }\n    else\n    {\n        _2580 = _2572;\n    }\n    bool _2588;\n    if (_2580)\n    {\n        _2588 = fa_fx_p.x <= _2566.x;\n    }\n    else\n    {\n        _2588 = _2580;\n    }\n    bool _2596;\n    if (_2588)\n    {\n        _2596 = fa_fx_p.y <= _2566.y;\n    }\n    else\n    {\n        _2596 = _2588;\n    }\n    bool inside = _2596;\n    bool _2598 = !_2596;\n    bool _2604;\n    if (_2598)\n    {\n        _2604 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2604 = _2598;\n    }\n    if (_2604)\n    {\n        vec2 _2611 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2611;\n        bool _2616 = fa_fx_in(param);\n        bool _2625;\n        if (!_2616)\n        {\n            vec2 param_1 = fa_fx_p + _2611;\n            _2625 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2625 = _2616;\n        }\n        inside = _2625;\n    }\n    float _2628;\n    if (inside)\n    {\n        _2628 = c.w;\n    }\n    else\n    {\n        _2628 = 0.0;\n    }\n    float alpha = _2628;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2561;\n    vec2 param_4 = _2566;\n    float _2645 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2551) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2688 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2695 = smoothstep(_2688, _2688 + 0.0199999995529651641845703125, n);\n        float _2699 = _2688 + fa_fx_dis_b.x;\n        alpha *= _2695;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2719 = scene_rgb(param_6);\n        rgb = mix(rgb, _2719, vec3(((1.0 - smoothstep(_2699, _2699 + 0.0199999995529651641845703125, n)) * _2695) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2758 = ((dot(_2556 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2769 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2775 = smoothstep(_2769, _2769 + 0.0199999995529651641845703125, _2758);\n        float _2779 = _2769 + fa_fx_burn_c.x;\n        alpha *= _2775;\n        vec3 _2819 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2823 = scene_rgb(param_7);\n        vec3 _2826 = mix(_2819, _2823, vec3((((1.0 - smoothstep(_2779, _2779 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2758)) * _2775) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2826;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2831 = scene_rgb(param_8);\n        rgb = mix(_2826, _2831, vec3(((1.0 - smoothstep(_2779, _2779 + 0.0199999995529651641845703125, _2758)) * _2775) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2852 = cos(fa_fx_grad_b.w);\n            float _2855 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2556 - vec2(0.5), vec2(_2852, _2855)) / ((abs(_2852) + abs(_2855)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2883 = scene_rgb(param_9);\n            rgb = mix(rgb, _2883, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2918 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2934 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2934 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2918))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2918), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2561;\n            vec2 param_14 = _2566;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2993 = scene_rgb(param_19);\n            rgb = mix(rgb, _2993, vec3((_2645 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _3012 = scene_rgb(param_20);\n            rgb = mix(rgb, _3012, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _3045 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _3050 = 0.5 * _3045;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _3068 = scene_rgb(param_21);\n            rgb = mix(rgb, _3068, vec3((1.0 - smoothstep(0.0, _3050, abs(((dot(_2556 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _3045, 1.0 + _3050, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _3084 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _3102 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _3106 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _3106;\n            vec2 param_23 = _2561;\n            vec2 param_24 = _2566;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _3102; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _3106 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2561;\n                vec2 param_29 = _2566;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _3158 = ((s / (2.0 + float(_3102))) * fa_fx_shad_a.w) * _3084;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _3162 = scene_rgb(param_30);\n            acc = vec4(_3162 * _3158, _3158);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2561;\n            vec2 param_33 = _2566;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _3198 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _3084;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _3202 = scene_rgb(param_37);\n            acc = vec4(_3202 * _3198, _3198) + (acc * (1.0 - _3198));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2561;\n            vec2 param_40 = _2566;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _3247 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2645)) * fa_fx_outl_a.w) * _3084;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _3251 = scene_rgb(param_45);\n            acc = vec4(_3251 * _3247, _3247) + (acc * (1.0 - _3247));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _3276 = acc;\n    vec4 _3280 = vec4(rgb * alpha, alpha) + (_3276 * (1.0 - alpha));\n    acc = _3280;\n    vec3 _3284;\n    if (_3280.w > 9.9999997473787516355514526367188e-06)\n    {\n        _3284 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _3284 = rgb;\n    }\n    return vec4(_3284, acc.w);\n}\n\nvec4 fa_fog_slice(vec4 g0, vec4 g1, int k, vec2 s)\n{\n    int _203 = int(g0.w);\n    vec2 _219 = clamp((s * g0.xy) - vec2(0.5), vec2(0.0), g0.xy - vec2(1.0));\n    ivec2 _224 = ivec2(_219);\n    ivec2 _235 = min((_224 + ivec2(1)), (ivec2(g0.xy) - ivec2(1)));\n    vec2 _240 = _219 - vec2(_224);\n    ivec2 _266 = ivec2((k - ((k / _203) * _203)) * int(g0.x), ((k / _203) * int(g0.y)) + int(g1.w));\n    vec4 _298 = vec4(_240.x);\n    return mix(mix(texelFetch(fa_fg_tex_shadow_smp, _266 + _224, 0), texelFetch(fa_fg_tex_shadow_smp, _266 + ivec2(_235.x, _224.y), 0), _298), mix(texelFetch(fa_fg_tex_shadow_smp, _266 + ivec2(_224.x, _235.y), 0), texelFetch(fa_fg_tex_shadow_smp, _266 + _235, 0), _298), vec4(_240.y));\n}\n\nvec4 fa_fog_read(vec4 g0, vec4 g1, vec2 s, float r)\n{\n    float _344 = clamp(r, 0.0, g1.y);\n    float _349;\n    if (_344 < g1.x)\n    {\n        _349 = _344 / g1.x;\n    }\n    else\n    {\n        _349 = 1.0 + (((g0.z - 1.0) * log(_344 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _374 = g0.z - 1.0;\n    int _376 = int(clamp(floor(_349), 0.0, _374));\n    float _380;\n    if (_376 == 0)\n    {\n        _380 = 0.0;\n    }\n    else\n    {\n        _380 = g1.x * exp((g1.z * float(_376 - 1)) / _374);\n    }\n    float _418 = clamp((_344 - _380) / max((g1.x * exp((g1.z * float(_376)) / _374)) - _380, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    vec4 lo = vec4(0.0);\n    if (_376 > 0)\n    {\n        vec4 param = g0;\n        vec4 param_1 = g1;\n        int param_2 = _376 - 1;\n        vec2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    vec4 param_4 = g0;\n    vec4 param_5 = g1;\n    int param_6 = _376;\n    vec2 param_7 = s;\n    vec4 _444 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _447 = _444.w;\n    float _451 = max(_447 - lo.w, 0.0);\n    float _455;\n    if (_451 > 9.9999997473787516355514526367188e-05)\n    {\n        float _459 = -_451;\n        _455 = (1.0 - exp(_459 * _418)) / (1.0 - exp(_459));\n    }\n    else\n    {\n        _455 = _418;\n    }\n    return vec4(mix(lo.xyz, _444.xyz, vec3(_455)), exp(-mix(lo.w, _447, _418)));\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _4230 = fa_fx_v > 0.5;\n    if (_4230)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _4242 = params.x > 31.5;\n    if (_4242)\n    {\n        mode -= 32.0;\n    }\n    float _4250 = mode;\n    bool _4252 = _4250 > 15.5;\n    if (_4252)\n    {\n        mode -= 16.0;\n    }\n    float _4260 = mode;\n    bool _4262 = _4260 > 7.5;\n    if (_4262)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_4252)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_4252)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _4320 = fa_fx_color();\n                vec4 _4322 = _4320 * color;\n                vec4 param_4 = _4322;\n                float param_5 = mode;\n                float _4329 = _4322.w;\n                frag_color = vec4(lit_color(param_4, param_5), _4329);\n                if (quad_fs_params[63].w > 0.5)\n                {\n                    float param_6 = _4329;\n                    float param_7 = mode;\n                    vec4 _4345 = frag_color;\n                    vec3 _4347 = _4345.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4347.x;\n                    frag_color.y = _4347.y;\n                    frag_color.z = _4347.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_4230)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4369 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4373 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4373 * _4369.xyz, color.w * _4369.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4405 = length(uv);\n                    float _4408 = fwidth(_4405);\n                    float _4409 = max(_4408, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4405) / _4409) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4405) / _4409) + 0.5, 0.0, 1.0) * clamp(((_4405 - params.y) / _4409) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4449 = clamp(1.0 - _4405, 0.0, 1.0);\n                            cov = (_4449 * _4449) * (3.0 - (2.0 * _4449));\n                        }\n                    }\n                    vec3 _4458;\n                    if (_4252)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4458 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4458 = color.xyz;\n                    }\n                    frag_color = vec4(_4458, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[61].w > 0.5)\n    {\n        vec3 e = quad_fs_params[61].xyz;\n        if (quad_fs_params[61].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[62].xy) + quad_fs_params[62].zw, fa_fx_ddx * quad_fs_params[62].xy, fa_fx_ddy * quad_fs_params[62].xy).xyz;\n            float param_12 = quad_fs_params[61].w - 2.0;\n            vec3 _4522 = fa_tex_fix(param_11, param_12);\n            e *= _4522;\n        }\n        vec4 _4526 = frag_color;\n        vec3 _4528 = _4526.xyz + e;\n        frag_color.x = _4528.x;\n        frag_color.y = _4528.y;\n        frag_color.z = _4528.z;\n    }\n    float param_13 = mode;\n    QuadInput _4538 = fa_quad_input(param_13);\n    vec4 _4939 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(fa_fx_p, _4538.color, _4538.world_pos, _4538.screen_uv, _4538.time, _4538.mode, _4538.custom, _4538.life);\n    QuadSurface param_15 = QuadSurface(_4939);\n    fragment(param_14, param_15);\n    _4939 = param_15.color;\n    frag_color = param_15.color;\n    if (_4230)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_4242)\n    {\n        vec4 _4563 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4568 = scene_rgb(param_17);\n        vec3 _4572 = mix(_4563.xyz, _4568, vec3(color2.w));\n        frag_color.x = _4572.x;\n        frag_color.y = _4572.y;\n        frag_color.z = _4572.z;\n    }\n    if (_4262)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4595 = quad_fs_params[53].w > 0.0;\n    bool _4603;\n    if (!_4595)\n    {\n        _4603 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4603 = _4595;\n    }\n    if (_4603)\n    {\n        vec3 _4617 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4623 = dot(_4617, quad_fs_params[55].xyz);\n        bool _4627 = quad_fs_params[55].w > 0.5;\n        float _4628;\n        if (_4627)\n        {\n            _4628 = _4623;\n        }\n        else\n        {\n            _4628 = length(_4617);\n        }\n        float _4640 = _4628 - quad_fs_params[54].x;\n        if (_4640 > 0.0)\n        {\n            float _4649 = quad_fs_params[53].w * _4640;\n            float tau = _4649 * _4649;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4665;\n                if (_4627)\n                {\n                    _4665 = world_xy.y - (quad_fs_params[55].y * _4623);\n                }\n                else\n                {\n                    _4665 = quad_fs_params[56].y;\n                }\n                float _4686 = mix(_4665, world_xy.y, clamp(quad_fs_params[54].x / _4628, 0.0, 1.0));\n                float _4690 = world_xy.y - _4686;\n                float _4695 = _4686 - quad_fs_params[54].z;\n                float _4700 = world_xy.y - quad_fs_params[54].z;\n                bool _4703 = _4695 <= 0.0;\n                bool _4704 = !_4703;\n                bool _4710;\n                if (_4704)\n                {\n                    _4710 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4710 = _4703;\n                }\n                float _4711;\n                if (_4710)\n                {\n                    _4711 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4711 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4695, 80.0));\n                }\n                bool _4738;\n                if (_4704)\n                {\n                    _4738 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4738 = _4703;\n                }\n                float _4739;\n                if (_4738)\n                {\n                    _4739 = quad_fs_params[54].y * _4695;\n                }\n                else\n                {\n                    _4739 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4695, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4764 = _4700 <= 0.0;\n                bool _4771;\n                if (!_4764)\n                {\n                    _4771 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4771 = _4764;\n                }\n                float _4772;\n                if (_4771)\n                {\n                    _4772 = quad_fs_params[54].y * _4700;\n                }\n                else\n                {\n                    _4772 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4700, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4799;\n                if (abs(_4690) < 0.001000000047497451305389404296875)\n                {\n                    _4799 = _4711;\n                }\n                else\n                {\n                    _4799 = (_4772 - _4739) / _4690;\n                }\n                tau += (_4640 * max(_4799, 0.0));\n            }\n            vec4 _4822 = frag_color;\n            vec3 _4830 = mix(_4822.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4830.x;\n            frag_color.y = _4830.y;\n            frag_color.z = _4830.z;\n        }\n    }\n    if (quad_fs_params[103].x > 0.0)\n    {\n        vec4 param_18 = quad_fs_params[103];\n        vec4 param_19 = quad_fs_params[104];\n        vec2 param_20 = (gl_FragCoord.xy - quad_fs_params[105].xy) * quad_fs_params[105].zw;\n        float param_21 = length(vec3(world_xy, world_z) - quad_fs_params[106].xyz);\n        vec4 _4877 = fa_fog_read(param_18, param_19, param_20, param_21);\n        vec3 _4882;\n        if (quad_fs_params[106].w < 0.5)\n        {\n            _4882 = _4877.xyz;\n        }\n        else\n        {\n            vec3 _4891;\n            if (quad_fs_params[106].w < 1.5)\n            {\n                _4891 = vec3(0.0);\n            }\n            else\n            {\n                _4891 = vec3(1.0 - _4877.w);\n            }\n            _4882 = _4891;\n        }\n        vec4 _4901 = frag_color;\n        vec3 _4907 = (_4901.xyz * _4877.w) + _4882;\n        frag_color.x = _4907.x;\n        frag_color.y = _4907.y;\n        frag_color.z = _4907.z;\n    }\n}\n\n",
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
            "size": 1712,
            "struct_name": "quad_fs_params",
            "inst_name": "_1043",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 107,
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
            "inst_name": "_1165",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_fg_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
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
            "sampler_type": "nonfiltering"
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
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_fg_tex_shadow_smp",
            "view_name": "fa_fg_tex",
            "sampler_name": "shadow_smp",
            "view_slot": 24,
            "sampler_slot": 2,
            "glsl_name": "fa_fg_tex_shadow_smp"
          }
        ]
      }
    },
    "quad_plain": {
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[107];\nuniform vec4 fa_material[3];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D fa_scene_tex_light_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _106 = fa_linear_to_srgb(param);\n        c = _106;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _115 = fa_srgb_to_linear(param_1);\n            c = _115;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _195 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _199 = _195.y;\n    return vec2(_195.x, mix(_199, 1.0 - _199, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _239 = base_mode < 0.5;\n    bool _250;\n    if (!_239)\n    {\n        _250 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _250 = _239;\n    }\n    float _251;\n    if (_250)\n    {\n        _251 = shape_half.x;\n    }\n    else\n    {\n        _251 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _251);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_scene_color(vec2 uv_1)\n{\n    if (quad_fs_params[97].x <= 0.0)\n    {\n        return vec4(0.0);\n    }\n    vec2 _152 = (uv_1 * quad_fs_params[97].xy) + quad_fs_params[97].zw;\n    float _155 = _152.y;\n    _152.y = mix(_155, 1.0 - _155, quad_fs_params[60].z);\n    return textureLod(fa_scene_tex_light_smp, clamp(_152, vec2(0.0), vec2(1.0)), 0.0);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec2 param = i.screen_uv + vec2(fa_material[1].x, fa_material[2].x);\n    s.color = vec4(mix(s.color.xyz, fa_scene_color(param).xyz, vec3(fa_material[0].x)), s.color.w);\n}\n\nvoid main()\n{\n    vec4 _302 = texture(tex_smp, uv);\n    vec3 param = _302.xyz;\n    float param_1 = xform.y;\n    vec3 _313 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_313, _302.w) * color;\n    float param_2 = 0.0;\n    vec4 _367 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_367);\n    fragment(param_3, param_4);\n    _367 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "size": 1712,
            "struct_name": "quad_fs_params",
            "inst_name": "_130",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 107,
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
