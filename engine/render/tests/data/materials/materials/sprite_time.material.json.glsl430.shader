{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "b5574d07b91d663032e15fb72c1ebfe85f7561d5e467ae21e59bb2be72a59635",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nuniform vec4 vs_params[8];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _171 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _176 = _171;\n        _176.x = _82.x;\n        _176.y = _82.y;\n        _176.z = _82.z;\n        _171 = _176;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _171;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[107];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 8) uniform sampler2D fa_fg_tex_shadow_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1399 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1409 = _1399 + vec3(dot(_1399, _1399.yzx + vec3(33.3300018310546875)));\n    return fract((_1409.x + _1409.y) * _1409.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1494 = int(fa_fx_v + 0.5);\n    int t = _1494;\n    int param = _1494;\n    vec4 _1498 = fa_fx_texel(param);\n    vec4 h0 = _1498;\n    fa_fx_glyph = _1498.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1524 = t;\n        int _1525 = _1524 + int(h0.x - 0.5);\n        t = _1525;\n        int param_2 = _1525;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1533 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1538 = fa_fx_texel(param_4);\n    t += 3;\n    int _1545 = int(h0.x + 0.5);\n    fa_fx_mask = _1545;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1538.xy;\n    vec2 cell = gcell;\n    vec2 _1560;\n    if (fa_fx_glyph)\n    {\n        _1560 = gframe.xy;\n    }\n    else\n    {\n        _1560 = _1533.xy;\n    }\n    vec2 lo = _1560;\n    vec2 _1571;\n    if (fa_fx_glyph)\n    {\n        _1571 = gframe.zw;\n    }\n    else\n    {\n        _1571 = _1533.zw;\n    }\n    vec2 hi = _1571;\n    if (h0.y > 0.5)\n    {\n        vec2 _1587 = _1533.xy;\n        vec2 _1590 = _1533.zw;\n        vec2 _1594 = floor(((uv - _1587) / _1590) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1594;\n        vec2 _1601 = _1587 + (_1594 * _1590);\n        lo = _1601;\n        hi = _1601 + _1538.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1545 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1545 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1545 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1545 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1545 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1545 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1545 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1545 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1749 = (_1545 & 256) != 0;\n    if (_1749)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1545 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1773 = (_1545 & 1024) != 0;\n    if (_1773)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1785 = (_1545 & 2048) != 0;\n    if (_1785)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1797 = (_1545 & 4096) != 0;\n    if (_1797)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1545 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1545 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1545 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1545 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1876 = (_1545 & 131072) != 0;\n    if (_1876)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1545 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1905 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1785)\n        {\n            float _1919 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1924 = (lo + hi) * 0.5;\n            p = _1924 + ((p - _1924) * vec2(1.0 / _1919, _1919));\n        }\n        if (_1876)\n        {\n            float _1944;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1944 = 1.0 - _1905.y;\n            }\n            else\n            {\n                _1944 = _1905.y;\n            }\n            float _1954 = clamp(_1944, 0.0, 1.0);\n            vec2 _4953 = p;\n            _4953.x = _4953.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1954) * _1954) * fa_fx_upp.x);\n            p = _4953;\n        }\n        if (_1773)\n        {\n            vec2 _1988 = (p - lo) / fa_fx_upp;\n            float _1993 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1997 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_1988.y * _1993) + _1997), fa_fx_wave.y * sin((_1988.x * _1993) + _1997)) * fa_fx_upp);\n        }\n        if (_1749)\n        {\n            float _2042 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_2042, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_2042 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4962 = p;\n                _4962.x = _4962.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4962;\n            }\n        }\n        if (_1797)\n        {\n            vec2 _2091 = (p - lo) / fa_fx_upp;\n            vec2 _2097 = (hi - lo) / fa_fx_upp;\n            vec2 _2116 = lo + ((floor((floor(_2091 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _2119 = _2091.x;\n            bool _2120 = _2119 >= 0.0;\n            bool _2126;\n            if (_2120)\n            {\n                _2126 = _2091.y >= 0.0;\n            }\n            else\n            {\n                _2126 = _2120;\n            }\n            bool _2134;\n            if (_2126)\n            {\n                _2134 = _2119 <= _2097.x;\n            }\n            else\n            {\n                _2134 = _2126;\n            }\n            bool _2142;\n            if (_2134)\n            {\n                _2142 = _2091.y <= _2097.y;\n            }\n            else\n            {\n                _2142 = _2134;\n            }\n            vec2 _2144;\n            if (_2142)\n            {\n                vec2 _2150 = fa_fx_upp * 0.5;\n                _2144 = clamp(_2116, lo + _2150, hi - _2150);\n            }\n            else\n            {\n                _2144 = _2116;\n            }\n            p = _2144;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _982 = fa_linear_to_srgb(param);\n        c = _982;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _990 = fa_srgb_to_linear(param_1);\n            c = _990;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _2166 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _2166.x);\n    }\n    vec3 param = _2166.xyz;\n    float param_1 = xform.y;\n    vec3 _2180 = fa_tex_fix(param, param_1);\n    return vec4(_2180, _2166.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _2192 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _2198 = _2192.x;\n    bool _2200 = p.x >= (fa_fx_lo.x - _2198);\n    bool _2211;\n    if (_2200)\n    {\n        _2211 = p.y >= (fa_fx_lo.y - _2192.y);\n    }\n    else\n    {\n        _2211 = _2200;\n    }\n    bool _2222;\n    if (_2211)\n    {\n        _2222 = p.x <= (fa_fx_hi.x + _2198);\n    }\n    else\n    {\n        _2222 = _2211;\n    }\n    bool _2233;\n    if (_2222)\n    {\n        _2233 = p.y <= (fa_fx_hi.y + _2192.y);\n    }\n    else\n    {\n        _2233 = _2222;\n    }\n    return _2233;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _1027 = fa_srgb_to_linear(param);\n        c = _1027;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _2247;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _2253 = fa_linear_to_srgb(param);\n            _2247 = _2253;\n        }\n        else\n        {\n            _2247 = c;\n        }\n        vec3 res = c;\n        int _2266 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2266; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2290 = fa_fx_texel(param_2);\n            vec3 param_3 = _2290.xyz;\n            vec3 _2305 = scene_rgb(param_3);\n            res = mix(res, _2305, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2247, fa_fx_texel(param_1).xyz))) * _2290.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4978 = t;\n        _4978.w = 0.0;\n        t = _4978;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2375 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2379 = fa_fx_p - _2375;\n        vec2 param_2 = _2379;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2385 = fa_fx_p + _2375;\n        vec2 param_3 = _2385;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2379;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4980 = tr;\n            _4980.w = 0.0;\n            tr = _4980;\n        }\n        vec2 param_5 = _2385;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4982 = tb;\n            _4982.w = 0.0;\n            tb = _4982;\n        }\n        float _2414 = max(t.w, max(tr.w, tb.w));\n        vec3 _2435;\n        if (_2414 > 9.9999997473787516355514526367188e-06)\n        {\n            _2435 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2414);\n        }\n        else\n        {\n            _2435 = t.xyz;\n        }\n        t = vec4(_2435, _2414);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2458 = fa_fx_recolor(param_6);\n        vec4 _4993 = t;\n        _4993.x = _2458.x;\n        _4993.y = _2458.y;\n        _4993.z = _2458.z;\n        t = _4993;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _1001 = texture(tex_smp, p);\n    vec3 param = _1001.xyz;\n    float param_1 = xform.y;\n    vec3 _1011 = fa_tex_fix(param, param_1);\n    return vec4(_1011, _1001.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2470;\n    if (fa_fx_v > 0.5)\n    {\n        _2470 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2470 = tex_color(param);\n    }\n    return _2470;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3293 = (world_xy * quad_fs_params[101].xy) + quad_fs_params[101].zw;\n    vec4 _3300 = textureLod(fx_gi_tex_light_smp, _3293, 0.0);\n    float _3303 = _3293.x;\n    bool _3304 = _3303 >= 0.0;\n    bool _3310;\n    if (_3304)\n    {\n        _3310 = _3293.y >= 0.0;\n    }\n    else\n    {\n        _3310 = _3304;\n    }\n    bool _3316;\n    if (_3310)\n    {\n        _3316 = _3303 <= 1.0;\n    }\n    else\n    {\n        _3316 = _3310;\n    }\n    bool _3322;\n    if (_3316)\n    {\n        _3322 = _3293.y <= 1.0;\n    }\n    else\n    {\n        _3322 = _3316;\n    }\n    bool _3329;\n    if (_3322)\n    {\n        _3329 = _3300.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3329 = _3322;\n    }\n    vec3 _3330;\n    if (_3329)\n    {\n        _3330 = (_3300.xyz / vec3(_3300.w)) * quad_fs_params[102].x;\n    }\n    else\n    {\n        _3330 = vec3(0.0);\n    }\n    return _3330;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _501 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_501.x * 255.0) + 0.5) * 256.0) + floor((_501.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _598 = floor(tt);\n    float _608 = _598 - (1024.0 * floor(_598 * 0.0009765625));\n    float _611 = _608 + 1.0;\n    float i1 = _611;\n    if (_611 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _608;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _598);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _648 = length(d);\n    float result = 1.0;\n    if (_648 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _659 = atan(d.y, d.x);\n        float a = _659;\n        float _662;\n        if (_659 < 0.0)\n        {\n            _662 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _662 = a;\n        }\n        a = _662;\n        float _672 = _662 * 162.9746551513671875;\n        float _681 = min((size * 10.0) / _648, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _706 = floor(_672 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _681));\n            float param = v;\n            float param_1 = _706 - (1024.0 * floor(_706 * 0.0009765625));\n            float _720 = shadow_texel(param, param_1) * radius;\n            if (_720 < _648)\n            {\n                sum += _720;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _751 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _648)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _769 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _775 = 1.0 - (0.800000011920928955078125 * abs(_769));\n                float param_2 = v;\n                float param_3 = _672 + (_769 * _751);\n                float param_4 = _648;\n                float param_5 = radius;\n                acc += (_775 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _775;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _522 = length(d);\n    if (_522 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _533 = atan(d.y, d.x);\n    float a = _533;\n    float _536;\n    if (_533 < 0.0)\n    {\n        _536 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _536 = a;\n    }\n    a = _536;\n    float _548 = _536 * 162.9746551513671875;\n    float _553 = min(floor(_548), 1023.0);\n    float _560 = _553 + 1.0;\n    float i1 = _560;\n    if (_560 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _553;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _522) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _522) + 0.5, 0.0, 1.0), _548 - _553);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _855 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _859 = _855.x + 0.5;\n    vec2 c = vec2(_859, 0.5 - _855.y);\n    bool _867 = _859 >= 0.0;\n    bool _873;\n    if (_867)\n    {\n        _873 = c.x <= 1.0;\n    }\n    else\n    {\n        _873 = _867;\n    }\n    bool _879;\n    if (_873)\n    {\n        _879 = c.y >= 0.0;\n    }\n    else\n    {\n        _879 = _873;\n    }\n    bool _885;\n    if (_879)\n    {\n        _885 = c.y <= 1.0;\n    }\n    else\n    {\n        _885 = _879;\n    }\n    vec2 _887 = c;\n    vec2 _892 = clamp(_887, vec2(0.001953125), vec2(0.998046875));\n    c = _892;\n    return vec3(cell.x + (_892.x * cell.w), cell.y + (_892.y * cell.z), float(_885));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 65].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 65];\n    vec4 param_1 = quad_fs_params[i * 1 + 81];\n    vec2 param_2 = d;\n    vec3 _3267 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _3267.xy, 0.0);\n    return cookie_value(param_3) * _3267.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3352 = quad_fs_params[0].y > 0.5;\n    if (_3352)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3388 = fa_tex_fix(param, param_1);\n        vec3 _3391 = (_3388 * 2.0) - vec3(1.0);\n        float _3398 = cos(params.y);\n        float _3400 = sin(params.y);\n        n = normalize(vec3((vec2(_3398, _3400) * _3391.x) + ((vec2(-_3400, _3398) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3391.y), max(_3391.z, 0.0500000007450580596923828125)));\n    }\n    bool _3433 = !_3352;\n    bool _3439;\n    if (_3433)\n    {\n        _3439 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3439 = _3433;\n    }\n    vec3 _3442;\n    if (_3439)\n    {\n        _3442 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3442 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3442;\n    if (quad_fs_params[102].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3467;\n    if (_3439)\n    {\n        _3467 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3467 = _3439;\n    }\n    if (_3467)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3593;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3504;\n        if (!_3439)\n        {\n            _3504 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3504 = _3439;\n        }\n        if (_3504)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3530 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3530) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3549 = vec3(_3530, quad_fs_params[i * 1 + 5].z);\n            l = _3549 / vec3(max(length(_3549), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3530;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3530;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3352)\n        {\n            _3593 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3593 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3593));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3852 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3856 = uv * _3852;\n    float _3862 = _3852.x;\n    float _3864 = _3852.y;\n    float _3866 = clamp(shape_rs.x, 0.0, min(_3862, _3864));\n    vec2 _3877 = (abs(_3856) - _3852) + vec2(_3866);\n    float d = (length(max(_3877, vec2(0.0))) + min(max(_3877.x, _3877.y), 0.0)) - _3866;\n    float ax = params.y;\n    bool _3898 = params.y > 15.0;\n    if (_3898)\n    {\n        ax -= 20.0;\n    }\n    float _3909;\n    if (ax <= (-1.5))\n    {\n        _3909 = (-2.0) - ax;\n    }\n    else\n    {\n        _3909 = 0.0;\n    }\n    if (_3909 > 0.0)\n    {\n        float _3923 = _3909 * 0.5;\n        d = abs(d + _3923) - _3923;\n    }\n    float _3931 = fwidth(d);\n    float _3932 = max(_3931, 9.9999997473787516355514526367188e-05);\n    float _3942 = clamp(0.5 - (d / max(shape_rs.y, _3932)), 0.0, 1.0);\n    float _3947;\n    if (shape_rs.y > _3932)\n    {\n        _3947 = (_3942 * _3942) * (3.0 - (2.0 * _3942));\n    }\n    else\n    {\n        _3947 = _3942;\n    }\n    vec4 c = color;\n    bool _3967 = (_3909 <= 0.0) && (ax > (-0.5));\n    if (_3967)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3981 = cos(ax);\n            float _3983 = sin(ax);\n            g = ((dot(_3856, vec2(_3981, _3983)) / max((abs(_3981) * _3862) + (abs(_3983) * _3864), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3898)\n        {\n            vec4 _4026 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _4026;\n            vec3 param = _4026.xyz;\n            float param_1 = xform.y;\n            vec3 _4033 = fa_tex_fix(param, param_1);\n            vec4 _5058 = c;\n            _5058.x = _4033.x;\n            _5058.y = _4033.y;\n            _5058.z = _4033.z;\n            c = _5058;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _4045 = scene_rgb(param_2);\n            vec4 _4070 = mix(vec4(color.xyz * color.w, color.w), vec4(_4045 * color2.w, color2.w), vec4(g));\n            float _4072 = _4070.w;\n            vec3 _4074;\n            if (_4072 > 9.9999997473787516355514526367188e-06)\n            {\n                _4074 = _4070.xyz / vec3(_4072);\n            }\n            else\n            {\n                _4074 = color.xyz;\n            }\n            c = vec4(_4074, _4072);\n        }\n    }\n    vec4 _5067 = c;\n    _5067.w = _5067.w * _3947;\n    c = _5067;\n    if (_3967 || (shape_rs.y > 0.0))\n    {\n        float _4119 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _4128 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _4128 + vec3(_4119 * 0.0039215688593685626983642578125);\n            vec3 _4134 = fa_srgb_to_linear(param_4);\n            vec4 _5070 = c;\n            _5070.x = _4134.x;\n            _5070.y = _4134.y;\n            _5070.z = _4134.z;\n            c = _5070;\n        }\n        else\n        {\n            vec4 _4144 = c;\n            vec3 _4147 = _4144.xyz + vec3(_4119 * 0.0039215688593685626983642578125);\n            vec4 _5077 = _4144;\n            _5077.x = _4147.x;\n            _5077.y = _4147.y;\n            _5077.z = _4147.z;\n            c = _5077;\n        }\n        vec4 _5082 = c;\n        _5082.w = clamp(_5082.w + ((_4119 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _5082.w)), 0.0, 1.0);\n        c = _5082;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3630 = vec2(quad_fs_params[64].x, 0.0);\n    vec4 _3634 = textureGrad(tex_smp, fa_fx_p - _3630, fa_fx_ddx, fa_fx_ddy);\n    float _3635 = _3634.w;\n    vec4 _3647 = textureGrad(tex_smp, fa_fx_p + _3630, fa_fx_ddx, fa_fx_ddy);\n    float _3648 = _3647.w;\n    vec2 _3656 = vec2(0.0, quad_fs_params[64].y);\n    vec4 _3660 = textureGrad(tex_smp, fa_fx_p - _3656, fa_fx_ddx, fa_fx_ddy);\n    float _3661 = _3660.w;\n    vec4 _3673 = textureGrad(tex_smp, fa_fx_p + _3656, fa_fx_ddx, fa_fx_ddy);\n    float _3674 = _3673.w;\n    float _3689 = _3635 - _3648;\n    float _3692 = _3674 - _3661;\n    float _3702 = cos(params.y);\n    float _3704 = sin(params.y);\n    vec2 _3730 = ((vec2(_3702, _3704) * _3689) + ((vec2(-_3704, _3702) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3692)) / vec2(max(length(vec2(_3689, _3692)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3776 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3779 = length(_3776);\n            att = pow(clamp(1.0 - (_3779 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3776 / vec2(max(_3779, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3776;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3776;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3730, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[63].xyz) * (a0 * (1.0 - min(min(_3635, _3648), min(_3661, _3674))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _1056 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _1060 = _1056.y;\n    return vec2(_1056.x, mix(_1060, 1.0 - _1060, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _1096 = base_mode < 0.5;\n    bool _1107;\n    if (!_1096)\n    {\n        _1107 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _1107 = _1096;\n    }\n    float _1108;\n    if (_1107)\n    {\n        _1108 = shape_half.x;\n    }\n    else\n    {\n        _1108 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _1108);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = clamp(i.time * 0.25, 0.0, 1.0);\n    s.color.y = 0.0;\n    s.color.z = 0.0;\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _1156 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _1161;\n    if (fa_fx_glyph)\n    {\n        _1161 = _1156.x;\n    }\n    else\n    {\n        _1161 = _1156.w;\n    }\n    bool _1174 = p.x >= lo.x;\n    bool _1182;\n    if (_1174)\n    {\n        _1182 = p.y >= lo.y;\n    }\n    else\n    {\n        _1182 = _1174;\n    }\n    bool _1190;\n    if (_1182)\n    {\n        _1190 = p.x <= hi.x;\n    }\n    else\n    {\n        _1190 = _1182;\n    }\n    bool _1198;\n    if (_1190)\n    {\n        _1198 = p.y <= hi.y;\n    }\n    else\n    {\n        _1198 = _1190;\n    }\n    return _1198 ? _1161 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1423 = floor(p);\n    vec2 _1426 = fract(p);\n    vec2 _1435 = (_1426 * _1426) * (vec2(3.0) - (_1426 * 2.0));\n    vec2 param = _1423;\n    vec2 param_1 = _1423 + vec2(1.0, 0.0);\n    float _1446 = _1435.x;\n    vec2 param_2 = _1423 + vec2(0.0, 1.0);\n    vec2 param_3 = _1423 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1446), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1446), _1435.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _1207 = float((i % 3) - 1);\n    vec2 d = vec2(_1207, float((i / 3) - 1));\n    bool _1215 = _1207 != 0.0;\n    bool _1221;\n    if (_1215)\n    {\n        _1221 = d.y != 0.0;\n    }\n    else\n    {\n        _1221 = _1215;\n    }\n    if (_1221 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1251;\n    float _1303;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _1251 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _1251 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1251;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1251) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1301 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1303 = min(m, _1301);\n            }\n            else\n            {\n                _1303 = max(m, _1301);\n            }\n            m = _1303;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1324 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1340 = (radius * float(k)) / _1324;\n        float _1347 = 1.0 - (float(k - 1) / _1324);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1340) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1347 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1324 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2494 = fa_fx_p - fa_fx_lo;\n    vec2 _2499 = _2494 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2503 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2504 = fa_fx_lo - _2503;\n    vec2 _2509 = fa_fx_hi + _2503;\n    bool _2515 = fa_fx_p.x >= _2504.x;\n    bool _2523;\n    if (_2515)\n    {\n        _2523 = fa_fx_p.y >= _2504.y;\n    }\n    else\n    {\n        _2523 = _2515;\n    }\n    bool _2531;\n    if (_2523)\n    {\n        _2531 = fa_fx_p.x <= _2509.x;\n    }\n    else\n    {\n        _2531 = _2523;\n    }\n    bool _2539;\n    if (_2531)\n    {\n        _2539 = fa_fx_p.y <= _2509.y;\n    }\n    else\n    {\n        _2539 = _2531;\n    }\n    bool inside = _2539;\n    bool _2541 = !_2539;\n    bool _2547;\n    if (_2541)\n    {\n        _2547 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2547 = _2541;\n    }\n    if (_2547)\n    {\n        vec2 _2554 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2554;\n        bool _2559 = fa_fx_in(param);\n        bool _2568;\n        if (!_2559)\n        {\n            vec2 param_1 = fa_fx_p + _2554;\n            _2568 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2568 = _2559;\n        }\n        inside = _2568;\n    }\n    float _2571;\n    if (inside)\n    {\n        _2571 = c.w;\n    }\n    else\n    {\n        _2571 = 0.0;\n    }\n    float alpha = _2571;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2504;\n    vec2 param_4 = _2509;\n    float _2588 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2494) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2631 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2638 = smoothstep(_2631, _2631 + 0.0199999995529651641845703125, n);\n        float _2642 = _2631 + fa_fx_dis_b.x;\n        alpha *= _2638;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2662 = scene_rgb(param_6);\n        rgb = mix(rgb, _2662, vec3(((1.0 - smoothstep(_2642, _2642 + 0.0199999995529651641845703125, n)) * _2638) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2701 = ((dot(_2499 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2712 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2718 = smoothstep(_2712, _2712 + 0.0199999995529651641845703125, _2701);\n        float _2722 = _2712 + fa_fx_burn_c.x;\n        alpha *= _2718;\n        vec3 _2762 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2766 = scene_rgb(param_7);\n        vec3 _2769 = mix(_2762, _2766, vec3((((1.0 - smoothstep(_2722, _2722 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2701)) * _2718) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2769;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2774 = scene_rgb(param_8);\n        rgb = mix(_2769, _2774, vec3(((1.0 - smoothstep(_2722, _2722 + 0.0199999995529651641845703125, _2701)) * _2718) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2795 = cos(fa_fx_grad_b.w);\n            float _2798 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2499 - vec2(0.5), vec2(_2795, _2798)) / ((abs(_2795) + abs(_2798)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2826 = scene_rgb(param_9);\n            rgb = mix(rgb, _2826, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2861 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2877 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2877 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2861))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2861), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2504;\n            vec2 param_14 = _2509;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2935 = scene_rgb(param_19);\n            rgb = mix(rgb, _2935, vec3((_2588 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _2954 = scene_rgb(param_20);\n            rgb = mix(rgb, _2954, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2987 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _2992 = 0.5 * _2987;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _3010 = scene_rgb(param_21);\n            rgb = mix(rgb, _3010, vec3((1.0 - smoothstep(0.0, _2992, abs(((dot(_2499 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2987, 1.0 + _2992, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _3026 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _3044 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _3048 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _3048;\n            vec2 param_23 = _2504;\n            vec2 param_24 = _2509;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _3044; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _3048 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2504;\n                vec2 param_29 = _2509;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _3100 = ((s / (2.0 + float(_3044))) * fa_fx_shad_a.w) * _3026;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _3104 = scene_rgb(param_30);\n            acc = vec4(_3104 * _3100, _3100);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2504;\n            vec2 param_33 = _2509;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _3140 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _3026;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _3144 = scene_rgb(param_37);\n            acc = vec4(_3144 * _3140, _3140) + (acc * (1.0 - _3140));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2504;\n            vec2 param_40 = _2509;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _3189 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2588)) * fa_fx_outl_a.w) * _3026;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _3193 = scene_rgb(param_45);\n            acc = vec4(_3193 * _3189, _3189) + (acc * (1.0 - _3189));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _3218 = acc;\n    vec4 _3222 = vec4(rgb * alpha, alpha) + (_3218 * (1.0 - alpha));\n    acc = _3222;\n    vec3 _3226;\n    if (_3222.w > 9.9999997473787516355514526367188e-06)\n    {\n        _3226 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _3226 = rgb;\n    }\n    return vec4(_3226, acc.w);\n}\n\nvec4 fa_fog_slice(vec4 g0, vec4 g1, int k, vec2 s)\n{\n    int _200 = int(g0.w);\n    vec2 _216 = clamp((s * g0.xy) - vec2(0.5), vec2(0.0), g0.xy - vec2(1.0));\n    ivec2 _221 = ivec2(_216);\n    ivec2 _232 = min((_221 + ivec2(1)), (ivec2(g0.xy) - ivec2(1)));\n    vec2 _237 = _216 - vec2(_221);\n    ivec2 _263 = ivec2((k - ((k / _200) * _200)) * int(g0.x), ((k / _200) * int(g0.y)) + int(g1.w));\n    vec4 _295 = vec4(_237.x);\n    return mix(mix(texelFetch(fa_fg_tex_shadow_smp, _263 + _221, 0), texelFetch(fa_fg_tex_shadow_smp, _263 + ivec2(_232.x, _221.y), 0), _295), mix(texelFetch(fa_fg_tex_shadow_smp, _263 + ivec2(_221.x, _232.y), 0), texelFetch(fa_fg_tex_shadow_smp, _263 + _232, 0), _295), vec4(_237.y));\n}\n\nvec4 fa_fog_read(vec4 g0, vec4 g1, vec2 s, float r)\n{\n    float _341 = clamp(r, 0.0, g1.y);\n    float _346;\n    if (_341 < g1.x)\n    {\n        _346 = _341 / g1.x;\n    }\n    else\n    {\n        _346 = 1.0 + (((g0.z - 1.0) * log(_341 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _371 = g0.z - 1.0;\n    int _373 = int(clamp(floor(_346), 0.0, _371));\n    float _377;\n    if (_373 == 0)\n    {\n        _377 = 0.0;\n    }\n    else\n    {\n        _377 = g1.x * exp((g1.z * float(_373 - 1)) / _371);\n    }\n    float _415 = clamp((_341 - _377) / max((g1.x * exp((g1.z * float(_373)) / _371)) - _377, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    vec4 lo = vec4(0.0);\n    if (_373 > 0)\n    {\n        vec4 param = g0;\n        vec4 param_1 = g1;\n        int param_2 = _373 - 1;\n        vec2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    vec4 param_4 = g0;\n    vec4 param_5 = g1;\n    int param_6 = _373;\n    vec2 param_7 = s;\n    vec4 _441 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _444 = _441.w;\n    float _448 = max(_444 - lo.w, 0.0);\n    float _452;\n    if (_448 > 9.9999997473787516355514526367188e-05)\n    {\n        float _456 = -_448;\n        _452 = (1.0 - exp(_456 * _415)) / (1.0 - exp(_456));\n    }\n    else\n    {\n        _452 = _415;\n    }\n    return vec4(mix(lo.xyz, _441.xyz, vec3(_452)), exp(-mix(lo.w, _444, _415)));\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _4173 = fa_fx_v > 0.5;\n    if (_4173)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _4185 = params.x > 31.5;\n    if (_4185)\n    {\n        mode -= 32.0;\n    }\n    float _4193 = mode;\n    bool _4195 = _4193 > 15.5;\n    if (_4195)\n    {\n        mode -= 16.0;\n    }\n    float _4203 = mode;\n    bool _4205 = _4203 > 7.5;\n    if (_4205)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_4195)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_4195)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _4263 = fa_fx_color();\n                vec4 _4265 = _4263 * color;\n                vec4 param_4 = _4265;\n                float param_5 = mode;\n                float _4272 = _4265.w;\n                frag_color = vec4(lit_color(param_4, param_5), _4272);\n                if (quad_fs_params[63].w > 0.5)\n                {\n                    float param_6 = _4272;\n                    float param_7 = mode;\n                    vec4 _4288 = frag_color;\n                    vec3 _4290 = _4288.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4290.x;\n                    frag_color.y = _4290.y;\n                    frag_color.z = _4290.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_4173)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4312 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4316 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4316 * _4312.xyz, color.w * _4312.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4348 = length(uv);\n                    float _4351 = fwidth(_4348);\n                    float _4352 = max(_4351, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4348) / _4352) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4348) / _4352) + 0.5, 0.0, 1.0) * clamp(((_4348 - params.y) / _4352) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4392 = clamp(1.0 - _4348, 0.0, 1.0);\n                            cov = (_4392 * _4392) * (3.0 - (2.0 * _4392));\n                        }\n                    }\n                    vec3 _4401;\n                    if (_4195)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4401 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4401 = color.xyz;\n                    }\n                    frag_color = vec4(_4401, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[61].w > 0.5)\n    {\n        vec3 e = quad_fs_params[61].xyz;\n        if (quad_fs_params[61].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[62].xy) + quad_fs_params[62].zw, fa_fx_ddx * quad_fs_params[62].xy, fa_fx_ddy * quad_fs_params[62].xy).xyz;\n            float param_12 = quad_fs_params[61].w - 2.0;\n            vec3 _4465 = fa_tex_fix(param_11, param_12);\n            e *= _4465;\n        }\n        vec4 _4469 = frag_color;\n        vec3 _4471 = _4469.xyz + e;\n        frag_color.x = _4471.x;\n        frag_color.y = _4471.y;\n        frag_color.z = _4471.z;\n    }\n    float param_13 = mode;\n    QuadInput _4481 = fa_quad_input(param_13);\n    vec4 _4883 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(fa_fx_p, _4481.color, _4481.world_pos, _4481.screen_uv, _4481.time, _4481.mode, _4481.custom, _4481.life);\n    QuadSurface param_15 = QuadSurface(_4883);\n    fragment(param_14, param_15);\n    _4883 = param_15.color;\n    frag_color = param_15.color;\n    if (_4173)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_4185)\n    {\n        vec4 _4506 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4511 = scene_rgb(param_17);\n        vec3 _4515 = mix(_4506.xyz, _4511, vec3(color2.w));\n        frag_color.x = _4515.x;\n        frag_color.y = _4515.y;\n        frag_color.z = _4515.z;\n    }\n    if (_4205)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4538 = quad_fs_params[53].w > 0.0;\n    bool _4546;\n    if (!_4538)\n    {\n        _4546 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4546 = _4538;\n    }\n    if (_4546)\n    {\n        vec3 _4560 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4566 = dot(_4560, quad_fs_params[55].xyz);\n        bool _4570 = quad_fs_params[55].w > 0.5;\n        float _4571;\n        if (_4570)\n        {\n            _4571 = _4566;\n        }\n        else\n        {\n            _4571 = length(_4560);\n        }\n        float _4583 = _4571 - quad_fs_params[54].x;\n        if (_4583 > 0.0)\n        {\n            float _4592 = quad_fs_params[53].w * _4583;\n            float tau = _4592 * _4592;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4608;\n                if (_4570)\n                {\n                    _4608 = world_xy.y - (quad_fs_params[55].y * _4566);\n                }\n                else\n                {\n                    _4608 = quad_fs_params[56].y;\n                }\n                float _4629 = mix(_4608, world_xy.y, clamp(quad_fs_params[54].x / _4571, 0.0, 1.0));\n                float _4633 = world_xy.y - _4629;\n                float _4638 = _4629 - quad_fs_params[54].z;\n                float _4643 = world_xy.y - quad_fs_params[54].z;\n                bool _4646 = _4638 <= 0.0;\n                bool _4647 = !_4646;\n                bool _4653;\n                if (_4647)\n                {\n                    _4653 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4653 = _4646;\n                }\n                float _4654;\n                if (_4653)\n                {\n                    _4654 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4654 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4638, 80.0));\n                }\n                bool _4681;\n                if (_4647)\n                {\n                    _4681 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4681 = _4646;\n                }\n                float _4682;\n                if (_4681)\n                {\n                    _4682 = quad_fs_params[54].y * _4638;\n                }\n                else\n                {\n                    _4682 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4638, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4707 = _4643 <= 0.0;\n                bool _4714;\n                if (!_4707)\n                {\n                    _4714 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4714 = _4707;\n                }\n                float _4715;\n                if (_4714)\n                {\n                    _4715 = quad_fs_params[54].y * _4643;\n                }\n                else\n                {\n                    _4715 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4643, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4742;\n                if (abs(_4633) < 0.001000000047497451305389404296875)\n                {\n                    _4742 = _4654;\n                }\n                else\n                {\n                    _4742 = (_4715 - _4682) / _4633;\n                }\n                tau += (_4583 * max(_4742, 0.0));\n            }\n            vec4 _4765 = frag_color;\n            vec3 _4773 = mix(_4765.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4773.x;\n            frag_color.y = _4773.y;\n            frag_color.z = _4773.z;\n        }\n    }\n    if (quad_fs_params[103].x > 0.0)\n    {\n        vec4 param_18 = quad_fs_params[103];\n        vec4 param_19 = quad_fs_params[104];\n        vec2 param_20 = (gl_FragCoord.xy - quad_fs_params[105].xy) * quad_fs_params[105].zw;\n        float param_21 = length(vec3(world_xy, world_z) - quad_fs_params[106].xyz);\n        vec4 _4820 = fa_fog_read(param_18, param_19, param_20, param_21);\n        vec3 _4825;\n        if (quad_fs_params[106].w < 0.5)\n        {\n            _4825 = _4820.xyz;\n        }\n        else\n        {\n            vec3 _4834;\n            if (quad_fs_params[106].w < 1.5)\n            {\n                _4834 = vec3(0.0);\n            }\n            else\n            {\n                _4834 = vec3(1.0 - _4820.w);\n            }\n            _4825 = _4834;\n        }\n        vec4 _4844 = frag_color;\n        vec3 _4850 = (_4844.xyz * _4820.w) + _4825;\n        frag_color.x = _4850.x;\n        frag_color.y = _4850.y;\n        frag_color.z = _4850.z;\n    }\n}\n\n",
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
            "inst_name": "_1045",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 107,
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[107];\nlayout(binding = 0) uniform sampler2D tex_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _143 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _149 = _143.y;\n    return vec2(_143.x, mix(_149, 1.0 - _149, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _192 = base_mode < 0.5;\n    bool _203;\n    if (!_192)\n    {\n        _203 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _203 = _192;\n    }\n    float _204;\n    if (_203)\n    {\n        _204 = shape_half.x;\n    }\n    else\n    {\n        _204 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _204);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    s.color.x = clamp(i.time * 0.25, 0.0, 1.0);\n    s.color.y = 0.0;\n    s.color.z = 0.0;\n}\n\nvoid main()\n{\n    vec4 _241 = texture(tex_smp, uv);\n    vec3 param = _241.xyz;\n    float param_1 = xform.y;\n    vec3 _252 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_252, _241.w) * color;\n    float param_2 = 0.0;\n    vec4 _308 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_308);\n    fragment(param_3, param_4);\n    _308 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "inst_name": "_131",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 107,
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
