{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "b5574d07b91d663032e15fb72c1ebfe85f7561d5e467ae21e59bb2be72a59635",
  "slang": "glsl430",
  "params": [
    "tint"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nuniform vec4 vs_params[8];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _174 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _174;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[107];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 8) uniform sampler2D fa_fg_tex_shadow_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1413 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1423 = _1413 + vec3(dot(_1413, _1413.yzx + vec3(33.3300018310546875)));\n    return fract((_1423.x + _1423.y) * _1423.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1508 = int(fa_fx_v + 0.5);\n    int t = _1508;\n    int param = _1508;\n    vec4 _1512 = fa_fx_texel(param);\n    vec4 h0 = _1512;\n    fa_fx_glyph = _1512.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1538 = t;\n        int _1539 = _1538 + int(h0.x - 0.5);\n        t = _1539;\n        int param_2 = _1539;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1547 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1552 = fa_fx_texel(param_4);\n    t += 3;\n    int _1559 = int(h0.x + 0.5);\n    fa_fx_mask = _1559;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1552.xy;\n    vec2 cell = gcell;\n    vec2 _1574;\n    if (fa_fx_glyph)\n    {\n        _1574 = gframe.xy;\n    }\n    else\n    {\n        _1574 = _1547.xy;\n    }\n    vec2 lo = _1574;\n    vec2 _1585;\n    if (fa_fx_glyph)\n    {\n        _1585 = gframe.zw;\n    }\n    else\n    {\n        _1585 = _1547.zw;\n    }\n    vec2 hi = _1585;\n    if (h0.y > 0.5)\n    {\n        vec2 _1601 = _1547.xy;\n        vec2 _1604 = _1547.zw;\n        vec2 _1608 = floor(((uv - _1601) / _1604) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1608;\n        vec2 _1615 = _1601 + (_1608 * _1604);\n        lo = _1615;\n        hi = _1615 + _1552.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1559 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1559 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1559 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1559 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1559 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1559 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1559 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1559 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1763 = (_1559 & 256) != 0;\n    if (_1763)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1559 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1787 = (_1559 & 1024) != 0;\n    if (_1787)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1799 = (_1559 & 2048) != 0;\n    if (_1799)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1811 = (_1559 & 4096) != 0;\n    if (_1811)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1559 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1559 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1559 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1559 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1890 = (_1559 & 131072) != 0;\n    if (_1890)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1559 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1919 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1799)\n        {\n            float _1933 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1938 = (lo + hi) * 0.5;\n            p = _1938 + ((p - _1938) * vec2(1.0 / _1933, _1933));\n        }\n        if (_1890)\n        {\n            float _1958;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1958 = 1.0 - _1919.y;\n            }\n            else\n            {\n                _1958 = _1919.y;\n            }\n            float _1968 = clamp(_1958, 0.0, 1.0);\n            vec2 _4968 = p;\n            _4968.x = _4968.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1968) * _1968) * fa_fx_upp.x);\n            p = _4968;\n        }\n        if (_1787)\n        {\n            vec2 _2002 = (p - lo) / fa_fx_upp;\n            float _2007 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _2011 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_2002.y * _2007) + _2011), fa_fx_wave.y * sin((_2002.x * _2007) + _2011)) * fa_fx_upp);\n        }\n        if (_1763)\n        {\n            float _2056 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_2056, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_2056 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4977 = p;\n                _4977.x = _4977.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4977;\n            }\n        }\n        if (_1811)\n        {\n            vec2 _2105 = (p - lo) / fa_fx_upp;\n            vec2 _2111 = (hi - lo) / fa_fx_upp;\n            vec2 _2130 = lo + ((floor((floor(_2105 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _2133 = _2105.x;\n            bool _2134 = _2133 >= 0.0;\n            bool _2140;\n            if (_2134)\n            {\n                _2140 = _2105.y >= 0.0;\n            }\n            else\n            {\n                _2140 = _2134;\n            }\n            bool _2148;\n            if (_2140)\n            {\n                _2148 = _2133 <= _2111.x;\n            }\n            else\n            {\n                _2148 = _2140;\n            }\n            bool _2156;\n            if (_2148)\n            {\n                _2156 = _2105.y <= _2111.y;\n            }\n            else\n            {\n                _2156 = _2148;\n            }\n            vec2 _2158;\n            if (_2156)\n            {\n                vec2 _2164 = fa_fx_upp * 0.5;\n                _2158 = clamp(_2130, lo + _2164, hi - _2164);\n            }\n            else\n            {\n                _2158 = _2130;\n            }\n            p = _2158;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _985 = fa_linear_to_srgb(param);\n        c = _985;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _993 = fa_srgb_to_linear(param_1);\n            c = _993;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _2180 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _2180.x);\n    }\n    vec3 param = _2180.xyz;\n    float param_1 = xform.y;\n    vec3 _2194 = fa_tex_fix(param, param_1);\n    return vec4(_2194, _2180.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _2206 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _2212 = _2206.x;\n    bool _2214 = p.x >= (fa_fx_lo.x - _2212);\n    bool _2225;\n    if (_2214)\n    {\n        _2225 = p.y >= (fa_fx_lo.y - _2206.y);\n    }\n    else\n    {\n        _2225 = _2214;\n    }\n    bool _2236;\n    if (_2225)\n    {\n        _2236 = p.x <= (fa_fx_hi.x + _2212);\n    }\n    else\n    {\n        _2236 = _2225;\n    }\n    bool _2247;\n    if (_2236)\n    {\n        _2247 = p.y <= (fa_fx_hi.y + _2206.y);\n    }\n    else\n    {\n        _2247 = _2236;\n    }\n    return _2247;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _1030 = fa_srgb_to_linear(param);\n        c = _1030;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _2261;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _2267 = fa_linear_to_srgb(param);\n            _2261 = _2267;\n        }\n        else\n        {\n            _2261 = c;\n        }\n        vec3 res = c;\n        int _2280 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2280; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2304 = fa_fx_texel(param_2);\n            vec3 param_3 = _2304.xyz;\n            vec3 _2319 = scene_rgb(param_3);\n            res = mix(res, _2319, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2261, fa_fx_texel(param_1).xyz))) * _2304.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4993 = t;\n        _4993.w = 0.0;\n        t = _4993;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2389 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2393 = fa_fx_p - _2389;\n        vec2 param_2 = _2393;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2399 = fa_fx_p + _2389;\n        vec2 param_3 = _2399;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2393;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4995 = tr;\n            _4995.w = 0.0;\n            tr = _4995;\n        }\n        vec2 param_5 = _2399;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4997 = tb;\n            _4997.w = 0.0;\n            tb = _4997;\n        }\n        float _2428 = max(t.w, max(tr.w, tb.w));\n        vec3 _2449;\n        if (_2428 > 9.9999997473787516355514526367188e-06)\n        {\n            _2449 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2428);\n        }\n        else\n        {\n            _2449 = t.xyz;\n        }\n        t = vec4(_2449, _2428);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2472 = fa_fx_recolor(param_6);\n        vec4 _5008 = t;\n        _5008.x = _2472.x;\n        _5008.y = _2472.y;\n        _5008.z = _2472.z;\n        t = _5008;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _1004 = texture(tex_smp, p);\n    vec3 param = _1004.xyz;\n    float param_1 = xform.y;\n    vec3 _1014 = fa_tex_fix(param, param_1);\n    return vec4(_1014, _1004.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2484;\n    if (fa_fx_v > 0.5)\n    {\n        _2484 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2484 = tex_color(param);\n    }\n    return _2484;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3308 = (world_xy * quad_fs_params[101].xy) + quad_fs_params[101].zw;\n    vec4 _3315 = textureLod(fx_gi_tex_light_smp, _3308, 0.0);\n    float _3318 = _3308.x;\n    bool _3319 = _3318 >= 0.0;\n    bool _3325;\n    if (_3319)\n    {\n        _3325 = _3308.y >= 0.0;\n    }\n    else\n    {\n        _3325 = _3319;\n    }\n    bool _3331;\n    if (_3325)\n    {\n        _3331 = _3318 <= 1.0;\n    }\n    else\n    {\n        _3331 = _3325;\n    }\n    bool _3337;\n    if (_3331)\n    {\n        _3337 = _3308.y <= 1.0;\n    }\n    else\n    {\n        _3337 = _3331;\n    }\n    bool _3344;\n    if (_3337)\n    {\n        _3344 = _3315.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3344 = _3337;\n    }\n    vec3 _3345;\n    if (_3344)\n    {\n        _3345 = (_3315.xyz / vec3(_3315.w)) * quad_fs_params[102].x;\n    }\n    else\n    {\n        _3345 = vec3(0.0);\n    }\n    return _3345;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _504 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_504.x * 255.0) + 0.5) * 256.0) + floor((_504.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _601 = floor(tt);\n    float _611 = _601 - (1024.0 * floor(_601 * 0.0009765625));\n    float _614 = _611 + 1.0;\n    float i1 = _614;\n    if (_614 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _611;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _601);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _651 = length(d);\n    float result = 1.0;\n    if (_651 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _662 = atan(d.y, d.x);\n        float a = _662;\n        float _665;\n        if (_662 < 0.0)\n        {\n            _665 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _665 = a;\n        }\n        a = _665;\n        float _675 = _665 * 162.9746551513671875;\n        float _684 = min((size * 10.0) / _651, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _709 = floor(_675 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _684));\n            float param = v;\n            float param_1 = _709 - (1024.0 * floor(_709 * 0.0009765625));\n            float _723 = shadow_texel(param, param_1) * radius;\n            if (_723 < _651)\n            {\n                sum += _723;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _754 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _651)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _772 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _778 = 1.0 - (0.800000011920928955078125 * abs(_772));\n                float param_2 = v;\n                float param_3 = _675 + (_772 * _754);\n                float param_4 = _651;\n                float param_5 = radius;\n                acc += (_778 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _778;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _525 = length(d);\n    if (_525 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _536 = atan(d.y, d.x);\n    float a = _536;\n    float _539;\n    if (_536 < 0.0)\n    {\n        _539 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _539 = a;\n    }\n    a = _539;\n    float _551 = _539 * 162.9746551513671875;\n    float _556 = min(floor(_551), 1023.0);\n    float _563 = _556 + 1.0;\n    float i1 = _563;\n    if (_563 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _556;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _525) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _525) + 0.5, 0.0, 1.0), _551 - _556);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _858 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _862 = _858.x + 0.5;\n    vec2 c = vec2(_862, 0.5 - _858.y);\n    bool _870 = _862 >= 0.0;\n    bool _876;\n    if (_870)\n    {\n        _876 = c.x <= 1.0;\n    }\n    else\n    {\n        _876 = _870;\n    }\n    bool _882;\n    if (_876)\n    {\n        _882 = c.y >= 0.0;\n    }\n    else\n    {\n        _882 = _876;\n    }\n    bool _888;\n    if (_882)\n    {\n        _888 = c.y <= 1.0;\n    }\n    else\n    {\n        _888 = _882;\n    }\n    vec2 _890 = c;\n    vec2 _895 = clamp(_890, vec2(0.001953125), vec2(0.998046875));\n    c = _895;\n    return vec3(cell.x + (_895.x * cell.w), cell.y + (_895.y * cell.z), float(_888));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 65].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 65];\n    vec4 param_1 = quad_fs_params[i * 1 + 81];\n    vec2 param_2 = d;\n    vec3 _3282 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _3282.xy, 0.0);\n    return cookie_value(param_3) * _3282.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3367 = quad_fs_params[0].y > 0.5;\n    if (_3367)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3403 = fa_tex_fix(param, param_1);\n        vec3 _3406 = (_3403 * 2.0) - vec3(1.0);\n        float _3413 = cos(params.y);\n        float _3415 = sin(params.y);\n        n = normalize(vec3((vec2(_3413, _3415) * _3406.x) + ((vec2(-_3415, _3413) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3406.y), max(_3406.z, 0.0500000007450580596923828125)));\n    }\n    bool _3448 = !_3367;\n    bool _3454;\n    if (_3448)\n    {\n        _3454 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3454 = _3448;\n    }\n    vec3 _3457;\n    if (_3454)\n    {\n        _3457 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3457 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3457;\n    if (quad_fs_params[102].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3482;\n    if (_3454)\n    {\n        _3482 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3482 = _3454;\n    }\n    if (_3482)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3608;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3519;\n        if (!_3454)\n        {\n            _3519 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3519 = _3454;\n        }\n        if (_3519)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3545 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3545) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3564 = vec3(_3545, quad_fs_params[i * 1 + 5].z);\n            l = _3564 / vec3(max(length(_3564), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3545;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3545;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3367)\n        {\n            _3608 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3608 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3608));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3867 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3871 = uv * _3867;\n    float _3877 = _3867.x;\n    float _3879 = _3867.y;\n    float _3881 = clamp(shape_rs.x, 0.0, min(_3877, _3879));\n    vec2 _3892 = (abs(_3871) - _3867) + vec2(_3881);\n    float d = (length(max(_3892, vec2(0.0))) + min(max(_3892.x, _3892.y), 0.0)) - _3881;\n    float ax = params.y;\n    bool _3913 = params.y > 15.0;\n    if (_3913)\n    {\n        ax -= 20.0;\n    }\n    float _3924;\n    if (ax <= (-1.5))\n    {\n        _3924 = (-2.0) - ax;\n    }\n    else\n    {\n        _3924 = 0.0;\n    }\n    if (_3924 > 0.0)\n    {\n        float _3938 = _3924 * 0.5;\n        d = abs(d + _3938) - _3938;\n    }\n    float _3946 = fwidth(d);\n    float _3947 = max(_3946, 9.9999997473787516355514526367188e-05);\n    float _3957 = clamp(0.5 - (d / max(shape_rs.y, _3947)), 0.0, 1.0);\n    float _3962;\n    if (shape_rs.y > _3947)\n    {\n        _3962 = (_3957 * _3957) * (3.0 - (2.0 * _3957));\n    }\n    else\n    {\n        _3962 = _3957;\n    }\n    vec4 c = color;\n    bool _3982 = (_3924 <= 0.0) && (ax > (-0.5));\n    if (_3982)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3996 = cos(ax);\n            float _3998 = sin(ax);\n            g = ((dot(_3871, vec2(_3996, _3998)) / max((abs(_3996) * _3877) + (abs(_3998) * _3879), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3913)\n        {\n            vec4 _4041 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _4041;\n            vec3 param = _4041.xyz;\n            float param_1 = xform.y;\n            vec3 _4048 = fa_tex_fix(param, param_1);\n            vec4 _5073 = c;\n            _5073.x = _4048.x;\n            _5073.y = _4048.y;\n            _5073.z = _4048.z;\n            c = _5073;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _4060 = scene_rgb(param_2);\n            vec4 _4085 = mix(vec4(color.xyz * color.w, color.w), vec4(_4060 * color2.w, color2.w), vec4(g));\n            float _4087 = _4085.w;\n            vec3 _4089;\n            if (_4087 > 9.9999997473787516355514526367188e-06)\n            {\n                _4089 = _4085.xyz / vec3(_4087);\n            }\n            else\n            {\n                _4089 = color.xyz;\n            }\n            c = vec4(_4089, _4087);\n        }\n    }\n    vec4 _5082 = c;\n    _5082.w = _5082.w * _3962;\n    c = _5082;\n    if (_3982 || (shape_rs.y > 0.0))\n    {\n        float _4134 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _4143 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _4143 + vec3(_4134 * 0.0039215688593685626983642578125);\n            vec3 _4149 = fa_srgb_to_linear(param_4);\n            vec4 _5085 = c;\n            _5085.x = _4149.x;\n            _5085.y = _4149.y;\n            _5085.z = _4149.z;\n            c = _5085;\n        }\n        else\n        {\n            vec4 _4159 = c;\n            vec3 _4162 = _4159.xyz + vec3(_4134 * 0.0039215688593685626983642578125);\n            vec4 _5092 = _4159;\n            _5092.x = _4162.x;\n            _5092.y = _4162.y;\n            _5092.z = _4162.z;\n            c = _5092;\n        }\n        vec4 _5097 = c;\n        _5097.w = clamp(_5097.w + ((_4134 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _5097.w)), 0.0, 1.0);\n        c = _5097;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3645 = vec2(quad_fs_params[64].x, 0.0);\n    vec4 _3649 = textureGrad(tex_smp, fa_fx_p - _3645, fa_fx_ddx, fa_fx_ddy);\n    float _3650 = _3649.w;\n    vec4 _3662 = textureGrad(tex_smp, fa_fx_p + _3645, fa_fx_ddx, fa_fx_ddy);\n    float _3663 = _3662.w;\n    vec2 _3671 = vec2(0.0, quad_fs_params[64].y);\n    vec4 _3675 = textureGrad(tex_smp, fa_fx_p - _3671, fa_fx_ddx, fa_fx_ddy);\n    float _3676 = _3675.w;\n    vec4 _3688 = textureGrad(tex_smp, fa_fx_p + _3671, fa_fx_ddx, fa_fx_ddy);\n    float _3689 = _3688.w;\n    float _3704 = _3650 - _3663;\n    float _3707 = _3689 - _3676;\n    float _3717 = cos(params.y);\n    float _3719 = sin(params.y);\n    vec2 _3745 = ((vec2(_3717, _3719) * _3704) + ((vec2(-_3719, _3717) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3707)) / vec2(max(length(vec2(_3704, _3707)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3791 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3794 = length(_3791);\n            att = pow(clamp(1.0 - (_3794 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3791 / vec2(max(_3794, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3791;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3791;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3745, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[63].xyz) * (a0 * (1.0 - min(min(_3650, _3663), min(_3676, _3689))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _1064 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _1068 = _1064.y;\n    return vec2(_1064.x, mix(_1068, 1.0 - _1068, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _1104 = base_mode < 0.5;\n    bool _1115;\n    if (!_1104)\n    {\n        _1115 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _1115 = _1104;\n    }\n    float _1116;\n    if (_1115)\n    {\n        _1116 = shape_half.x;\n    }\n    else\n    {\n        _1116 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _1116);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec3 fa_scene_rgb(vec3 c)\n{\n    vec3 param = c;\n    vec3 _1036 = scene_rgb(param);\n    return _1036;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec3 param = fa_material[0].xyz;\n    vec4 _1137 = s.color;\n    vec3 _1139 = _1137.xyz * fa_scene_rgb(param);\n    s.color.x = _1139.x;\n    s.color.y = _1139.y;\n    s.color.z = _1139.z;\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _1170 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _1175;\n    if (fa_fx_glyph)\n    {\n        _1175 = _1170.x;\n    }\n    else\n    {\n        _1175 = _1170.w;\n    }\n    bool _1188 = p.x >= lo.x;\n    bool _1196;\n    if (_1188)\n    {\n        _1196 = p.y >= lo.y;\n    }\n    else\n    {\n        _1196 = _1188;\n    }\n    bool _1204;\n    if (_1196)\n    {\n        _1204 = p.x <= hi.x;\n    }\n    else\n    {\n        _1204 = _1196;\n    }\n    bool _1212;\n    if (_1204)\n    {\n        _1212 = p.y <= hi.y;\n    }\n    else\n    {\n        _1212 = _1204;\n    }\n    return _1212 ? _1175 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1437 = floor(p);\n    vec2 _1440 = fract(p);\n    vec2 _1449 = (_1440 * _1440) * (vec2(3.0) - (_1440 * 2.0));\n    vec2 param = _1437;\n    vec2 param_1 = _1437 + vec2(1.0, 0.0);\n    float _1460 = _1449.x;\n    vec2 param_2 = _1437 + vec2(0.0, 1.0);\n    vec2 param_3 = _1437 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1460), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1460), _1449.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _1221 = float((i % 3) - 1);\n    vec2 d = vec2(_1221, float((i / 3) - 1));\n    bool _1229 = _1221 != 0.0;\n    bool _1235;\n    if (_1229)\n    {\n        _1235 = d.y != 0.0;\n    }\n    else\n    {\n        _1235 = _1229;\n    }\n    if (_1235 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1265;\n    float _1317;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _1265 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _1265 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1265;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1265) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1315 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1317 = min(m, _1315);\n            }\n            else\n            {\n                _1317 = max(m, _1315);\n            }\n            m = _1317;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1338 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1354 = (radius * float(k)) / _1338;\n        float _1361 = 1.0 - (float(k - 1) / _1338);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1354) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1361 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1338 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2508 = fa_fx_p - fa_fx_lo;\n    vec2 _2513 = _2508 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2517 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2518 = fa_fx_lo - _2517;\n    vec2 _2523 = fa_fx_hi + _2517;\n    bool _2529 = fa_fx_p.x >= _2518.x;\n    bool _2537;\n    if (_2529)\n    {\n        _2537 = fa_fx_p.y >= _2518.y;\n    }\n    else\n    {\n        _2537 = _2529;\n    }\n    bool _2545;\n    if (_2537)\n    {\n        _2545 = fa_fx_p.x <= _2523.x;\n    }\n    else\n    {\n        _2545 = _2537;\n    }\n    bool _2553;\n    if (_2545)\n    {\n        _2553 = fa_fx_p.y <= _2523.y;\n    }\n    else\n    {\n        _2553 = _2545;\n    }\n    bool inside = _2553;\n    bool _2555 = !_2553;\n    bool _2561;\n    if (_2555)\n    {\n        _2561 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2561 = _2555;\n    }\n    if (_2561)\n    {\n        vec2 _2568 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2568;\n        bool _2573 = fa_fx_in(param);\n        bool _2582;\n        if (!_2573)\n        {\n            vec2 param_1 = fa_fx_p + _2568;\n            _2582 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2582 = _2573;\n        }\n        inside = _2582;\n    }\n    float _2585;\n    if (inside)\n    {\n        _2585 = c.w;\n    }\n    else\n    {\n        _2585 = 0.0;\n    }\n    float alpha = _2585;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2518;\n    vec2 param_4 = _2523;\n    float _2602 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2508) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2645 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2652 = smoothstep(_2645, _2645 + 0.0199999995529651641845703125, n);\n        float _2656 = _2645 + fa_fx_dis_b.x;\n        alpha *= _2652;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2676 = scene_rgb(param_6);\n        rgb = mix(rgb, _2676, vec3(((1.0 - smoothstep(_2656, _2656 + 0.0199999995529651641845703125, n)) * _2652) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2715 = ((dot(_2513 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2726 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2732 = smoothstep(_2726, _2726 + 0.0199999995529651641845703125, _2715);\n        float _2736 = _2726 + fa_fx_burn_c.x;\n        alpha *= _2732;\n        vec3 _2776 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2780 = scene_rgb(param_7);\n        vec3 _2783 = mix(_2776, _2780, vec3((((1.0 - smoothstep(_2736, _2736 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2715)) * _2732) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2783;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2788 = scene_rgb(param_8);\n        rgb = mix(_2783, _2788, vec3(((1.0 - smoothstep(_2736, _2736 + 0.0199999995529651641845703125, _2715)) * _2732) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2809 = cos(fa_fx_grad_b.w);\n            float _2812 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2513 - vec2(0.5), vec2(_2809, _2812)) / ((abs(_2809) + abs(_2812)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2840 = scene_rgb(param_9);\n            rgb = mix(rgb, _2840, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2875 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2891 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2891 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2875))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2875), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2518;\n            vec2 param_14 = _2523;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2950 = scene_rgb(param_19);\n            rgb = mix(rgb, _2950, vec3((_2602 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _2969 = scene_rgb(param_20);\n            rgb = mix(rgb, _2969, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _3002 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _3007 = 0.5 * _3002;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _3025 = scene_rgb(param_21);\n            rgb = mix(rgb, _3025, vec3((1.0 - smoothstep(0.0, _3007, abs(((dot(_2513 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _3002, 1.0 + _3007, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _3041 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _3059 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _3063 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _3063;\n            vec2 param_23 = _2518;\n            vec2 param_24 = _2523;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _3059; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _3063 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2518;\n                vec2 param_29 = _2523;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _3115 = ((s / (2.0 + float(_3059))) * fa_fx_shad_a.w) * _3041;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _3119 = scene_rgb(param_30);\n            acc = vec4(_3119 * _3115, _3115);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2518;\n            vec2 param_33 = _2523;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _3155 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _3041;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _3159 = scene_rgb(param_37);\n            acc = vec4(_3159 * _3155, _3155) + (acc * (1.0 - _3155));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2518;\n            vec2 param_40 = _2523;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _3204 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2602)) * fa_fx_outl_a.w) * _3041;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _3208 = scene_rgb(param_45);\n            acc = vec4(_3208 * _3204, _3204) + (acc * (1.0 - _3204));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _3233 = acc;\n    vec4 _3237 = vec4(rgb * alpha, alpha) + (_3233 * (1.0 - alpha));\n    acc = _3237;\n    vec3 _3241;\n    if (_3237.w > 9.9999997473787516355514526367188e-06)\n    {\n        _3241 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _3241 = rgb;\n    }\n    return vec4(_3241, acc.w);\n}\n\nvec4 fa_fog_slice(vec4 g0, vec4 g1, int k, vec2 s)\n{\n    int _203 = int(g0.w);\n    vec2 _219 = clamp((s * g0.xy) - vec2(0.5), vec2(0.0), g0.xy - vec2(1.0));\n    ivec2 _224 = ivec2(_219);\n    ivec2 _235 = min((_224 + ivec2(1)), (ivec2(g0.xy) - ivec2(1)));\n    vec2 _240 = _219 - vec2(_224);\n    ivec2 _266 = ivec2((k - ((k / _203) * _203)) * int(g0.x), ((k / _203) * int(g0.y)) + int(g1.w));\n    vec4 _298 = vec4(_240.x);\n    return mix(mix(texelFetch(fa_fg_tex_shadow_smp, _266 + _224, 0), texelFetch(fa_fg_tex_shadow_smp, _266 + ivec2(_235.x, _224.y), 0), _298), mix(texelFetch(fa_fg_tex_shadow_smp, _266 + ivec2(_224.x, _235.y), 0), texelFetch(fa_fg_tex_shadow_smp, _266 + _235, 0), _298), vec4(_240.y));\n}\n\nvec4 fa_fog_read(vec4 g0, vec4 g1, vec2 s, float r)\n{\n    float _344 = clamp(r, 0.0, g1.y);\n    float _349;\n    if (_344 < g1.x)\n    {\n        _349 = _344 / g1.x;\n    }\n    else\n    {\n        _349 = 1.0 + (((g0.z - 1.0) * log(_344 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _374 = g0.z - 1.0;\n    int _376 = int(clamp(floor(_349), 0.0, _374));\n    float _380;\n    if (_376 == 0)\n    {\n        _380 = 0.0;\n    }\n    else\n    {\n        _380 = g1.x * exp((g1.z * float(_376 - 1)) / _374);\n    }\n    float _418 = clamp((_344 - _380) / max((g1.x * exp((g1.z * float(_376)) / _374)) - _380, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    vec4 lo = vec4(0.0);\n    if (_376 > 0)\n    {\n        vec4 param = g0;\n        vec4 param_1 = g1;\n        int param_2 = _376 - 1;\n        vec2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    vec4 param_4 = g0;\n    vec4 param_5 = g1;\n    int param_6 = _376;\n    vec2 param_7 = s;\n    vec4 _444 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _447 = _444.w;\n    float _451 = max(_447 - lo.w, 0.0);\n    float _455;\n    if (_451 > 9.9999997473787516355514526367188e-05)\n    {\n        float _459 = -_451;\n        _455 = (1.0 - exp(_459 * _418)) / (1.0 - exp(_459));\n    }\n    else\n    {\n        _455 = _418;\n    }\n    return vec4(mix(lo.xyz, _444.xyz, vec3(_455)), exp(-mix(lo.w, _447, _418)));\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _4188 = fa_fx_v > 0.5;\n    if (_4188)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _4200 = params.x > 31.5;\n    if (_4200)\n    {\n        mode -= 32.0;\n    }\n    float _4208 = mode;\n    bool _4210 = _4208 > 15.5;\n    if (_4210)\n    {\n        mode -= 16.0;\n    }\n    float _4218 = mode;\n    bool _4220 = _4218 > 7.5;\n    if (_4220)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_4210)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_4210)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _4278 = fa_fx_color();\n                vec4 _4280 = _4278 * color;\n                vec4 param_4 = _4280;\n                float param_5 = mode;\n                float _4287 = _4280.w;\n                frag_color = vec4(lit_color(param_4, param_5), _4287);\n                if (quad_fs_params[63].w > 0.5)\n                {\n                    float param_6 = _4287;\n                    float param_7 = mode;\n                    vec4 _4303 = frag_color;\n                    vec3 _4305 = _4303.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4305.x;\n                    frag_color.y = _4305.y;\n                    frag_color.z = _4305.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_4188)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4327 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4331 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4331 * _4327.xyz, color.w * _4327.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4363 = length(uv);\n                    float _4366 = fwidth(_4363);\n                    float _4367 = max(_4366, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4363) / _4367) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4363) / _4367) + 0.5, 0.0, 1.0) * clamp(((_4363 - params.y) / _4367) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4407 = clamp(1.0 - _4363, 0.0, 1.0);\n                            cov = (_4407 * _4407) * (3.0 - (2.0 * _4407));\n                        }\n                    }\n                    vec3 _4416;\n                    if (_4210)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4416 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4416 = color.xyz;\n                    }\n                    frag_color = vec4(_4416, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[61].w > 0.5)\n    {\n        vec3 e = quad_fs_params[61].xyz;\n        if (quad_fs_params[61].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[62].xy) + quad_fs_params[62].zw, fa_fx_ddx * quad_fs_params[62].xy, fa_fx_ddy * quad_fs_params[62].xy).xyz;\n            float param_12 = quad_fs_params[61].w - 2.0;\n            vec3 _4480 = fa_tex_fix(param_11, param_12);\n            e *= _4480;\n        }\n        vec4 _4484 = frag_color;\n        vec3 _4486 = _4484.xyz + e;\n        frag_color.x = _4486.x;\n        frag_color.y = _4486.y;\n        frag_color.z = _4486.z;\n    }\n    float param_13 = mode;\n    QuadInput _4496 = fa_quad_input(param_13);\n    vec4 _4898 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(fa_fx_p, _4496.color, _4496.world_pos, _4496.screen_uv, _4496.time, _4496.mode, _4496.custom, _4496.life);\n    QuadSurface param_15 = QuadSurface(_4898);\n    fragment(param_14, param_15);\n    _4898 = param_15.color;\n    frag_color = param_15.color;\n    if (_4188)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_4200)\n    {\n        vec4 _4521 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4526 = scene_rgb(param_17);\n        vec3 _4530 = mix(_4521.xyz, _4526, vec3(color2.w));\n        frag_color.x = _4530.x;\n        frag_color.y = _4530.y;\n        frag_color.z = _4530.z;\n    }\n    if (_4220)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4553 = quad_fs_params[53].w > 0.0;\n    bool _4561;\n    if (!_4553)\n    {\n        _4561 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4561 = _4553;\n    }\n    if (_4561)\n    {\n        vec3 _4575 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4581 = dot(_4575, quad_fs_params[55].xyz);\n        bool _4585 = quad_fs_params[55].w > 0.5;\n        float _4586;\n        if (_4585)\n        {\n            _4586 = _4581;\n        }\n        else\n        {\n            _4586 = length(_4575);\n        }\n        float _4598 = _4586 - quad_fs_params[54].x;\n        if (_4598 > 0.0)\n        {\n            float _4607 = quad_fs_params[53].w * _4598;\n            float tau = _4607 * _4607;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4623;\n                if (_4585)\n                {\n                    _4623 = world_xy.y - (quad_fs_params[55].y * _4581);\n                }\n                else\n                {\n                    _4623 = quad_fs_params[56].y;\n                }\n                float _4644 = mix(_4623, world_xy.y, clamp(quad_fs_params[54].x / _4586, 0.0, 1.0));\n                float _4648 = world_xy.y - _4644;\n                float _4653 = _4644 - quad_fs_params[54].z;\n                float _4658 = world_xy.y - quad_fs_params[54].z;\n                bool _4661 = _4653 <= 0.0;\n                bool _4662 = !_4661;\n                bool _4668;\n                if (_4662)\n                {\n                    _4668 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4668 = _4661;\n                }\n                float _4669;\n                if (_4668)\n                {\n                    _4669 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4669 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4653, 80.0));\n                }\n                bool _4696;\n                if (_4662)\n                {\n                    _4696 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4696 = _4661;\n                }\n                float _4697;\n                if (_4696)\n                {\n                    _4697 = quad_fs_params[54].y * _4653;\n                }\n                else\n                {\n                    _4697 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4653, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4722 = _4658 <= 0.0;\n                bool _4729;\n                if (!_4722)\n                {\n                    _4729 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4729 = _4722;\n                }\n                float _4730;\n                if (_4729)\n                {\n                    _4730 = quad_fs_params[54].y * _4658;\n                }\n                else\n                {\n                    _4730 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4658, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4757;\n                if (abs(_4648) < 0.001000000047497451305389404296875)\n                {\n                    _4757 = _4669;\n                }\n                else\n                {\n                    _4757 = (_4730 - _4697) / _4648;\n                }\n                tau += (_4598 * max(_4757, 0.0));\n            }\n            vec4 _4780 = frag_color;\n            vec3 _4788 = mix(_4780.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4788.x;\n            frag_color.y = _4788.y;\n            frag_color.z = _4788.z;\n        }\n    }\n    if (quad_fs_params[103].x > 0.0)\n    {\n        vec4 param_18 = quad_fs_params[103];\n        vec4 param_19 = quad_fs_params[104];\n        vec2 param_20 = (gl_FragCoord.xy - quad_fs_params[105].xy) * quad_fs_params[105].zw;\n        float param_21 = length(vec3(world_xy, world_z) - quad_fs_params[106].xyz);\n        vec4 _4835 = fa_fog_read(param_18, param_19, param_20, param_21);\n        vec3 _4840;\n        if (quad_fs_params[106].w < 0.5)\n        {\n            _4840 = _4835.xyz;\n        }\n        else\n        {\n            vec3 _4849;\n            if (quad_fs_params[106].w < 1.5)\n            {\n                _4849 = vec3(0.0);\n            }\n            else\n            {\n                _4849 = vec3(1.0 - _4835.w);\n            }\n            _4840 = _4849;\n        }\n        vec4 _4859 = frag_color;\n        vec3 _4865 = (_4859.xyz * _4835.w) + _4840;\n        frag_color.x = _4865.x;\n        frag_color.y = _4865.y;\n        frag_color.z = _4865.z;\n    }\n}\n\n",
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
            "inst_name": "_1053",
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
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_1130",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[107];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D tex_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _107 = fa_linear_to_srgb(param);\n        c = _107;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _116 = fa_srgb_to_linear(param_1);\n            c = _116;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _169 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _174 = _169.y;\n    return vec2(_169.x, mix(_174, 1.0 - _174, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _217 = base_mode < 0.5;\n    bool _228;\n    if (!_217)\n    {\n        _228 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _228 = _217;\n    }\n    float _229;\n    if (_228)\n    {\n        _229 = shape_half.x;\n    }\n    else\n    {\n        _229 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _229);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _132 = fa_srgb_to_linear(param);\n        c = _132;\n    }\n    return c;\n}\n\nvec3 fa_scene_rgb(vec3 c)\n{\n    vec3 param = c;\n    vec3 _138 = scene_rgb(param);\n    return _138;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec3 param = fa_material[0].xyz;\n    vec4 _250 = s.color;\n    vec3 _252 = _250.xyz * fa_scene_rgb(param);\n    s.color.x = _252.x;\n    s.color.y = _252.y;\n    s.color.z = _252.z;\n}\n\nvoid main()\n{\n    vec4 _271 = texture(tex_smp, uv);\n    vec3 param = _271.xyz;\n    float param_1 = xform.y;\n    vec3 _280 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_280, _271.w) * color;\n    float param_2 = 0.0;\n    vec4 _336 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_336);\n    fragment(param_3, param_4);\n    _336 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "inst_name": "_157",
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
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_243",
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
