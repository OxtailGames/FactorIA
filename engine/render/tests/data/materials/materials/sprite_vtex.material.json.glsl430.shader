{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "b5574d07b91d663032e15fb72c1ebfe85f7561d5e467ae21e59bb2be72a59635",
  "slang": "glsl430",
  "params": [],
  "textures": [
    "mask"
  ],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nstruct QuadVertex\n{\n    vec3 world_pos;\n    vec2 uv;\n    vec4 color;\n};\n\nuniform vec4 vs_params[8];\nlayout(binding = 0) uniform sampler2D fa_vs_mask_fa_vs_mask_smp;\n\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid vertex(inout QuadVertex v)\n{\n    v.world_pos.x += (textureLod(fa_vs_mask_fa_vs_mask_smp, vec2(0.4000000059604644775390625, 0.0500000007450580596923828125), 0.0).x * 40.0);\n}\n\nvoid main()\n{\n    vec3 _198 = position;\n    vec2 _199 = texcoord0;\n    vec4 _200 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _108 = fa_srgb_to_linear(param);\n        vec4 _212 = _200;\n        _212.x = _108.x;\n        _212.y = _108.y;\n        _212.z = _108.z;\n        _200 = _212;\n    }\n    QuadVertex param_1 = QuadVertex(_198, _199, _200);\n    vertex(param_1);\n    _198 = param_1.world_pos;\n    _199 = param_1.uv;\n    _200 = param_1.color;\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(param_1.world_pos, 1.0);\n    uv = param_1.uv;\n    color = param_1.color;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = param_1.world_pos.xy;\n    world_z = param_1.world_pos.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _176 = mod(params0.x, 8.0);\n    bool _179 = _176 < 0.5;\n    bool _190;\n    if (!_179)\n    {\n        _190 = (_176 > 3.5) && (_176 < 6.5);\n    }\n    else\n    {\n        _190 = _179;\n    }\n    float _191;\n    if (_190)\n    {\n        _191 = shape_half0.y;\n    }\n    else\n    {\n        _191 = 0.0;\n    }\n    fa_fx_v = _191;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[107];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 8) uniform sampler2D mask_mask_smp;\nlayout(binding = 9) uniform sampler2D fa_fg_tex_shadow_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1403 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1413 = _1403 + vec3(dot(_1403, _1403.yzx + vec3(33.3300018310546875)));\n    return fract((_1413.x + _1413.y) * _1413.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1498 = int(fa_fx_v + 0.5);\n    int t = _1498;\n    int param = _1498;\n    vec4 _1502 = fa_fx_texel(param);\n    vec4 h0 = _1502;\n    fa_fx_glyph = _1502.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1528 = t;\n        int _1529 = _1528 + int(h0.x - 0.5);\n        t = _1529;\n        int param_2 = _1529;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1537 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1542 = fa_fx_texel(param_4);\n    t += 3;\n    int _1549 = int(h0.x + 0.5);\n    fa_fx_mask = _1549;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1542.xy;\n    vec2 cell = gcell;\n    vec2 _1564;\n    if (fa_fx_glyph)\n    {\n        _1564 = gframe.xy;\n    }\n    else\n    {\n        _1564 = _1537.xy;\n    }\n    vec2 lo = _1564;\n    vec2 _1575;\n    if (fa_fx_glyph)\n    {\n        _1575 = gframe.zw;\n    }\n    else\n    {\n        _1575 = _1537.zw;\n    }\n    vec2 hi = _1575;\n    if (h0.y > 0.5)\n    {\n        vec2 _1591 = _1537.xy;\n        vec2 _1594 = _1537.zw;\n        vec2 _1598 = floor(((uv - _1591) / _1594) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1598;\n        vec2 _1605 = _1591 + (_1598 * _1594);\n        lo = _1605;\n        hi = _1605 + _1542.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1549 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1549 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1549 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1549 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1549 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1549 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1549 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1549 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1753 = (_1549 & 256) != 0;\n    if (_1753)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1549 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1777 = (_1549 & 1024) != 0;\n    if (_1777)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1789 = (_1549 & 2048) != 0;\n    if (_1789)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1801 = (_1549 & 4096) != 0;\n    if (_1801)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1549 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1549 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1549 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1549 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1880 = (_1549 & 131072) != 0;\n    if (_1880)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1549 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1909 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1789)\n        {\n            float _1923 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1928 = (lo + hi) * 0.5;\n            p = _1928 + ((p - _1928) * vec2(1.0 / _1923, _1923));\n        }\n        if (_1880)\n        {\n            float _1948;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1948 = 1.0 - _1909.y;\n            }\n            else\n            {\n                _1948 = _1909.y;\n            }\n            float _1958 = clamp(_1948, 0.0, 1.0);\n            vec2 _4956 = p;\n            _4956.x = _4956.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1958) * _1958) * fa_fx_upp.x);\n            p = _4956;\n        }\n        if (_1777)\n        {\n            vec2 _1992 = (p - lo) / fa_fx_upp;\n            float _1997 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _2001 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_1992.y * _1997) + _2001), fa_fx_wave.y * sin((_1992.x * _1997) + _2001)) * fa_fx_upp);\n        }\n        if (_1753)\n        {\n            float _2046 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_2046, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_2046 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4965 = p;\n                _4965.x = _4965.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4965;\n            }\n        }\n        if (_1801)\n        {\n            vec2 _2095 = (p - lo) / fa_fx_upp;\n            vec2 _2101 = (hi - lo) / fa_fx_upp;\n            vec2 _2120 = lo + ((floor((floor(_2095 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _2123 = _2095.x;\n            bool _2124 = _2123 >= 0.0;\n            bool _2130;\n            if (_2124)\n            {\n                _2130 = _2095.y >= 0.0;\n            }\n            else\n            {\n                _2130 = _2124;\n            }\n            bool _2138;\n            if (_2130)\n            {\n                _2138 = _2123 <= _2101.x;\n            }\n            else\n            {\n                _2138 = _2130;\n            }\n            bool _2146;\n            if (_2138)\n            {\n                _2146 = _2095.y <= _2101.y;\n            }\n            else\n            {\n                _2146 = _2138;\n            }\n            vec2 _2148;\n            if (_2146)\n            {\n                vec2 _2154 = fa_fx_upp * 0.5;\n                _2148 = clamp(_2120, lo + _2154, hi - _2154);\n            }\n            else\n            {\n                _2148 = _2120;\n            }\n            p = _2148;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _982 = fa_linear_to_srgb(param);\n        c = _982;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _990 = fa_srgb_to_linear(param_1);\n            c = _990;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _2170 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _2170.x);\n    }\n    vec3 param = _2170.xyz;\n    float param_1 = xform.y;\n    vec3 _2184 = fa_tex_fix(param, param_1);\n    return vec4(_2184, _2170.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _2196 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _2202 = _2196.x;\n    bool _2204 = p.x >= (fa_fx_lo.x - _2202);\n    bool _2215;\n    if (_2204)\n    {\n        _2215 = p.y >= (fa_fx_lo.y - _2196.y);\n    }\n    else\n    {\n        _2215 = _2204;\n    }\n    bool _2226;\n    if (_2215)\n    {\n        _2226 = p.x <= (fa_fx_hi.x + _2202);\n    }\n    else\n    {\n        _2226 = _2215;\n    }\n    bool _2237;\n    if (_2226)\n    {\n        _2237 = p.y <= (fa_fx_hi.y + _2196.y);\n    }\n    else\n    {\n        _2237 = _2226;\n    }\n    return _2237;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _1027 = fa_srgb_to_linear(param);\n        c = _1027;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _2251;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _2257 = fa_linear_to_srgb(param);\n            _2251 = _2257;\n        }\n        else\n        {\n            _2251 = c;\n        }\n        vec3 res = c;\n        int _2270 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2270; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2294 = fa_fx_texel(param_2);\n            vec3 param_3 = _2294.xyz;\n            vec3 _2309 = scene_rgb(param_3);\n            res = mix(res, _2309, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2251, fa_fx_texel(param_1).xyz))) * _2294.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4981 = t;\n        _4981.w = 0.0;\n        t = _4981;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2379 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2383 = fa_fx_p - _2379;\n        vec2 param_2 = _2383;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2389 = fa_fx_p + _2379;\n        vec2 param_3 = _2389;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2383;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4983 = tr;\n            _4983.w = 0.0;\n            tr = _4983;\n        }\n        vec2 param_5 = _2389;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4985 = tb;\n            _4985.w = 0.0;\n            tb = _4985;\n        }\n        float _2418 = max(t.w, max(tr.w, tb.w));\n        vec3 _2439;\n        if (_2418 > 9.9999997473787516355514526367188e-06)\n        {\n            _2439 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2418);\n        }\n        else\n        {\n            _2439 = t.xyz;\n        }\n        t = vec4(_2439, _2418);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2462 = fa_fx_recolor(param_6);\n        vec4 _4996 = t;\n        _4996.x = _2462.x;\n        _4996.y = _2462.y;\n        _4996.z = _2462.z;\n        t = _4996;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _1001 = texture(tex_smp, p);\n    vec3 param = _1001.xyz;\n    float param_1 = xform.y;\n    vec3 _1011 = fa_tex_fix(param, param_1);\n    return vec4(_1011, _1001.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2474;\n    if (fa_fx_v > 0.5)\n    {\n        _2474 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2474 = tex_color(param);\n    }\n    return _2474;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3296 = (world_xy * quad_fs_params[101].xy) + quad_fs_params[101].zw;\n    vec4 _3303 = textureLod(fx_gi_tex_light_smp, _3296, 0.0);\n    float _3306 = _3296.x;\n    bool _3307 = _3306 >= 0.0;\n    bool _3313;\n    if (_3307)\n    {\n        _3313 = _3296.y >= 0.0;\n    }\n    else\n    {\n        _3313 = _3307;\n    }\n    bool _3319;\n    if (_3313)\n    {\n        _3319 = _3306 <= 1.0;\n    }\n    else\n    {\n        _3319 = _3313;\n    }\n    bool _3325;\n    if (_3319)\n    {\n        _3325 = _3296.y <= 1.0;\n    }\n    else\n    {\n        _3325 = _3319;\n    }\n    bool _3332;\n    if (_3325)\n    {\n        _3332 = _3303.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3332 = _3325;\n    }\n    vec3 _3333;\n    if (_3332)\n    {\n        _3333 = (_3303.xyz / vec3(_3303.w)) * quad_fs_params[102].x;\n    }\n    else\n    {\n        _3333 = vec3(0.0);\n    }\n    return _3333;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _501 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_501.x * 255.0) + 0.5) * 256.0) + floor((_501.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _598 = floor(tt);\n    float _608 = _598 - (1024.0 * floor(_598 * 0.0009765625));\n    float _611 = _608 + 1.0;\n    float i1 = _611;\n    if (_611 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _608;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _598);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _648 = length(d);\n    float result = 1.0;\n    if (_648 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _659 = atan(d.y, d.x);\n        float a = _659;\n        float _662;\n        if (_659 < 0.0)\n        {\n            _662 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _662 = a;\n        }\n        a = _662;\n        float _672 = _662 * 162.9746551513671875;\n        float _681 = min((size * 10.0) / _648, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _706 = floor(_672 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _681));\n            float param = v;\n            float param_1 = _706 - (1024.0 * floor(_706 * 0.0009765625));\n            float _720 = shadow_texel(param, param_1) * radius;\n            if (_720 < _648)\n            {\n                sum += _720;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _751 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _648)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _769 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _775 = 1.0 - (0.800000011920928955078125 * abs(_769));\n                float param_2 = v;\n                float param_3 = _672 + (_769 * _751);\n                float param_4 = _648;\n                float param_5 = radius;\n                acc += (_775 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _775;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _522 = length(d);\n    if (_522 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _533 = atan(d.y, d.x);\n    float a = _533;\n    float _536;\n    if (_533 < 0.0)\n    {\n        _536 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _536 = a;\n    }\n    a = _536;\n    float _548 = _536 * 162.9746551513671875;\n    float _553 = min(floor(_548), 1023.0);\n    float _560 = _553 + 1.0;\n    float i1 = _560;\n    if (_560 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _553;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _522) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _522) + 0.5, 0.0, 1.0), _548 - _553);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _855 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _859 = _855.x + 0.5;\n    vec2 c = vec2(_859, 0.5 - _855.y);\n    bool _867 = _859 >= 0.0;\n    bool _873;\n    if (_867)\n    {\n        _873 = c.x <= 1.0;\n    }\n    else\n    {\n        _873 = _867;\n    }\n    bool _879;\n    if (_873)\n    {\n        _879 = c.y >= 0.0;\n    }\n    else\n    {\n        _879 = _873;\n    }\n    bool _885;\n    if (_879)\n    {\n        _885 = c.y <= 1.0;\n    }\n    else\n    {\n        _885 = _879;\n    }\n    vec2 _887 = c;\n    vec2 _892 = clamp(_887, vec2(0.001953125), vec2(0.998046875));\n    c = _892;\n    return vec3(cell.x + (_892.x * cell.w), cell.y + (_892.y * cell.z), float(_885));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 65].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 65];\n    vec4 param_1 = quad_fs_params[i * 1 + 81];\n    vec2 param_2 = d;\n    vec3 _3270 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _3270.xy, 0.0);\n    return cookie_value(param_3) * _3270.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3355 = quad_fs_params[0].y > 0.5;\n    if (_3355)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3391 = fa_tex_fix(param, param_1);\n        vec3 _3394 = (_3391 * 2.0) - vec3(1.0);\n        float _3401 = cos(params.y);\n        float _3403 = sin(params.y);\n        n = normalize(vec3((vec2(_3401, _3403) * _3394.x) + ((vec2(-_3403, _3401) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3394.y), max(_3394.z, 0.0500000007450580596923828125)));\n    }\n    bool _3436 = !_3355;\n    bool _3442;\n    if (_3436)\n    {\n        _3442 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3442 = _3436;\n    }\n    vec3 _3445;\n    if (_3442)\n    {\n        _3445 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3445 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3445;\n    if (quad_fs_params[102].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3470;\n    if (_3442)\n    {\n        _3470 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3470 = _3442;\n    }\n    if (_3470)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3596;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3507;\n        if (!_3442)\n        {\n            _3507 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3507 = _3442;\n        }\n        if (_3507)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3533 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3533) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3552 = vec3(_3533, quad_fs_params[i * 1 + 5].z);\n            l = _3552 / vec3(max(length(_3552), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3533;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3533;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3355)\n        {\n            _3596 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3596 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3596));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3855 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3859 = uv * _3855;\n    float _3865 = _3855.x;\n    float _3867 = _3855.y;\n    float _3869 = clamp(shape_rs.x, 0.0, min(_3865, _3867));\n    vec2 _3880 = (abs(_3859) - _3855) + vec2(_3869);\n    float d = (length(max(_3880, vec2(0.0))) + min(max(_3880.x, _3880.y), 0.0)) - _3869;\n    float ax = params.y;\n    bool _3901 = params.y > 15.0;\n    if (_3901)\n    {\n        ax -= 20.0;\n    }\n    float _3912;\n    if (ax <= (-1.5))\n    {\n        _3912 = (-2.0) - ax;\n    }\n    else\n    {\n        _3912 = 0.0;\n    }\n    if (_3912 > 0.0)\n    {\n        float _3926 = _3912 * 0.5;\n        d = abs(d + _3926) - _3926;\n    }\n    float _3934 = fwidth(d);\n    float _3935 = max(_3934, 9.9999997473787516355514526367188e-05);\n    float _3945 = clamp(0.5 - (d / max(shape_rs.y, _3935)), 0.0, 1.0);\n    float _3950;\n    if (shape_rs.y > _3935)\n    {\n        _3950 = (_3945 * _3945) * (3.0 - (2.0 * _3945));\n    }\n    else\n    {\n        _3950 = _3945;\n    }\n    vec4 c = color;\n    bool _3970 = (_3912 <= 0.0) && (ax > (-0.5));\n    if (_3970)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3984 = cos(ax);\n            float _3986 = sin(ax);\n            g = ((dot(_3859, vec2(_3984, _3986)) / max((abs(_3984) * _3865) + (abs(_3986) * _3867), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3901)\n        {\n            vec4 _4029 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _4029;\n            vec3 param = _4029.xyz;\n            float param_1 = xform.y;\n            vec3 _4036 = fa_tex_fix(param, param_1);\n            vec4 _5061 = c;\n            _5061.x = _4036.x;\n            _5061.y = _4036.y;\n            _5061.z = _4036.z;\n            c = _5061;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _4048 = scene_rgb(param_2);\n            vec4 _4073 = mix(vec4(color.xyz * color.w, color.w), vec4(_4048 * color2.w, color2.w), vec4(g));\n            float _4075 = _4073.w;\n            vec3 _4077;\n            if (_4075 > 9.9999997473787516355514526367188e-06)\n            {\n                _4077 = _4073.xyz / vec3(_4075);\n            }\n            else\n            {\n                _4077 = color.xyz;\n            }\n            c = vec4(_4077, _4075);\n        }\n    }\n    vec4 _5070 = c;\n    _5070.w = _5070.w * _3950;\n    c = _5070;\n    if (_3970 || (shape_rs.y > 0.0))\n    {\n        float _4122 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _4131 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _4131 + vec3(_4122 * 0.0039215688593685626983642578125);\n            vec3 _4137 = fa_srgb_to_linear(param_4);\n            vec4 _5073 = c;\n            _5073.x = _4137.x;\n            _5073.y = _4137.y;\n            _5073.z = _4137.z;\n            c = _5073;\n        }\n        else\n        {\n            vec4 _4147 = c;\n            vec3 _4150 = _4147.xyz + vec3(_4122 * 0.0039215688593685626983642578125);\n            vec4 _5080 = _4147;\n            _5080.x = _4150.x;\n            _5080.y = _4150.y;\n            _5080.z = _4150.z;\n            c = _5080;\n        }\n        vec4 _5085 = c;\n        _5085.w = clamp(_5085.w + ((_4122 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _5085.w)), 0.0, 1.0);\n        c = _5085;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3633 = vec2(quad_fs_params[64].x, 0.0);\n    vec4 _3637 = textureGrad(tex_smp, fa_fx_p - _3633, fa_fx_ddx, fa_fx_ddy);\n    float _3638 = _3637.w;\n    vec4 _3650 = textureGrad(tex_smp, fa_fx_p + _3633, fa_fx_ddx, fa_fx_ddy);\n    float _3651 = _3650.w;\n    vec2 _3659 = vec2(0.0, quad_fs_params[64].y);\n    vec4 _3663 = textureGrad(tex_smp, fa_fx_p - _3659, fa_fx_ddx, fa_fx_ddy);\n    float _3664 = _3663.w;\n    vec4 _3676 = textureGrad(tex_smp, fa_fx_p + _3659, fa_fx_ddx, fa_fx_ddy);\n    float _3677 = _3676.w;\n    float _3692 = _3638 - _3651;\n    float _3695 = _3677 - _3664;\n    float _3705 = cos(params.y);\n    float _3707 = sin(params.y);\n    vec2 _3733 = ((vec2(_3705, _3707) * _3692) + ((vec2(-_3707, _3705) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3695)) / vec2(max(length(vec2(_3692, _3695)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3779 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3782 = length(_3779);\n            att = pow(clamp(1.0 - (_3782 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3779 / vec2(max(_3782, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3779;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3779;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3733, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[63].xyz) * (a0 * (1.0 - min(min(_3638, _3651), min(_3664, _3677))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _1056 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _1060 = _1056.y;\n    return vec2(_1056.x, mix(_1060, 1.0 - _1060, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _1096 = base_mode < 0.5;\n    bool _1107;\n    if (!_1096)\n    {\n        _1107 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _1107 = _1096;\n    }\n    float _1108;\n    if (_1107)\n    {\n        _1108 = shape_half.x;\n    }\n    else\n    {\n        _1108 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _1108);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec4 _1128 = texture(mask_mask_smp, vec2(0.4000000059604644775390625, 0.0500000007450580596923828125));\n    s.color.x = _1128.x;\n    s.color.y = _1128.y;\n    s.color.z = _1128.z;\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _1160 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _1165;\n    if (fa_fx_glyph)\n    {\n        _1165 = _1160.x;\n    }\n    else\n    {\n        _1165 = _1160.w;\n    }\n    bool _1178 = p.x >= lo.x;\n    bool _1186;\n    if (_1178)\n    {\n        _1186 = p.y >= lo.y;\n    }\n    else\n    {\n        _1186 = _1178;\n    }\n    bool _1194;\n    if (_1186)\n    {\n        _1194 = p.x <= hi.x;\n    }\n    else\n    {\n        _1194 = _1186;\n    }\n    bool _1202;\n    if (_1194)\n    {\n        _1202 = p.y <= hi.y;\n    }\n    else\n    {\n        _1202 = _1194;\n    }\n    return _1202 ? _1165 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1427 = floor(p);\n    vec2 _1430 = fract(p);\n    vec2 _1439 = (_1430 * _1430) * (vec2(3.0) - (_1430 * 2.0));\n    vec2 param = _1427;\n    vec2 param_1 = _1427 + vec2(1.0, 0.0);\n    float _1450 = _1439.x;\n    vec2 param_2 = _1427 + vec2(0.0, 1.0);\n    vec2 param_3 = _1427 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1450), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1450), _1439.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _1211 = float((i % 3) - 1);\n    vec2 d = vec2(_1211, float((i / 3) - 1));\n    bool _1219 = _1211 != 0.0;\n    bool _1225;\n    if (_1219)\n    {\n        _1225 = d.y != 0.0;\n    }\n    else\n    {\n        _1225 = _1219;\n    }\n    if (_1225 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1255;\n    float _1307;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _1255 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _1255 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1255;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1255) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1305 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1307 = min(m, _1305);\n            }\n            else\n            {\n                _1307 = max(m, _1305);\n            }\n            m = _1307;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1328 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1344 = (radius * float(k)) / _1328;\n        float _1351 = 1.0 - (float(k - 1) / _1328);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1344) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1351 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1328 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2498 = fa_fx_p - fa_fx_lo;\n    vec2 _2503 = _2498 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2507 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2508 = fa_fx_lo - _2507;\n    vec2 _2513 = fa_fx_hi + _2507;\n    bool _2519 = fa_fx_p.x >= _2508.x;\n    bool _2527;\n    if (_2519)\n    {\n        _2527 = fa_fx_p.y >= _2508.y;\n    }\n    else\n    {\n        _2527 = _2519;\n    }\n    bool _2535;\n    if (_2527)\n    {\n        _2535 = fa_fx_p.x <= _2513.x;\n    }\n    else\n    {\n        _2535 = _2527;\n    }\n    bool _2543;\n    if (_2535)\n    {\n        _2543 = fa_fx_p.y <= _2513.y;\n    }\n    else\n    {\n        _2543 = _2535;\n    }\n    bool inside = _2543;\n    bool _2545 = !_2543;\n    bool _2551;\n    if (_2545)\n    {\n        _2551 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2551 = _2545;\n    }\n    if (_2551)\n    {\n        vec2 _2558 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2558;\n        bool _2563 = fa_fx_in(param);\n        bool _2572;\n        if (!_2563)\n        {\n            vec2 param_1 = fa_fx_p + _2558;\n            _2572 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2572 = _2563;\n        }\n        inside = _2572;\n    }\n    float _2575;\n    if (inside)\n    {\n        _2575 = c.w;\n    }\n    else\n    {\n        _2575 = 0.0;\n    }\n    float alpha = _2575;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2508;\n    vec2 param_4 = _2513;\n    float _2592 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2498) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2635 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2642 = smoothstep(_2635, _2635 + 0.0199999995529651641845703125, n);\n        float _2646 = _2635 + fa_fx_dis_b.x;\n        alpha *= _2642;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2666 = scene_rgb(param_6);\n        rgb = mix(rgb, _2666, vec3(((1.0 - smoothstep(_2646, _2646 + 0.0199999995529651641845703125, n)) * _2642) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2705 = ((dot(_2503 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2716 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2722 = smoothstep(_2716, _2716 + 0.0199999995529651641845703125, _2705);\n        float _2726 = _2716 + fa_fx_burn_c.x;\n        alpha *= _2722;\n        vec3 _2765 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2769 = scene_rgb(param_7);\n        vec3 _2772 = mix(_2765, _2769, vec3((((1.0 - smoothstep(_2726, _2726 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2705)) * _2722) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2772;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2777 = scene_rgb(param_8);\n        rgb = mix(_2772, _2777, vec3(((1.0 - smoothstep(_2726, _2726 + 0.0199999995529651641845703125, _2705)) * _2722) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2798 = cos(fa_fx_grad_b.w);\n            float _2801 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2503 - vec2(0.5), vec2(_2798, _2801)) / ((abs(_2798) + abs(_2801)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2829 = scene_rgb(param_9);\n            rgb = mix(rgb, _2829, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2864 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2880 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2880 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2864))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2864), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2508;\n            vec2 param_14 = _2513;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2938 = scene_rgb(param_19);\n            rgb = mix(rgb, _2938, vec3((_2592 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _2957 = scene_rgb(param_20);\n            rgb = mix(rgb, _2957, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2990 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _2995 = 0.5 * _2990;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _3013 = scene_rgb(param_21);\n            rgb = mix(rgb, _3013, vec3((1.0 - smoothstep(0.0, _2995, abs(((dot(_2503 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2990, 1.0 + _2995, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _3029 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _3047 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _3051 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _3051;\n            vec2 param_23 = _2508;\n            vec2 param_24 = _2513;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _3047; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _3051 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2508;\n                vec2 param_29 = _2513;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _3103 = ((s / (2.0 + float(_3047))) * fa_fx_shad_a.w) * _3029;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _3107 = scene_rgb(param_30);\n            acc = vec4(_3107 * _3103, _3103);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2508;\n            vec2 param_33 = _2513;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _3143 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _3029;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _3147 = scene_rgb(param_37);\n            acc = vec4(_3147 * _3143, _3143) + (acc * (1.0 - _3143));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2508;\n            vec2 param_40 = _2513;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _3192 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2592)) * fa_fx_outl_a.w) * _3029;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _3196 = scene_rgb(param_45);\n            acc = vec4(_3196 * _3192, _3192) + (acc * (1.0 - _3192));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _3221 = acc;\n    vec4 _3225 = vec4(rgb * alpha, alpha) + (_3221 * (1.0 - alpha));\n    acc = _3225;\n    vec3 _3229;\n    if (_3225.w > 9.9999997473787516355514526367188e-06)\n    {\n        _3229 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _3229 = rgb;\n    }\n    return vec4(_3229, acc.w);\n}\n\nvec4 fa_fog_slice(vec4 g0, vec4 g1, int k, vec2 s)\n{\n    int _200 = int(g0.w);\n    vec2 _216 = clamp((s * g0.xy) - vec2(0.5), vec2(0.0), g0.xy - vec2(1.0));\n    ivec2 _221 = ivec2(_216);\n    ivec2 _232 = min((_221 + ivec2(1)), (ivec2(g0.xy) - ivec2(1)));\n    vec2 _237 = _216 - vec2(_221);\n    ivec2 _263 = ivec2((k - ((k / _200) * _200)) * int(g0.x), ((k / _200) * int(g0.y)) + int(g1.w));\n    vec4 _295 = vec4(_237.x);\n    return mix(mix(texelFetch(fa_fg_tex_shadow_smp, _263 + _221, 0), texelFetch(fa_fg_tex_shadow_smp, _263 + ivec2(_232.x, _221.y), 0), _295), mix(texelFetch(fa_fg_tex_shadow_smp, _263 + ivec2(_221.x, _232.y), 0), texelFetch(fa_fg_tex_shadow_smp, _263 + _232, 0), _295), vec4(_237.y));\n}\n\nvec4 fa_fog_read(vec4 g0, vec4 g1, vec2 s, float r)\n{\n    float _341 = clamp(r, 0.0, g1.y);\n    float _346;\n    if (_341 < g1.x)\n    {\n        _346 = _341 / g1.x;\n    }\n    else\n    {\n        _346 = 1.0 + (((g0.z - 1.0) * log(_341 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _371 = g0.z - 1.0;\n    int _373 = int(clamp(floor(_346), 0.0, _371));\n    float _377;\n    if (_373 == 0)\n    {\n        _377 = 0.0;\n    }\n    else\n    {\n        _377 = g1.x * exp((g1.z * float(_373 - 1)) / _371);\n    }\n    float _415 = clamp((_341 - _377) / max((g1.x * exp((g1.z * float(_373)) / _371)) - _377, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    vec4 lo = vec4(0.0);\n    if (_373 > 0)\n    {\n        vec4 param = g0;\n        vec4 param_1 = g1;\n        int param_2 = _373 - 1;\n        vec2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    vec4 param_4 = g0;\n    vec4 param_5 = g1;\n    int param_6 = _373;\n    vec2 param_7 = s;\n    vec4 _441 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _444 = _441.w;\n    float _448 = max(_444 - lo.w, 0.0);\n    float _452;\n    if (_448 > 9.9999997473787516355514526367188e-05)\n    {\n        float _456 = -_448;\n        _452 = (1.0 - exp(_456 * _415)) / (1.0 - exp(_456));\n    }\n    else\n    {\n        _452 = _415;\n    }\n    return vec4(mix(lo.xyz, _441.xyz, vec3(_452)), exp(-mix(lo.w, _444, _415)));\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _4176 = fa_fx_v > 0.5;\n    if (_4176)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _4188 = params.x > 31.5;\n    if (_4188)\n    {\n        mode -= 32.0;\n    }\n    float _4196 = mode;\n    bool _4198 = _4196 > 15.5;\n    if (_4198)\n    {\n        mode -= 16.0;\n    }\n    float _4206 = mode;\n    bool _4208 = _4206 > 7.5;\n    if (_4208)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_4198)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_4198)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _4266 = fa_fx_color();\n                vec4 _4268 = _4266 * color;\n                vec4 param_4 = _4268;\n                float param_5 = mode;\n                float _4275 = _4268.w;\n                frag_color = vec4(lit_color(param_4, param_5), _4275);\n                if (quad_fs_params[63].w > 0.5)\n                {\n                    float param_6 = _4275;\n                    float param_7 = mode;\n                    vec4 _4291 = frag_color;\n                    vec3 _4293 = _4291.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4293.x;\n                    frag_color.y = _4293.y;\n                    frag_color.z = _4293.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_4176)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4315 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4319 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4319 * _4315.xyz, color.w * _4315.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4351 = length(uv);\n                    float _4354 = fwidth(_4351);\n                    float _4355 = max(_4354, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4351) / _4355) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4351) / _4355) + 0.5, 0.0, 1.0) * clamp(((_4351 - params.y) / _4355) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4395 = clamp(1.0 - _4351, 0.0, 1.0);\n                            cov = (_4395 * _4395) * (3.0 - (2.0 * _4395));\n                        }\n                    }\n                    vec3 _4404;\n                    if (_4198)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4404 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4404 = color.xyz;\n                    }\n                    frag_color = vec4(_4404, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[61].w > 0.5)\n    {\n        vec3 e = quad_fs_params[61].xyz;\n        if (quad_fs_params[61].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[62].xy) + quad_fs_params[62].zw, fa_fx_ddx * quad_fs_params[62].xy, fa_fx_ddy * quad_fs_params[62].xy).xyz;\n            float param_12 = quad_fs_params[61].w - 2.0;\n            vec3 _4468 = fa_tex_fix(param_11, param_12);\n            e *= _4468;\n        }\n        vec4 _4472 = frag_color;\n        vec3 _4474 = _4472.xyz + e;\n        frag_color.x = _4474.x;\n        frag_color.y = _4474.y;\n        frag_color.z = _4474.z;\n    }\n    float param_13 = mode;\n    QuadInput _4484 = fa_quad_input(param_13);\n    vec4 _4886 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(fa_fx_p, _4484.color, _4484.world_pos, _4484.screen_uv, _4484.time, _4484.mode, _4484.custom, _4484.life);\n    QuadSurface param_15 = QuadSurface(_4886);\n    fragment(param_14, param_15);\n    _4886 = param_15.color;\n    frag_color = param_15.color;\n    if (_4176)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_4188)\n    {\n        vec4 _4509 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4514 = scene_rgb(param_17);\n        vec3 _4518 = mix(_4509.xyz, _4514, vec3(color2.w));\n        frag_color.x = _4518.x;\n        frag_color.y = _4518.y;\n        frag_color.z = _4518.z;\n    }\n    if (_4208)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4541 = quad_fs_params[53].w > 0.0;\n    bool _4549;\n    if (!_4541)\n    {\n        _4549 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4549 = _4541;\n    }\n    if (_4549)\n    {\n        vec3 _4563 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4569 = dot(_4563, quad_fs_params[55].xyz);\n        bool _4573 = quad_fs_params[55].w > 0.5;\n        float _4574;\n        if (_4573)\n        {\n            _4574 = _4569;\n        }\n        else\n        {\n            _4574 = length(_4563);\n        }\n        float _4586 = _4574 - quad_fs_params[54].x;\n        if (_4586 > 0.0)\n        {\n            float _4595 = quad_fs_params[53].w * _4586;\n            float tau = _4595 * _4595;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4611;\n                if (_4573)\n                {\n                    _4611 = world_xy.y - (quad_fs_params[55].y * _4569);\n                }\n                else\n                {\n                    _4611 = quad_fs_params[56].y;\n                }\n                float _4632 = mix(_4611, world_xy.y, clamp(quad_fs_params[54].x / _4574, 0.0, 1.0));\n                float _4636 = world_xy.y - _4632;\n                float _4641 = _4632 - quad_fs_params[54].z;\n                float _4646 = world_xy.y - quad_fs_params[54].z;\n                bool _4649 = _4641 <= 0.0;\n                bool _4650 = !_4649;\n                bool _4656;\n                if (_4650)\n                {\n                    _4656 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4656 = _4649;\n                }\n                float _4657;\n                if (_4656)\n                {\n                    _4657 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4657 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4641, 80.0));\n                }\n                bool _4684;\n                if (_4650)\n                {\n                    _4684 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4684 = _4649;\n                }\n                float _4685;\n                if (_4684)\n                {\n                    _4685 = quad_fs_params[54].y * _4641;\n                }\n                else\n                {\n                    _4685 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4641, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4710 = _4646 <= 0.0;\n                bool _4717;\n                if (!_4710)\n                {\n                    _4717 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4717 = _4710;\n                }\n                float _4718;\n                if (_4717)\n                {\n                    _4718 = quad_fs_params[54].y * _4646;\n                }\n                else\n                {\n                    _4718 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4646, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4745;\n                if (abs(_4636) < 0.001000000047497451305389404296875)\n                {\n                    _4745 = _4657;\n                }\n                else\n                {\n                    _4745 = (_4718 - _4685) / _4636;\n                }\n                tau += (_4586 * max(_4745, 0.0));\n            }\n            vec4 _4768 = frag_color;\n            vec3 _4776 = mix(_4768.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4776.x;\n            frag_color.y = _4776.y;\n            frag_color.z = _4776.z;\n        }\n    }\n    if (quad_fs_params[103].x > 0.0)\n    {\n        vec4 param_18 = quad_fs_params[103];\n        vec4 param_19 = quad_fs_params[104];\n        vec2 param_20 = (gl_FragCoord.xy - quad_fs_params[105].xy) * quad_fs_params[105].zw;\n        float param_21 = length(vec3(world_xy, world_z) - quad_fs_params[106].xyz);\n        vec4 _4823 = fa_fog_read(param_18, param_19, param_20, param_21);\n        vec3 _4828;\n        if (quad_fs_params[106].w < 0.5)\n        {\n            _4828 = _4823.xyz;\n        }\n        else\n        {\n            vec3 _4837;\n            if (quad_fs_params[106].w < 1.5)\n            {\n                _4837 = vec3(0.0);\n            }\n            else\n            {\n                _4837 = vec3(1.0 - _4823.w);\n            }\n            _4828 = _4837;\n        }\n        vec4 _4847 = frag_color;\n        vec3 _4853 = (_4847.xyz * _4823.w) + _4828;\n        frag_color.x = _4853.x;\n        frag_color.y = _4853.y;\n        frag_color.z = _4853.z;\n    }\n}\n\n",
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
            "inst_name": "_96",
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
              "slot": 8,
              "stage": "vertex",
              "name": "fa_vs_mask",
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
            "slot": 7,
            "stage": "vertex",
            "name": "fa_vs_mask_smp",
            "sampler_type": "filtering"
          },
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
            "stage": "vertex",
            "name": "fa_vs_mask_fa_vs_mask_smp",
            "view_name": "fa_vs_mask",
            "sampler_name": "fa_vs_mask_smp",
            "view_slot": 8,
            "sampler_slot": 7,
            "glsl_name": "fa_vs_mask_fa_vs_mask_smp"
          },
          {
            "slot": 1,
            "stage": "fragment",
            "name": "fa_fx_tex_fa_fx_smp",
            "view_name": "fa_fx_tex",
            "sampler_name": "fa_fx_smp",
            "view_slot": 30,
            "sampler_slot": 11,
            "glsl_name": "fa_fx_tex_fa_fx_smp"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "tex_smp",
            "view_name": "tex",
            "sampler_name": "smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "tex_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "normal_tex_smp",
            "view_name": "normal_tex",
            "sampler_name": "smp",
            "view_slot": 1,
            "sampler_slot": 0,
            "glsl_name": "normal_tex_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fx_gi_tex_light_smp",
            "view_name": "fx_gi_tex",
            "sampler_name": "light_smp",
            "view_slot": 14,
            "sampler_slot": 1,
            "glsl_name": "fx_gi_tex_light_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "light_tex_light_smp",
            "view_name": "light_tex",
            "sampler_name": "light_smp",
            "view_slot": 2,
            "sampler_slot": 1,
            "glsl_name": "light_tex_light_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "shadow_tex_shadow_smp",
            "view_name": "shadow_tex",
            "sampler_name": "shadow_smp",
            "view_slot": 3,
            "sampler_slot": 2,
            "glsl_name": "shadow_tex_shadow_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fx_cookie_tex_light_smp",
            "view_name": "fx_cookie_tex",
            "sampler_name": "light_smp",
            "view_slot": 13,
            "sampler_slot": 1,
            "glsl_name": "fx_cookie_tex_light_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fx_emissive_tex_smp",
            "view_name": "fx_emissive_tex",
            "sampler_name": "smp",
            "view_slot": 12,
            "sampler_slot": 0,
            "glsl_name": "fx_emissive_tex_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 4,
            "sampler_slot": 3,
            "glsl_name": "mask_mask_smp"
          },
          {
            "slot": 10,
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[107];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _143 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _149 = _143.y;\n    return vec2(_143.x, mix(_149, 1.0 - _149, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _192 = base_mode < 0.5;\n    bool _203;\n    if (!_192)\n    {\n        _203 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _203 = _192;\n    }\n    float _204;\n    if (_203)\n    {\n        _204 = shape_half.x;\n    }\n    else\n    {\n        _204 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _204);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec4 _230 = texture(mask_mask_smp, vec2(0.4000000059604644775390625, 0.0500000007450580596923828125));\n    s.color.x = _230.x;\n    s.color.y = _230.y;\n    s.color.z = _230.z;\n}\n\nvoid main()\n{\n    vec4 _245 = texture(tex_smp, uv);\n    vec3 param = _245.xyz;\n    float param_1 = xform.y;\n    vec3 _256 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_256, _245.w) * color;\n    float param_2 = 0.0;\n    vec4 _312 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_312);\n    fragment(param_3, param_4);\n    _312 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "inst_name": "_96",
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
              "slot": 8,
              "stage": "vertex",
              "name": "fa_vs_mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 7,
            "stage": "vertex",
            "name": "fa_vs_mask_smp",
            "sampler_type": "filtering"
          },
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
            "stage": "vertex",
            "name": "fa_vs_mask_fa_vs_mask_smp",
            "view_name": "fa_vs_mask",
            "sampler_name": "fa_vs_mask_smp",
            "view_slot": 8,
            "sampler_slot": 7,
            "glsl_name": "fa_vs_mask_fa_vs_mask_smp"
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
