{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "b5574d07b91d663032e15fb72c1ebfe85f7561d5e467ae21e59bb2be72a59635",
  "slang": "glsl430",
  "params": [
    "cut",
    "cutY"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nuniform vec4 vs_params[8];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _174 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _174;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[107];\nuniform vec4 fa_material[2];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 8) uniform sampler2D fa_fg_tex_shadow_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1407 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1417 = _1407 + vec3(dot(_1407, _1407.yzx + vec3(33.3300018310546875)));\n    return fract((_1417.x + _1417.y) * _1417.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1502 = int(fa_fx_v + 0.5);\n    int t = _1502;\n    int param = _1502;\n    vec4 _1506 = fa_fx_texel(param);\n    vec4 h0 = _1506;\n    fa_fx_glyph = _1506.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1532 = t;\n        int _1533 = _1532 + int(h0.x - 0.5);\n        t = _1533;\n        int param_2 = _1533;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1541 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1546 = fa_fx_texel(param_4);\n    t += 3;\n    int _1553 = int(h0.x + 0.5);\n    fa_fx_mask = _1553;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1546.xy;\n    vec2 cell = gcell;\n    vec2 _1568;\n    if (fa_fx_glyph)\n    {\n        _1568 = gframe.xy;\n    }\n    else\n    {\n        _1568 = _1541.xy;\n    }\n    vec2 lo = _1568;\n    vec2 _1579;\n    if (fa_fx_glyph)\n    {\n        _1579 = gframe.zw;\n    }\n    else\n    {\n        _1579 = _1541.zw;\n    }\n    vec2 hi = _1579;\n    if (h0.y > 0.5)\n    {\n        vec2 _1595 = _1541.xy;\n        vec2 _1598 = _1541.zw;\n        vec2 _1602 = floor(((uv - _1595) / _1598) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1602;\n        vec2 _1609 = _1595 + (_1602 * _1598);\n        lo = _1609;\n        hi = _1609 + _1546.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1553 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1553 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1553 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1553 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1553 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1553 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1553 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1553 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1757 = (_1553 & 256) != 0;\n    if (_1757)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1553 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1781 = (_1553 & 1024) != 0;\n    if (_1781)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1793 = (_1553 & 2048) != 0;\n    if (_1793)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1805 = (_1553 & 4096) != 0;\n    if (_1805)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1553 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1553 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1553 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1553 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1884 = (_1553 & 131072) != 0;\n    if (_1884)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1553 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1913 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1793)\n        {\n            float _1927 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1932 = (lo + hi) * 0.5;\n            p = _1932 + ((p - _1932) * vec2(1.0 / _1927, _1927));\n        }\n        if (_1884)\n        {\n            float _1952;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1952 = 1.0 - _1913.y;\n            }\n            else\n            {\n                _1952 = _1913.y;\n            }\n            float _1962 = clamp(_1952, 0.0, 1.0);\n            vec2 _4962 = p;\n            _4962.x = _4962.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1962) * _1962) * fa_fx_upp.x);\n            p = _4962;\n        }\n        if (_1781)\n        {\n            vec2 _1996 = (p - lo) / fa_fx_upp;\n            float _2001 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _2005 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_1996.y * _2001) + _2005), fa_fx_wave.y * sin((_1996.x * _2001) + _2005)) * fa_fx_upp);\n        }\n        if (_1757)\n        {\n            float _2050 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_2050, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_2050 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4971 = p;\n                _4971.x = _4971.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4971;\n            }\n        }\n        if (_1805)\n        {\n            vec2 _2099 = (p - lo) / fa_fx_upp;\n            vec2 _2105 = (hi - lo) / fa_fx_upp;\n            vec2 _2124 = lo + ((floor((floor(_2099 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _2127 = _2099.x;\n            bool _2128 = _2127 >= 0.0;\n            bool _2134;\n            if (_2128)\n            {\n                _2134 = _2099.y >= 0.0;\n            }\n            else\n            {\n                _2134 = _2128;\n            }\n            bool _2142;\n            if (_2134)\n            {\n                _2142 = _2127 <= _2105.x;\n            }\n            else\n            {\n                _2142 = _2134;\n            }\n            bool _2150;\n            if (_2142)\n            {\n                _2150 = _2099.y <= _2105.y;\n            }\n            else\n            {\n                _2150 = _2142;\n            }\n            vec2 _2152;\n            if (_2150)\n            {\n                vec2 _2158 = fa_fx_upp * 0.5;\n                _2152 = clamp(_2124, lo + _2158, hi - _2158);\n            }\n            else\n            {\n                _2152 = _2124;\n            }\n            p = _2152;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _982 = fa_linear_to_srgb(param);\n        c = _982;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _990 = fa_srgb_to_linear(param_1);\n            c = _990;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _2174 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _2174.x);\n    }\n    vec3 param = _2174.xyz;\n    float param_1 = xform.y;\n    vec3 _2188 = fa_tex_fix(param, param_1);\n    return vec4(_2188, _2174.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _2200 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _2206 = _2200.x;\n    bool _2208 = p.x >= (fa_fx_lo.x - _2206);\n    bool _2219;\n    if (_2208)\n    {\n        _2219 = p.y >= (fa_fx_lo.y - _2200.y);\n    }\n    else\n    {\n        _2219 = _2208;\n    }\n    bool _2230;\n    if (_2219)\n    {\n        _2230 = p.x <= (fa_fx_hi.x + _2206);\n    }\n    else\n    {\n        _2230 = _2219;\n    }\n    bool _2241;\n    if (_2230)\n    {\n        _2241 = p.y <= (fa_fx_hi.y + _2200.y);\n    }\n    else\n    {\n        _2241 = _2230;\n    }\n    return _2241;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _1027 = fa_srgb_to_linear(param);\n        c = _1027;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _2255;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _2261 = fa_linear_to_srgb(param);\n            _2255 = _2261;\n        }\n        else\n        {\n            _2255 = c;\n        }\n        vec3 res = c;\n        int _2274 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2274; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2298 = fa_fx_texel(param_2);\n            vec3 param_3 = _2298.xyz;\n            vec3 _2313 = scene_rgb(param_3);\n            res = mix(res, _2313, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2255, fa_fx_texel(param_1).xyz))) * _2298.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4987 = t;\n        _4987.w = 0.0;\n        t = _4987;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2383 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2387 = fa_fx_p - _2383;\n        vec2 param_2 = _2387;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2393 = fa_fx_p + _2383;\n        vec2 param_3 = _2393;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2387;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4989 = tr;\n            _4989.w = 0.0;\n            tr = _4989;\n        }\n        vec2 param_5 = _2393;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4991 = tb;\n            _4991.w = 0.0;\n            tb = _4991;\n        }\n        float _2422 = max(t.w, max(tr.w, tb.w));\n        vec3 _2443;\n        if (_2422 > 9.9999997473787516355514526367188e-06)\n        {\n            _2443 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2422);\n        }\n        else\n        {\n            _2443 = t.xyz;\n        }\n        t = vec4(_2443, _2422);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2466 = fa_fx_recolor(param_6);\n        vec4 _5002 = t;\n        _5002.x = _2466.x;\n        _5002.y = _2466.y;\n        _5002.z = _2466.z;\n        t = _5002;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _1001 = texture(tex_smp, p);\n    vec3 param = _1001.xyz;\n    float param_1 = xform.y;\n    vec3 _1011 = fa_tex_fix(param, param_1);\n    return vec4(_1011, _1001.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2478;\n    if (fa_fx_v > 0.5)\n    {\n        _2478 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2478 = tex_color(param);\n    }\n    return _2478;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3302 = (world_xy * quad_fs_params[101].xy) + quad_fs_params[101].zw;\n    vec4 _3309 = textureLod(fx_gi_tex_light_smp, _3302, 0.0);\n    float _3312 = _3302.x;\n    bool _3313 = _3312 >= 0.0;\n    bool _3319;\n    if (_3313)\n    {\n        _3319 = _3302.y >= 0.0;\n    }\n    else\n    {\n        _3319 = _3313;\n    }\n    bool _3325;\n    if (_3319)\n    {\n        _3325 = _3312 <= 1.0;\n    }\n    else\n    {\n        _3325 = _3319;\n    }\n    bool _3331;\n    if (_3325)\n    {\n        _3331 = _3302.y <= 1.0;\n    }\n    else\n    {\n        _3331 = _3325;\n    }\n    bool _3338;\n    if (_3331)\n    {\n        _3338 = _3309.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3338 = _3331;\n    }\n    vec3 _3339;\n    if (_3338)\n    {\n        _3339 = (_3309.xyz / vec3(_3309.w)) * quad_fs_params[102].x;\n    }\n    else\n    {\n        _3339 = vec3(0.0);\n    }\n    return _3339;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _501 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_501.x * 255.0) + 0.5) * 256.0) + floor((_501.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _598 = floor(tt);\n    float _608 = _598 - (1024.0 * floor(_598 * 0.0009765625));\n    float _611 = _608 + 1.0;\n    float i1 = _611;\n    if (_611 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _608;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _598);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _648 = length(d);\n    float result = 1.0;\n    if (_648 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _659 = atan(d.y, d.x);\n        float a = _659;\n        float _662;\n        if (_659 < 0.0)\n        {\n            _662 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _662 = a;\n        }\n        a = _662;\n        float _672 = _662 * 162.9746551513671875;\n        float _681 = min((size * 10.0) / _648, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _706 = floor(_672 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _681));\n            float param = v;\n            float param_1 = _706 - (1024.0 * floor(_706 * 0.0009765625));\n            float _720 = shadow_texel(param, param_1) * radius;\n            if (_720 < _648)\n            {\n                sum += _720;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _751 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _648)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _769 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _775 = 1.0 - (0.800000011920928955078125 * abs(_769));\n                float param_2 = v;\n                float param_3 = _672 + (_769 * _751);\n                float param_4 = _648;\n                float param_5 = radius;\n                acc += (_775 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _775;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _522 = length(d);\n    if (_522 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _533 = atan(d.y, d.x);\n    float a = _533;\n    float _536;\n    if (_533 < 0.0)\n    {\n        _536 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _536 = a;\n    }\n    a = _536;\n    float _548 = _536 * 162.9746551513671875;\n    float _553 = min(floor(_548), 1023.0);\n    float _560 = _553 + 1.0;\n    float i1 = _560;\n    if (_560 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _553;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _522) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _522) + 0.5, 0.0, 1.0), _548 - _553);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _855 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _859 = _855.x + 0.5;\n    vec2 c = vec2(_859, 0.5 - _855.y);\n    bool _867 = _859 >= 0.0;\n    bool _873;\n    if (_867)\n    {\n        _873 = c.x <= 1.0;\n    }\n    else\n    {\n        _873 = _867;\n    }\n    bool _879;\n    if (_873)\n    {\n        _879 = c.y >= 0.0;\n    }\n    else\n    {\n        _879 = _873;\n    }\n    bool _885;\n    if (_879)\n    {\n        _885 = c.y <= 1.0;\n    }\n    else\n    {\n        _885 = _879;\n    }\n    vec2 _887 = c;\n    vec2 _892 = clamp(_887, vec2(0.001953125), vec2(0.998046875));\n    c = _892;\n    return vec3(cell.x + (_892.x * cell.w), cell.y + (_892.y * cell.z), float(_885));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 65].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 65];\n    vec4 param_1 = quad_fs_params[i * 1 + 81];\n    vec2 param_2 = d;\n    vec3 _3276 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _3276.xy, 0.0);\n    return cookie_value(param_3) * _3276.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3361 = quad_fs_params[0].y > 0.5;\n    if (_3361)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3397 = fa_tex_fix(param, param_1);\n        vec3 _3400 = (_3397 * 2.0) - vec3(1.0);\n        float _3407 = cos(params.y);\n        float _3409 = sin(params.y);\n        n = normalize(vec3((vec2(_3407, _3409) * _3400.x) + ((vec2(-_3409, _3407) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3400.y), max(_3400.z, 0.0500000007450580596923828125)));\n    }\n    bool _3442 = !_3361;\n    bool _3448;\n    if (_3442)\n    {\n        _3448 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3448 = _3442;\n    }\n    vec3 _3451;\n    if (_3448)\n    {\n        _3451 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3451 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3451;\n    if (quad_fs_params[102].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3476;\n    if (_3448)\n    {\n        _3476 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3476 = _3448;\n    }\n    if (_3476)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3602;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3513;\n        if (!_3448)\n        {\n            _3513 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3513 = _3448;\n        }\n        if (_3513)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3539 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3539) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3558 = vec3(_3539, quad_fs_params[i * 1 + 5].z);\n            l = _3558 / vec3(max(length(_3558), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3539;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3539;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3361)\n        {\n            _3602 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3602 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3602));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3861 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3865 = uv * _3861;\n    float _3871 = _3861.x;\n    float _3873 = _3861.y;\n    float _3875 = clamp(shape_rs.x, 0.0, min(_3871, _3873));\n    vec2 _3886 = (abs(_3865) - _3861) + vec2(_3875);\n    float d = (length(max(_3886, vec2(0.0))) + min(max(_3886.x, _3886.y), 0.0)) - _3875;\n    float ax = params.y;\n    bool _3907 = params.y > 15.0;\n    if (_3907)\n    {\n        ax -= 20.0;\n    }\n    float _3918;\n    if (ax <= (-1.5))\n    {\n        _3918 = (-2.0) - ax;\n    }\n    else\n    {\n        _3918 = 0.0;\n    }\n    if (_3918 > 0.0)\n    {\n        float _3932 = _3918 * 0.5;\n        d = abs(d + _3932) - _3932;\n    }\n    float _3940 = fwidth(d);\n    float _3941 = max(_3940, 9.9999997473787516355514526367188e-05);\n    float _3951 = clamp(0.5 - (d / max(shape_rs.y, _3941)), 0.0, 1.0);\n    float _3956;\n    if (shape_rs.y > _3941)\n    {\n        _3956 = (_3951 * _3951) * (3.0 - (2.0 * _3951));\n    }\n    else\n    {\n        _3956 = _3951;\n    }\n    vec4 c = color;\n    bool _3976 = (_3918 <= 0.0) && (ax > (-0.5));\n    if (_3976)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3990 = cos(ax);\n            float _3992 = sin(ax);\n            g = ((dot(_3865, vec2(_3990, _3992)) / max((abs(_3990) * _3871) + (abs(_3992) * _3873), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3907)\n        {\n            vec4 _4035 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _4035;\n            vec3 param = _4035.xyz;\n            float param_1 = xform.y;\n            vec3 _4042 = fa_tex_fix(param, param_1);\n            vec4 _5067 = c;\n            _5067.x = _4042.x;\n            _5067.y = _4042.y;\n            _5067.z = _4042.z;\n            c = _5067;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _4054 = scene_rgb(param_2);\n            vec4 _4079 = mix(vec4(color.xyz * color.w, color.w), vec4(_4054 * color2.w, color2.w), vec4(g));\n            float _4081 = _4079.w;\n            vec3 _4083;\n            if (_4081 > 9.9999997473787516355514526367188e-06)\n            {\n                _4083 = _4079.xyz / vec3(_4081);\n            }\n            else\n            {\n                _4083 = color.xyz;\n            }\n            c = vec4(_4083, _4081);\n        }\n    }\n    vec4 _5076 = c;\n    _5076.w = _5076.w * _3956;\n    c = _5076;\n    if (_3976 || (shape_rs.y > 0.0))\n    {\n        float _4128 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _4137 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _4137 + vec3(_4128 * 0.0039215688593685626983642578125);\n            vec3 _4143 = fa_srgb_to_linear(param_4);\n            vec4 _5079 = c;\n            _5079.x = _4143.x;\n            _5079.y = _4143.y;\n            _5079.z = _4143.z;\n            c = _5079;\n        }\n        else\n        {\n            vec4 _4153 = c;\n            vec3 _4156 = _4153.xyz + vec3(_4128 * 0.0039215688593685626983642578125);\n            vec4 _5086 = _4153;\n            _5086.x = _4156.x;\n            _5086.y = _4156.y;\n            _5086.z = _4156.z;\n            c = _5086;\n        }\n        vec4 _5091 = c;\n        _5091.w = clamp(_5091.w + ((_4128 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _5091.w)), 0.0, 1.0);\n        c = _5091;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3639 = vec2(quad_fs_params[64].x, 0.0);\n    vec4 _3643 = textureGrad(tex_smp, fa_fx_p - _3639, fa_fx_ddx, fa_fx_ddy);\n    float _3644 = _3643.w;\n    vec4 _3656 = textureGrad(tex_smp, fa_fx_p + _3639, fa_fx_ddx, fa_fx_ddy);\n    float _3657 = _3656.w;\n    vec2 _3665 = vec2(0.0, quad_fs_params[64].y);\n    vec4 _3669 = textureGrad(tex_smp, fa_fx_p - _3665, fa_fx_ddx, fa_fx_ddy);\n    float _3670 = _3669.w;\n    vec4 _3682 = textureGrad(tex_smp, fa_fx_p + _3665, fa_fx_ddx, fa_fx_ddy);\n    float _3683 = _3682.w;\n    float _3698 = _3644 - _3657;\n    float _3701 = _3683 - _3670;\n    float _3711 = cos(params.y);\n    float _3713 = sin(params.y);\n    vec2 _3739 = ((vec2(_3711, _3713) * _3698) + ((vec2(-_3713, _3711) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3701)) / vec2(max(length(vec2(_3698, _3701)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3785 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3788 = length(_3785);\n            att = pow(clamp(1.0 - (_3788 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3785 / vec2(max(_3788, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3785;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3785;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3739, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[63].xyz) * (a0 * (1.0 - min(min(_3644, _3657), min(_3670, _3683))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _1056 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _1060 = _1056.y;\n    return vec2(_1056.x, mix(_1060, 1.0 - _1060, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _1096 = base_mode < 0.5;\n    bool _1107;\n    if (!_1096)\n    {\n        _1107 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _1107 = _1096;\n    }\n    float _1108;\n    if (_1107)\n    {\n        _1108 = shape_half.x;\n    }\n    else\n    {\n        _1108 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _1108);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n    bool _1127 = i.screen_uv.x < fa_material[0].x;\n    bool _1136;\n    if (!_1127)\n    {\n        _1136 = i.screen_uv.y < fa_material[1].x;\n    }\n    else\n    {\n        _1136 = _1127;\n    }\n    if (_1136)\n    {\n        discard;\n    }\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _1164 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _1169;\n    if (fa_fx_glyph)\n    {\n        _1169 = _1164.x;\n    }\n    else\n    {\n        _1169 = _1164.w;\n    }\n    bool _1182 = p.x >= lo.x;\n    bool _1190;\n    if (_1182)\n    {\n        _1190 = p.y >= lo.y;\n    }\n    else\n    {\n        _1190 = _1182;\n    }\n    bool _1198;\n    if (_1190)\n    {\n        _1198 = p.x <= hi.x;\n    }\n    else\n    {\n        _1198 = _1190;\n    }\n    bool _1206;\n    if (_1198)\n    {\n        _1206 = p.y <= hi.y;\n    }\n    else\n    {\n        _1206 = _1198;\n    }\n    return _1206 ? _1169 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1431 = floor(p);\n    vec2 _1434 = fract(p);\n    vec2 _1443 = (_1434 * _1434) * (vec2(3.0) - (_1434 * 2.0));\n    vec2 param = _1431;\n    vec2 param_1 = _1431 + vec2(1.0, 0.0);\n    float _1454 = _1443.x;\n    vec2 param_2 = _1431 + vec2(0.0, 1.0);\n    vec2 param_3 = _1431 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1454), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1454), _1443.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _1215 = float((i % 3) - 1);\n    vec2 d = vec2(_1215, float((i / 3) - 1));\n    bool _1223 = _1215 != 0.0;\n    bool _1229;\n    if (_1223)\n    {\n        _1229 = d.y != 0.0;\n    }\n    else\n    {\n        _1229 = _1223;\n    }\n    if (_1229 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1259;\n    float _1311;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _1259 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _1259 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1259;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1259) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1309 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1311 = min(m, _1309);\n            }\n            else\n            {\n                _1311 = max(m, _1309);\n            }\n            m = _1311;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1332 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1348 = (radius * float(k)) / _1332;\n        float _1355 = 1.0 - (float(k - 1) / _1332);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1348) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1355 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1332 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2502 = fa_fx_p - fa_fx_lo;\n    vec2 _2507 = _2502 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2511 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2512 = fa_fx_lo - _2511;\n    vec2 _2517 = fa_fx_hi + _2511;\n    bool _2523 = fa_fx_p.x >= _2512.x;\n    bool _2531;\n    if (_2523)\n    {\n        _2531 = fa_fx_p.y >= _2512.y;\n    }\n    else\n    {\n        _2531 = _2523;\n    }\n    bool _2539;\n    if (_2531)\n    {\n        _2539 = fa_fx_p.x <= _2517.x;\n    }\n    else\n    {\n        _2539 = _2531;\n    }\n    bool _2547;\n    if (_2539)\n    {\n        _2547 = fa_fx_p.y <= _2517.y;\n    }\n    else\n    {\n        _2547 = _2539;\n    }\n    bool inside = _2547;\n    bool _2549 = !_2547;\n    bool _2555;\n    if (_2549)\n    {\n        _2555 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2555 = _2549;\n    }\n    if (_2555)\n    {\n        vec2 _2562 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2562;\n        bool _2567 = fa_fx_in(param);\n        bool _2576;\n        if (!_2567)\n        {\n            vec2 param_1 = fa_fx_p + _2562;\n            _2576 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2576 = _2567;\n        }\n        inside = _2576;\n    }\n    float _2579;\n    if (inside)\n    {\n        _2579 = c.w;\n    }\n    else\n    {\n        _2579 = 0.0;\n    }\n    float alpha = _2579;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2512;\n    vec2 param_4 = _2517;\n    float _2596 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2502) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2639 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2646 = smoothstep(_2639, _2639 + 0.0199999995529651641845703125, n);\n        float _2650 = _2639 + fa_fx_dis_b.x;\n        alpha *= _2646;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2670 = scene_rgb(param_6);\n        rgb = mix(rgb, _2670, vec3(((1.0 - smoothstep(_2650, _2650 + 0.0199999995529651641845703125, n)) * _2646) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2709 = ((dot(_2507 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2720 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2726 = smoothstep(_2720, _2720 + 0.0199999995529651641845703125, _2709);\n        float _2730 = _2720 + fa_fx_burn_c.x;\n        alpha *= _2726;\n        vec3 _2770 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2774 = scene_rgb(param_7);\n        vec3 _2777 = mix(_2770, _2774, vec3((((1.0 - smoothstep(_2730, _2730 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2709)) * _2726) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2777;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2782 = scene_rgb(param_8);\n        rgb = mix(_2777, _2782, vec3(((1.0 - smoothstep(_2730, _2730 + 0.0199999995529651641845703125, _2709)) * _2726) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2803 = cos(fa_fx_grad_b.w);\n            float _2806 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2507 - vec2(0.5), vec2(_2803, _2806)) / ((abs(_2803) + abs(_2806)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2834 = scene_rgb(param_9);\n            rgb = mix(rgb, _2834, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2869 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2885 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2885 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2869))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2869), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2512;\n            vec2 param_14 = _2517;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2944 = scene_rgb(param_19);\n            rgb = mix(rgb, _2944, vec3((_2596 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _2963 = scene_rgb(param_20);\n            rgb = mix(rgb, _2963, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2996 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _3001 = 0.5 * _2996;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _3019 = scene_rgb(param_21);\n            rgb = mix(rgb, _3019, vec3((1.0 - smoothstep(0.0, _3001, abs(((dot(_2507 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2996, 1.0 + _3001, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _3035 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _3053 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _3057 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _3057;\n            vec2 param_23 = _2512;\n            vec2 param_24 = _2517;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _3053; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _3057 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2512;\n                vec2 param_29 = _2517;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _3109 = ((s / (2.0 + float(_3053))) * fa_fx_shad_a.w) * _3035;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _3113 = scene_rgb(param_30);\n            acc = vec4(_3113 * _3109, _3109);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2512;\n            vec2 param_33 = _2517;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _3149 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _3035;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _3153 = scene_rgb(param_37);\n            acc = vec4(_3153 * _3149, _3149) + (acc * (1.0 - _3149));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2512;\n            vec2 param_40 = _2517;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _3198 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2596)) * fa_fx_outl_a.w) * _3035;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _3202 = scene_rgb(param_45);\n            acc = vec4(_3202 * _3198, _3198) + (acc * (1.0 - _3198));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _3227 = acc;\n    vec4 _3231 = vec4(rgb * alpha, alpha) + (_3227 * (1.0 - alpha));\n    acc = _3231;\n    vec3 _3235;\n    if (_3231.w > 9.9999997473787516355514526367188e-06)\n    {\n        _3235 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _3235 = rgb;\n    }\n    return vec4(_3235, acc.w);\n}\n\nvec4 fa_fog_slice(vec4 g0, vec4 g1, int k, vec2 s)\n{\n    int _200 = int(g0.w);\n    vec2 _216 = clamp((s * g0.xy) - vec2(0.5), vec2(0.0), g0.xy - vec2(1.0));\n    ivec2 _221 = ivec2(_216);\n    ivec2 _232 = min((_221 + ivec2(1)), (ivec2(g0.xy) - ivec2(1)));\n    vec2 _237 = _216 - vec2(_221);\n    ivec2 _263 = ivec2((k - ((k / _200) * _200)) * int(g0.x), ((k / _200) * int(g0.y)) + int(g1.w));\n    vec4 _295 = vec4(_237.x);\n    return mix(mix(texelFetch(fa_fg_tex_shadow_smp, _263 + _221, 0), texelFetch(fa_fg_tex_shadow_smp, _263 + ivec2(_232.x, _221.y), 0), _295), mix(texelFetch(fa_fg_tex_shadow_smp, _263 + ivec2(_221.x, _232.y), 0), texelFetch(fa_fg_tex_shadow_smp, _263 + _232, 0), _295), vec4(_237.y));\n}\n\nvec4 fa_fog_read(vec4 g0, vec4 g1, vec2 s, float r)\n{\n    float _341 = clamp(r, 0.0, g1.y);\n    float _346;\n    if (_341 < g1.x)\n    {\n        _346 = _341 / g1.x;\n    }\n    else\n    {\n        _346 = 1.0 + (((g0.z - 1.0) * log(_341 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _371 = g0.z - 1.0;\n    int _373 = int(clamp(floor(_346), 0.0, _371));\n    float _377;\n    if (_373 == 0)\n    {\n        _377 = 0.0;\n    }\n    else\n    {\n        _377 = g1.x * exp((g1.z * float(_373 - 1)) / _371);\n    }\n    float _415 = clamp((_341 - _377) / max((g1.x * exp((g1.z * float(_373)) / _371)) - _377, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    vec4 lo = vec4(0.0);\n    if (_373 > 0)\n    {\n        vec4 param = g0;\n        vec4 param_1 = g1;\n        int param_2 = _373 - 1;\n        vec2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    vec4 param_4 = g0;\n    vec4 param_5 = g1;\n    int param_6 = _373;\n    vec2 param_7 = s;\n    vec4 _441 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _444 = _441.w;\n    float _448 = max(_444 - lo.w, 0.0);\n    float _452;\n    if (_448 > 9.9999997473787516355514526367188e-05)\n    {\n        float _456 = -_448;\n        _452 = (1.0 - exp(_456 * _415)) / (1.0 - exp(_456));\n    }\n    else\n    {\n        _452 = _415;\n    }\n    return vec4(mix(lo.xyz, _441.xyz, vec3(_452)), exp(-mix(lo.w, _444, _415)));\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _4182 = fa_fx_v > 0.5;\n    if (_4182)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _4194 = params.x > 31.5;\n    if (_4194)\n    {\n        mode -= 32.0;\n    }\n    float _4202 = mode;\n    bool _4204 = _4202 > 15.5;\n    if (_4204)\n    {\n        mode -= 16.0;\n    }\n    float _4212 = mode;\n    bool _4214 = _4212 > 7.5;\n    if (_4214)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_4204)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_4204)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _4272 = fa_fx_color();\n                vec4 _4274 = _4272 * color;\n                vec4 param_4 = _4274;\n                float param_5 = mode;\n                float _4281 = _4274.w;\n                frag_color = vec4(lit_color(param_4, param_5), _4281);\n                if (quad_fs_params[63].w > 0.5)\n                {\n                    float param_6 = _4281;\n                    float param_7 = mode;\n                    vec4 _4297 = frag_color;\n                    vec3 _4299 = _4297.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4299.x;\n                    frag_color.y = _4299.y;\n                    frag_color.z = _4299.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_4182)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4321 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4325 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4325 * _4321.xyz, color.w * _4321.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4357 = length(uv);\n                    float _4360 = fwidth(_4357);\n                    float _4361 = max(_4360, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4357) / _4361) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4357) / _4361) + 0.5, 0.0, 1.0) * clamp(((_4357 - params.y) / _4361) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4401 = clamp(1.0 - _4357, 0.0, 1.0);\n                            cov = (_4401 * _4401) * (3.0 - (2.0 * _4401));\n                        }\n                    }\n                    vec3 _4410;\n                    if (_4204)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4410 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4410 = color.xyz;\n                    }\n                    frag_color = vec4(_4410, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[61].w > 0.5)\n    {\n        vec3 e = quad_fs_params[61].xyz;\n        if (quad_fs_params[61].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[62].xy) + quad_fs_params[62].zw, fa_fx_ddx * quad_fs_params[62].xy, fa_fx_ddy * quad_fs_params[62].xy).xyz;\n            float param_12 = quad_fs_params[61].w - 2.0;\n            vec3 _4474 = fa_tex_fix(param_11, param_12);\n            e *= _4474;\n        }\n        vec4 _4478 = frag_color;\n        vec3 _4480 = _4478.xyz + e;\n        frag_color.x = _4480.x;\n        frag_color.y = _4480.y;\n        frag_color.z = _4480.z;\n    }\n    float param_13 = mode;\n    QuadInput _4490 = fa_quad_input(param_13);\n    vec4 _4892 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(fa_fx_p, _4490.color, _4490.world_pos, _4490.screen_uv, _4490.time, _4490.mode, _4490.custom, _4490.life);\n    QuadSurface param_15 = QuadSurface(_4892);\n    fragment(param_14, param_15);\n    _4892 = param_15.color;\n    frag_color = param_15.color;\n    if (_4182)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_4194)\n    {\n        vec4 _4515 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4520 = scene_rgb(param_17);\n        vec3 _4524 = mix(_4515.xyz, _4520, vec3(color2.w));\n        frag_color.x = _4524.x;\n        frag_color.y = _4524.y;\n        frag_color.z = _4524.z;\n    }\n    if (_4214)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4547 = quad_fs_params[53].w > 0.0;\n    bool _4555;\n    if (!_4547)\n    {\n        _4555 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4555 = _4547;\n    }\n    if (_4555)\n    {\n        vec3 _4569 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4575 = dot(_4569, quad_fs_params[55].xyz);\n        bool _4579 = quad_fs_params[55].w > 0.5;\n        float _4580;\n        if (_4579)\n        {\n            _4580 = _4575;\n        }\n        else\n        {\n            _4580 = length(_4569);\n        }\n        float _4592 = _4580 - quad_fs_params[54].x;\n        if (_4592 > 0.0)\n        {\n            float _4601 = quad_fs_params[53].w * _4592;\n            float tau = _4601 * _4601;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4617;\n                if (_4579)\n                {\n                    _4617 = world_xy.y - (quad_fs_params[55].y * _4575);\n                }\n                else\n                {\n                    _4617 = quad_fs_params[56].y;\n                }\n                float _4638 = mix(_4617, world_xy.y, clamp(quad_fs_params[54].x / _4580, 0.0, 1.0));\n                float _4642 = world_xy.y - _4638;\n                float _4647 = _4638 - quad_fs_params[54].z;\n                float _4652 = world_xy.y - quad_fs_params[54].z;\n                bool _4655 = _4647 <= 0.0;\n                bool _4656 = !_4655;\n                bool _4662;\n                if (_4656)\n                {\n                    _4662 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4662 = _4655;\n                }\n                float _4663;\n                if (_4662)\n                {\n                    _4663 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4663 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4647, 80.0));\n                }\n                bool _4690;\n                if (_4656)\n                {\n                    _4690 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4690 = _4655;\n                }\n                float _4691;\n                if (_4690)\n                {\n                    _4691 = quad_fs_params[54].y * _4647;\n                }\n                else\n                {\n                    _4691 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4647, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4716 = _4652 <= 0.0;\n                bool _4723;\n                if (!_4716)\n                {\n                    _4723 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4723 = _4716;\n                }\n                float _4724;\n                if (_4723)\n                {\n                    _4724 = quad_fs_params[54].y * _4652;\n                }\n                else\n                {\n                    _4724 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4652, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4751;\n                if (abs(_4642) < 0.001000000047497451305389404296875)\n                {\n                    _4751 = _4663;\n                }\n                else\n                {\n                    _4751 = (_4724 - _4691) / _4642;\n                }\n                tau += (_4592 * max(_4751, 0.0));\n            }\n            vec4 _4774 = frag_color;\n            vec3 _4782 = mix(_4774.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4782.x;\n            frag_color.y = _4782.y;\n            frag_color.z = _4782.z;\n        }\n    }\n    if (quad_fs_params[103].x > 0.0)\n    {\n        vec4 param_18 = quad_fs_params[103];\n        vec4 param_19 = quad_fs_params[104];\n        vec2 param_20 = (gl_FragCoord.xy - quad_fs_params[105].xy) * quad_fs_params[105].zw;\n        float param_21 = length(vec3(world_xy, world_z) - quad_fs_params[106].xyz);\n        vec4 _4829 = fa_fog_read(param_18, param_19, param_20, param_21);\n        vec3 _4834;\n        if (quad_fs_params[106].w < 0.5)\n        {\n            _4834 = _4829.xyz;\n        }\n        else\n        {\n            vec3 _4843;\n            if (quad_fs_params[106].w < 1.5)\n            {\n                _4843 = vec3(0.0);\n            }\n            else\n            {\n                _4843 = vec3(1.0 - _4829.w);\n            }\n            _4834 = _4843;\n        }\n        vec4 _4853 = frag_color;\n        vec3 _4859 = (_4853.xyz * _4829.w) + _4834;\n        frag_color.x = _4859.x;\n        frag_color.y = _4859.y;\n        frag_color.z = _4859.z;\n    }\n}\n\n",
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_1124",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[107];\nuniform vec4 fa_material[2];\nlayout(binding = 0) uniform sampler2D tex_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _143 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _149 = _143.y;\n    return vec2(_143.x, mix(_149, 1.0 - _149, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _192 = base_mode < 0.5;\n    bool _203;\n    if (!_192)\n    {\n        _203 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _203 = _192;\n    }\n    float _204;\n    if (_203)\n    {\n        _204 = shape_half.x;\n    }\n    else\n    {\n        _204 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _204);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, QuadSurface s)\n{\n    bool _224 = i.screen_uv.x < fa_material[0].x;\n    bool _233;\n    if (!_224)\n    {\n        _233 = i.screen_uv.y < fa_material[1].x;\n    }\n    else\n    {\n        _233 = _224;\n    }\n    if (_233)\n    {\n        discard;\n    }\n}\n\nvoid main()\n{\n    vec4 _249 = texture(tex_smp, uv);\n    vec3 param = _249.xyz;\n    float param_1 = xform.y;\n    vec3 _260 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_260, _249.w) * color;\n    float param_2 = 0.0;\n    vec4 _316 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_316);\n    fragment(param_3, param_4);\n    _316 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "size": 32,
            "struct_name": "fa_material",
            "inst_name": "_221",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
