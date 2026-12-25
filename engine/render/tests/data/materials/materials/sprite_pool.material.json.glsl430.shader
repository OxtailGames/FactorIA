{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "c8d60cb5233cd0487d56a253beca4d2ad84c424def6f0439648174dd2c607952",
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
      "vs": "#version 430\n\nuniform vec4 vs_params[8];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _174 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _174;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[103];\nuniform vec4 fa_material[8];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 8) uniform sampler2D fa_scene_tex_light_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1199 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1209 = _1199 + vec3(dot(_1199, _1199.yzx + vec3(33.3300018310546875)));\n    return fract((_1209.x + _1209.y) * _1209.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1293 = int(fa_fx_v + 0.5);\n    int t = _1293;\n    int param = _1293;\n    vec4 _1297 = fa_fx_texel(param);\n    vec4 h0 = _1297;\n    fa_fx_glyph = _1297.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1323 = t;\n        int _1324 = _1323 + int(h0.x - 0.5);\n        t = _1324;\n        int param_2 = _1324;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1332 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1337 = fa_fx_texel(param_4);\n    t += 3;\n    int _1344 = int(h0.x + 0.5);\n    fa_fx_mask = _1344;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1337.xy;\n    vec2 cell = gcell;\n    vec2 _1359;\n    if (fa_fx_glyph)\n    {\n        _1359 = gframe.xy;\n    }\n    else\n    {\n        _1359 = _1332.xy;\n    }\n    vec2 lo = _1359;\n    vec2 _1370;\n    if (fa_fx_glyph)\n    {\n        _1370 = gframe.zw;\n    }\n    else\n    {\n        _1370 = _1332.zw;\n    }\n    vec2 hi = _1370;\n    if (h0.y > 0.5)\n    {\n        vec2 _1386 = _1332.xy;\n        vec2 _1389 = _1332.zw;\n        vec2 _1393 = floor(((uv - _1386) / _1389) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1393;\n        vec2 _1400 = _1386 + (_1393 * _1389);\n        lo = _1400;\n        hi = _1400 + _1337.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1344 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1344 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1344 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1344 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1344 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1344 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1344 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1344 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1548 = (_1344 & 256) != 0;\n    if (_1548)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1344 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1572 = (_1344 & 1024) != 0;\n    if (_1572)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1584 = (_1344 & 2048) != 0;\n    if (_1584)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1596 = (_1344 & 4096) != 0;\n    if (_1596)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1344 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1344 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1344 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1344 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1675 = (_1344 & 131072) != 0;\n    if (_1675)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1344 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1704 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1584)\n        {\n            float _1718 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1723 = (lo + hi) * 0.5;\n            p = _1723 + ((p - _1723) * vec2(1.0 / _1718, _1718));\n        }\n        if (_1675)\n        {\n            float _1743;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1743 = 1.0 - _1704.y;\n            }\n            else\n            {\n                _1743 = _1704.y;\n            }\n            float _1753 = clamp(_1743, 0.0, 1.0);\n            vec2 _4662 = p;\n            _4662.x = _4662.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1753) * _1753) * fa_fx_upp.x);\n            p = _4662;\n        }\n        if (_1572)\n        {\n            vec2 _1787 = (p - lo) / fa_fx_upp;\n            float _1792 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1796 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_1787.y * _1792) + _1796), fa_fx_wave.y * sin((_1787.x * _1792) + _1796)) * fa_fx_upp);\n        }\n        if (_1548)\n        {\n            float _1841 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_1841, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_1841 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4671 = p;\n                _4671.x = _4671.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4671;\n            }\n        }\n        if (_1596)\n        {\n            vec2 _1890 = (p - lo) / fa_fx_upp;\n            vec2 _1896 = (hi - lo) / fa_fx_upp;\n            vec2 _1915 = lo + ((floor((floor(_1890 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1918 = _1890.x;\n            bool _1919 = _1918 >= 0.0;\n            bool _1925;\n            if (_1919)\n            {\n                _1925 = _1890.y >= 0.0;\n            }\n            else\n            {\n                _1925 = _1919;\n            }\n            bool _1933;\n            if (_1925)\n            {\n                _1933 = _1918 <= _1896.x;\n            }\n            else\n            {\n                _1933 = _1925;\n            }\n            bool _1941;\n            if (_1933)\n            {\n                _1941 = _1890.y <= _1896.y;\n            }\n            else\n            {\n                _1941 = _1933;\n            }\n            vec2 _1943;\n            if (_1941)\n            {\n                vec2 _1949 = fa_fx_upp * 0.5;\n                _1943 = clamp(_1915, lo + _1949, hi - _1949);\n            }\n            else\n            {\n                _1943 = _1915;\n            }\n            p = _1943;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _693 = fa_linear_to_srgb(param);\n        c = _693;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _701 = fa_srgb_to_linear(param_1);\n            c = _701;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1965 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _1965.x);\n    }\n    vec3 param = _1965.xyz;\n    float param_1 = xform.y;\n    vec3 _1979 = fa_tex_fix(param, param_1);\n    return vec4(_1979, _1965.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1991 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1997 = _1991.x;\n    bool _1999 = p.x >= (fa_fx_lo.x - _1997);\n    bool _2010;\n    if (_1999)\n    {\n        _2010 = p.y >= (fa_fx_lo.y - _1991.y);\n    }\n    else\n    {\n        _2010 = _1999;\n    }\n    bool _2021;\n    if (_2010)\n    {\n        _2021 = p.x <= (fa_fx_hi.x + _1997);\n    }\n    else\n    {\n        _2021 = _2010;\n    }\n    bool _2032;\n    if (_2021)\n    {\n        _2032 = p.y <= (fa_fx_hi.y + _1991.y);\n    }\n    else\n    {\n        _2032 = _2021;\n    }\n    return _2032;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _738 = fa_srgb_to_linear(param);\n        c = _738;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _2046;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _2052 = fa_linear_to_srgb(param);\n            _2046 = _2052;\n        }\n        else\n        {\n            _2046 = c;\n        }\n        vec3 res = c;\n        int _2065 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _2065; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2089 = fa_fx_texel(param_2);\n            vec3 param_3 = _2089.xyz;\n            vec3 _2104 = scene_rgb(param_3);\n            res = mix(res, _2104, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_2046, fa_fx_texel(param_1).xyz))) * _2089.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4687 = t;\n        _4687.w = 0.0;\n        t = _4687;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2174 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2178 = fa_fx_p - _2174;\n        vec2 param_2 = _2178;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2184 = fa_fx_p + _2174;\n        vec2 param_3 = _2184;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2178;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4689 = tr;\n            _4689.w = 0.0;\n            tr = _4689;\n        }\n        vec2 param_5 = _2184;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4691 = tb;\n            _4691.w = 0.0;\n            tb = _4691;\n        }\n        float _2213 = max(t.w, max(tr.w, tb.w));\n        vec3 _2234;\n        if (_2213 > 9.9999997473787516355514526367188e-06)\n        {\n            _2234 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2213);\n        }\n        else\n        {\n            _2234 = t.xyz;\n        }\n        t = vec4(_2234, _2213);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2257 = fa_fx_recolor(param_6);\n        vec4 _4702 = t;\n        _4702.x = _2257.x;\n        _4702.y = _2257.y;\n        _4702.z = _2257.z;\n        t = _4702;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _712 = texture(tex_smp, p);\n    vec3 param = _712.xyz;\n    float param_1 = xform.y;\n    vec3 _722 = fa_tex_fix(param, param_1);\n    return vec4(_722, _712.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2269;\n    if (fa_fx_v > 0.5)\n    {\n        _2269 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2269 = tex_color(param);\n    }\n    return _2269;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3090 = (world_xy * quad_fs_params[101].xy) + quad_fs_params[101].zw;\n    vec4 _3097 = textureLod(fx_gi_tex_light_smp, _3090, 0.0);\n    float _3100 = _3090.x;\n    bool _3101 = _3100 >= 0.0;\n    bool _3107;\n    if (_3101)\n    {\n        _3107 = _3090.y >= 0.0;\n    }\n    else\n    {\n        _3107 = _3101;\n    }\n    bool _3113;\n    if (_3107)\n    {\n        _3113 = _3100 <= 1.0;\n    }\n    else\n    {\n        _3113 = _3107;\n    }\n    bool _3119;\n    if (_3113)\n    {\n        _3119 = _3090.y <= 1.0;\n    }\n    else\n    {\n        _3119 = _3113;\n    }\n    bool _3126;\n    if (_3119)\n    {\n        _3126 = _3097.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3126 = _3119;\n    }\n    vec3 _3127;\n    if (_3126)\n    {\n        _3127 = (_3097.xyz / vec3(_3097.w)) * quad_fs_params[102].x;\n    }\n    else\n    {\n        _3127 = vec3(0.0);\n    }\n    return _3127;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _203 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_203.x * 255.0) + 0.5) * 256.0) + floor((_203.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _305 = floor(tt);\n    float _315 = _305 - (1024.0 * floor(_305 * 0.0009765625));\n    float _318 = _315 + 1.0;\n    float i1 = _318;\n    if (_318 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _315;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _305);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _355 = length(d);\n    float result = 1.0;\n    if (_355 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _366 = atan(d.y, d.x);\n        float a = _366;\n        float _369;\n        if (_366 < 0.0)\n        {\n            _369 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _369 = a;\n        }\n        a = _369;\n        float _379 = _369 * 162.9746551513671875;\n        float _388 = min((size * 10.0) / _355, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _414 = floor(_379 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _388));\n            float param = v;\n            float param_1 = _414 - (1024.0 * floor(_414 * 0.0009765625));\n            float _428 = shadow_texel(param, param_1) * radius;\n            if (_428 < _355)\n            {\n                sum += _428;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _460 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _355)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _478 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _484 = 1.0 - (0.800000011920928955078125 * abs(_478));\n                float param_2 = v;\n                float param_3 = _379 + (_478 * _460);\n                float param_4 = _355;\n                float param_5 = radius;\n                acc += (_484 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _484;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _227 = length(d);\n    if (_227 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _240 = atan(d.y, d.x);\n    float a = _240;\n    float _243;\n    if (_240 < 0.0)\n    {\n        _243 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _243 = a;\n    }\n    a = _243;\n    float _255 = _243 * 162.9746551513671875;\n    float _260 = min(floor(_255), 1023.0);\n    float _267 = _260 + 1.0;\n    float i1 = _267;\n    if (_267 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _260;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _227) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _227) + 0.5, 0.0, 1.0), _255 - _260);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _565 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _569 = _565.x + 0.5;\n    vec2 c = vec2(_569, 0.5 - _565.y);\n    bool _577 = _569 >= 0.0;\n    bool _583;\n    if (_577)\n    {\n        _583 = c.x <= 1.0;\n    }\n    else\n    {\n        _583 = _577;\n    }\n    bool _589;\n    if (_583)\n    {\n        _589 = c.y >= 0.0;\n    }\n    else\n    {\n        _589 = _583;\n    }\n    bool _595;\n    if (_589)\n    {\n        _595 = c.y <= 1.0;\n    }\n    else\n    {\n        _595 = _589;\n    }\n    vec2 _597 = c;\n    vec2 _602 = clamp(_597, vec2(0.001953125), vec2(0.998046875));\n    c = _602;\n    return vec3(cell.x + (_602.x * cell.w), cell.y + (_602.y * cell.z), float(_595));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 65].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 65];\n    vec4 param_1 = quad_fs_params[i * 1 + 81];\n    vec2 param_2 = d;\n    vec3 _3066 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _3066.xy, 0.0);\n    return cookie_value(param_3) * _3066.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3149 = quad_fs_params[0].y > 0.5;\n    if (_3149)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3185 = fa_tex_fix(param, param_1);\n        vec3 _3188 = (_3185 * 2.0) - vec3(1.0);\n        float _3195 = cos(params.y);\n        float _3197 = sin(params.y);\n        n = normalize(vec3((vec2(_3195, _3197) * _3188.x) + ((vec2(-_3197, _3195) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3188.y), max(_3188.z, 0.0500000007450580596923828125)));\n    }\n    bool _3230 = !_3149;\n    bool _3236;\n    if (_3230)\n    {\n        _3236 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3236 = _3230;\n    }\n    vec3 _3239;\n    if (_3236)\n    {\n        _3239 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3239 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3239;\n    if (quad_fs_params[102].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3264;\n    if (_3236)\n    {\n        _3264 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3264 = _3236;\n    }\n    if (_3264)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3390;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3301;\n        if (!_3236)\n        {\n            _3301 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3301 = _3236;\n        }\n        if (_3301)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3327 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3327) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3346 = vec3(_3327, quad_fs_params[i * 1 + 5].z);\n            l = _3346 / vec3(max(length(_3346), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3327;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3327;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3149)\n        {\n            _3390 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3390 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3390));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3649 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3653 = uv * _3649;\n    float _3659 = _3649.x;\n    float _3661 = _3649.y;\n    float _3663 = clamp(shape_rs.x, 0.0, min(_3659, _3661));\n    vec2 _3674 = (abs(_3653) - _3649) + vec2(_3663);\n    float d = (length(max(_3674, vec2(0.0))) + min(max(_3674.x, _3674.y), 0.0)) - _3663;\n    float ax = params.y;\n    bool _3695 = params.y > 15.0;\n    if (_3695)\n    {\n        ax -= 20.0;\n    }\n    float _3706;\n    if (ax <= (-1.5))\n    {\n        _3706 = (-2.0) - ax;\n    }\n    else\n    {\n        _3706 = 0.0;\n    }\n    if (_3706 > 0.0)\n    {\n        float _3720 = _3706 * 0.5;\n        d = abs(d + _3720) - _3720;\n    }\n    float _3728 = fwidth(d);\n    float _3729 = max(_3728, 9.9999997473787516355514526367188e-05);\n    float _3739 = clamp(0.5 - (d / max(shape_rs.y, _3729)), 0.0, 1.0);\n    float _3744;\n    if (shape_rs.y > _3729)\n    {\n        _3744 = (_3739 * _3739) * (3.0 - (2.0 * _3739));\n    }\n    else\n    {\n        _3744 = _3739;\n    }\n    vec4 c = color;\n    bool _3764 = (_3706 <= 0.0) && (ax > (-0.5));\n    if (_3764)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3778 = cos(ax);\n            float _3780 = sin(ax);\n            g = ((dot(_3653, vec2(_3778, _3780)) / max((abs(_3778) * _3659) + (abs(_3780) * _3661), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3695)\n        {\n            vec4 _3823 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3823;\n            vec3 param = _3823.xyz;\n            float param_1 = xform.y;\n            vec3 _3830 = fa_tex_fix(param, param_1);\n            vec4 _4767 = c;\n            _4767.x = _3830.x;\n            _4767.y = _3830.y;\n            _4767.z = _3830.z;\n            c = _4767;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3842 = scene_rgb(param_2);\n            vec4 _3867 = mix(vec4(color.xyz * color.w, color.w), vec4(_3842 * color2.w, color2.w), vec4(g));\n            float _3869 = _3867.w;\n            vec3 _3871;\n            if (_3869 > 9.9999997473787516355514526367188e-06)\n            {\n                _3871 = _3867.xyz / vec3(_3869);\n            }\n            else\n            {\n                _3871 = color.xyz;\n            }\n            c = vec4(_3871, _3869);\n        }\n    }\n    vec4 _4776 = c;\n    _4776.w = _4776.w * _3744;\n    c = _4776;\n    if (_3764 || (shape_rs.y > 0.0))\n    {\n        float _3916 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3925 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3925 + vec3(_3916 * 0.0039215688593685626983642578125);\n            vec3 _3931 = fa_srgb_to_linear(param_4);\n            vec4 _4779 = c;\n            _4779.x = _3931.x;\n            _4779.y = _3931.y;\n            _4779.z = _3931.z;\n            c = _4779;\n        }\n        else\n        {\n            vec4 _3941 = c;\n            vec3 _3944 = _3941.xyz + vec3(_3916 * 0.0039215688593685626983642578125);\n            vec4 _4786 = _3941;\n            _4786.x = _3944.x;\n            _4786.y = _3944.y;\n            _4786.z = _3944.z;\n            c = _4786;\n        }\n        vec4 _4791 = c;\n        _4791.w = clamp(_4791.w + ((_3916 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4791.w)), 0.0, 1.0);\n        c = _4791;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3427 = vec2(quad_fs_params[64].x, 0.0);\n    vec4 _3431 = textureGrad(tex_smp, fa_fx_p - _3427, fa_fx_ddx, fa_fx_ddy);\n    float _3432 = _3431.w;\n    vec4 _3444 = textureGrad(tex_smp, fa_fx_p + _3427, fa_fx_ddx, fa_fx_ddy);\n    float _3445 = _3444.w;\n    vec2 _3453 = vec2(0.0, quad_fs_params[64].y);\n    vec4 _3457 = textureGrad(tex_smp, fa_fx_p - _3453, fa_fx_ddx, fa_fx_ddy);\n    float _3458 = _3457.w;\n    vec4 _3470 = textureGrad(tex_smp, fa_fx_p + _3453, fa_fx_ddx, fa_fx_ddy);\n    float _3471 = _3470.w;\n    float _3486 = _3432 - _3445;\n    float _3489 = _3471 - _3458;\n    float _3499 = cos(params.y);\n    float _3501 = sin(params.y);\n    vec2 _3527 = ((vec2(_3499, _3501) * _3486) + ((vec2(-_3501, _3499) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3489)) / vec2(max(length(vec2(_3486, _3489)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3573 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3576 = length(_3573);\n            att = pow(clamp(1.0 - (_3576 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3573 / vec2(max(_3576, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3573;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3573;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3527, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[63].xyz) * (a0 * (1.0 - min(min(_3432, _3445), min(_3458, _3471))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _806 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _810 = _806.y;\n    return vec2(_806.x, mix(_810, 1.0 - _810, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _846 = base_mode < 0.5;\n    bool _857;\n    if (!_846)\n    {\n        _857 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _857 = _846;\n    }\n    float _858;\n    if (_857)\n    {\n        _858 = shape_half.x;\n    }\n    else\n    {\n        _858 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _858);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_scene_color(vec2 uv_1)\n{\n    if (quad_fs_params[97].x <= 0.0)\n    {\n        return vec4(0.0);\n    }\n    vec2 _771 = (uv_1 * quad_fs_params[97].xy) + quad_fs_params[97].zw;\n    float _773 = _771.y;\n    _771.y = mix(_773, 1.0 - _773, quad_fs_params[60].z);\n    return textureLod(fa_scene_tex_light_smp, clamp(_771, vec2(0.0), vec2(1.0)), 0.0);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec2 param = i.screen_uv + (vec2(fa_material[1].x + fa_material[3].x, 0.0) * quad_fs_params[60].xy);\n    s.color = vec4(mix(fa_scene_color(param).xyz, fa_material[4].xyz, vec3(fa_material[4].w)), 1.0);\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _957 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _962;\n    if (fa_fx_glyph)\n    {\n        _962 = _957.x;\n    }\n    else\n    {\n        _962 = _957.w;\n    }\n    bool _975 = p.x >= lo.x;\n    bool _983;\n    if (_975)\n    {\n        _983 = p.y >= lo.y;\n    }\n    else\n    {\n        _983 = _975;\n    }\n    bool _991;\n    if (_983)\n    {\n        _991 = p.x <= hi.x;\n    }\n    else\n    {\n        _991 = _983;\n    }\n    bool _999;\n    if (_991)\n    {\n        _999 = p.y <= hi.y;\n    }\n    else\n    {\n        _999 = _991;\n    }\n    return _999 ? _962 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1223 = floor(p);\n    vec2 _1226 = fract(p);\n    vec2 _1235 = (_1226 * _1226) * (vec2(3.0) - (_1226 * 2.0));\n    vec2 param = _1223;\n    vec2 param_1 = _1223 + vec2(1.0, 0.0);\n    float _1246 = _1235.x;\n    vec2 param_2 = _1223 + vec2(0.0, 1.0);\n    vec2 param_3 = _1223 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1246), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1246), _1235.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _1008 = float((i % 3) - 1);\n    vec2 d = vec2(_1008, float((i / 3) - 1));\n    bool _1016 = _1008 != 0.0;\n    bool _1022;\n    if (_1016)\n    {\n        _1022 = d.y != 0.0;\n    }\n    else\n    {\n        _1022 = _1016;\n    }\n    if (_1022 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _1052;\n    float _1103;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _1052 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _1052 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _1052;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1052) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1101 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1103 = min(m, _1101);\n            }\n            else\n            {\n                _1103 = max(m, _1101);\n            }\n            m = _1103;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1124 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1140 = (radius * float(k)) / _1124;\n        float _1147 = 1.0 - (float(k - 1) / _1124);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1140) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1147 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1124 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2293 = fa_fx_p - fa_fx_lo;\n    vec2 _2298 = _2293 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2302 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2303 = fa_fx_lo - _2302;\n    vec2 _2308 = fa_fx_hi + _2302;\n    bool _2314 = fa_fx_p.x >= _2303.x;\n    bool _2322;\n    if (_2314)\n    {\n        _2322 = fa_fx_p.y >= _2303.y;\n    }\n    else\n    {\n        _2322 = _2314;\n    }\n    bool _2330;\n    if (_2322)\n    {\n        _2330 = fa_fx_p.x <= _2308.x;\n    }\n    else\n    {\n        _2330 = _2322;\n    }\n    bool _2338;\n    if (_2330)\n    {\n        _2338 = fa_fx_p.y <= _2308.y;\n    }\n    else\n    {\n        _2338 = _2330;\n    }\n    bool inside = _2338;\n    bool _2340 = !_2338;\n    bool _2346;\n    if (_2340)\n    {\n        _2346 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2346 = _2340;\n    }\n    if (_2346)\n    {\n        vec2 _2353 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2353;\n        bool _2358 = fa_fx_in(param);\n        bool _2367;\n        if (!_2358)\n        {\n            vec2 param_1 = fa_fx_p + _2353;\n            _2367 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2367 = _2358;\n        }\n        inside = _2367;\n    }\n    float _2370;\n    if (inside)\n    {\n        _2370 = c.w;\n    }\n    else\n    {\n        _2370 = 0.0;\n    }\n    float alpha = _2370;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2303;\n    vec2 param_4 = _2308;\n    float _2387 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2293) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2430 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2437 = smoothstep(_2430, _2430 + 0.0199999995529651641845703125, n);\n        float _2441 = _2430 + fa_fx_dis_b.x;\n        alpha *= _2437;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2461 = scene_rgb(param_6);\n        rgb = mix(rgb, _2461, vec3(((1.0 - smoothstep(_2441, _2441 + 0.0199999995529651641845703125, n)) * _2437) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2500 = ((dot(_2298 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2511 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2517 = smoothstep(_2511, _2511 + 0.0199999995529651641845703125, _2500);\n        float _2521 = _2511 + fa_fx_burn_c.x;\n        alpha *= _2517;\n        vec3 _2561 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2565 = scene_rgb(param_7);\n        vec3 _2568 = mix(_2561, _2565, vec3((((1.0 - smoothstep(_2521, _2521 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2500)) * _2517) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2568;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2573 = scene_rgb(param_8);\n        rgb = mix(_2568, _2573, vec3(((1.0 - smoothstep(_2521, _2521 + 0.0199999995529651641845703125, _2500)) * _2517) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2594 = cos(fa_fx_grad_b.w);\n            float _2597 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2298 - vec2(0.5), vec2(_2594, _2597)) / ((abs(_2594) + abs(_2597)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2625 = scene_rgb(param_9);\n            rgb = mix(rgb, _2625, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2660 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2676 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2676 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2660))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2660), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2303;\n            vec2 param_14 = _2308;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2735 = scene_rgb(param_19);\n            rgb = mix(rgb, _2735, vec3((_2387 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _2754 = scene_rgb(param_20);\n            rgb = mix(rgb, _2754, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2787 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _2792 = 0.5 * _2787;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _2810 = scene_rgb(param_21);\n            rgb = mix(rgb, _2810, vec3((1.0 - smoothstep(0.0, _2792, abs(((dot(_2298 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2787, 1.0 + _2792, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _2826 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2844 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _2848 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _2848;\n            vec2 param_23 = _2303;\n            vec2 param_24 = _2308;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2844; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _2848 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2303;\n                vec2 param_29 = _2308;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2900 = ((s / (2.0 + float(_2844))) * fa_fx_shad_a.w) * _2826;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _2904 = scene_rgb(param_30);\n            acc = vec4(_2904 * _2900, _2900);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2303;\n            vec2 param_33 = _2308;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _2940 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2826;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _2944 = scene_rgb(param_37);\n            acc = vec4(_2944 * _2940, _2940) + (acc * (1.0 - _2940));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2303;\n            vec2 param_40 = _2308;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _2989 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2387)) * fa_fx_outl_a.w) * _2826;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _2993 = scene_rgb(param_45);\n            acc = vec4(_2993 * _2989, _2989) + (acc * (1.0 - _2989));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _3018 = acc;\n    vec4 _3022 = vec4(rgb * alpha, alpha) + (_3018 * (1.0 - alpha));\n    acc = _3022;\n    vec3 _3026;\n    if (_3022.w > 9.9999997473787516355514526367188e-06)\n    {\n        _3026 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _3026 = rgb;\n    }\n    return vec4(_3026, acc.w);\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3970 = fa_fx_v > 0.5;\n    if (_3970)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3982 = params.x > 31.5;\n    if (_3982)\n    {\n        mode -= 32.0;\n    }\n    float _3990 = mode;\n    bool _3992 = _3990 > 15.5;\n    if (_3992)\n    {\n        mode -= 16.0;\n    }\n    float _4000 = mode;\n    bool _4002 = _4000 > 7.5;\n    if (_4002)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3992)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3992)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _4060 = fa_fx_color();\n                vec4 _4062 = _4060 * color;\n                vec4 param_4 = _4062;\n                float param_5 = mode;\n                float _4069 = _4062.w;\n                frag_color = vec4(lit_color(param_4, param_5), _4069);\n                if (quad_fs_params[63].w > 0.5)\n                {\n                    float param_6 = _4069;\n                    float param_7 = mode;\n                    vec4 _4085 = frag_color;\n                    vec3 _4087 = _4085.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4087.x;\n                    frag_color.y = _4087.y;\n                    frag_color.z = _4087.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_3970)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4109 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4113 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4113 * _4109.xyz, color.w * _4109.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4145 = length(uv);\n                    float _4148 = fwidth(_4145);\n                    float _4149 = max(_4148, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4145) / _4149) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4145) / _4149) + 0.5, 0.0, 1.0) * clamp(((_4145 - params.y) / _4149) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4189 = clamp(1.0 - _4145, 0.0, 1.0);\n                            cov = (_4189 * _4189) * (3.0 - (2.0 * _4189));\n                        }\n                    }\n                    vec3 _4198;\n                    if (_3992)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4198 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4198 = color.xyz;\n                    }\n                    frag_color = vec4(_4198, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[61].w > 0.5)\n    {\n        vec3 e = quad_fs_params[61].xyz;\n        if (quad_fs_params[61].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[62].xy) + quad_fs_params[62].zw, fa_fx_ddx * quad_fs_params[62].xy, fa_fx_ddy * quad_fs_params[62].xy).xyz;\n            float param_12 = quad_fs_params[61].w - 2.0;\n            vec3 _4262 = fa_tex_fix(param_11, param_12);\n            e *= _4262;\n        }\n        vec4 _4266 = frag_color;\n        vec3 _4268 = _4266.xyz + e;\n        frag_color.x = _4268.x;\n        frag_color.y = _4268.y;\n        frag_color.z = _4268.z;\n    }\n    float param_13 = mode;\n    QuadInput _4278 = fa_quad_input(param_13);\n    vec4 _4601 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(fa_fx_p, _4278.color, _4278.world_pos, _4278.screen_uv, _4278.time, _4278.mode, _4278.custom, _4278.life);\n    QuadSurface param_15 = QuadSurface(_4601);\n    fragment(param_14, param_15);\n    _4601 = param_15.color;\n    frag_color = param_15.color;\n    if (_3970)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3982)\n    {\n        vec4 _4303 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4308 = scene_rgb(param_17);\n        vec3 _4312 = mix(_4303.xyz, _4308, vec3(color2.w));\n        frag_color.x = _4312.x;\n        frag_color.y = _4312.y;\n        frag_color.z = _4312.z;\n    }\n    if (_4002)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4335 = quad_fs_params[53].w > 0.0;\n    bool _4343;\n    if (!_4335)\n    {\n        _4343 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4343 = _4335;\n    }\n    if (_4343)\n    {\n        vec3 _4356 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4362 = dot(_4356, quad_fs_params[55].xyz);\n        bool _4366 = quad_fs_params[55].w > 0.5;\n        float _4367;\n        if (_4366)\n        {\n            _4367 = _4362;\n        }\n        else\n        {\n            _4367 = length(_4356);\n        }\n        float _4379 = _4367 - quad_fs_params[54].x;\n        if (_4379 > 0.0)\n        {\n            float _4388 = quad_fs_params[53].w * _4379;\n            float tau = _4388 * _4388;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4404;\n                if (_4366)\n                {\n                    _4404 = world_xy.y - (quad_fs_params[55].y * _4362);\n                }\n                else\n                {\n                    _4404 = quad_fs_params[56].y;\n                }\n                float _4425 = mix(_4404, world_xy.y, clamp(quad_fs_params[54].x / _4367, 0.0, 1.0));\n                float _4429 = world_xy.y - _4425;\n                float _4434 = _4425 - quad_fs_params[54].z;\n                float _4439 = world_xy.y - quad_fs_params[54].z;\n                bool _4442 = _4434 <= 0.0;\n                bool _4443 = !_4442;\n                bool _4449;\n                if (_4443)\n                {\n                    _4449 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4449 = _4442;\n                }\n                float _4450;\n                if (_4449)\n                {\n                    _4450 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4450 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4434, 80.0));\n                }\n                bool _4477;\n                if (_4443)\n                {\n                    _4477 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4477 = _4442;\n                }\n                float _4478;\n                if (_4477)\n                {\n                    _4478 = quad_fs_params[54].y * _4434;\n                }\n                else\n                {\n                    _4478 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4434, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4503 = _4439 <= 0.0;\n                bool _4510;\n                if (!_4503)\n                {\n                    _4510 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4510 = _4503;\n                }\n                float _4511;\n                if (_4510)\n                {\n                    _4511 = quad_fs_params[54].y * _4439;\n                }\n                else\n                {\n                    _4511 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4439, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4538;\n                if (abs(_4429) < 0.001000000047497451305389404296875)\n                {\n                    _4538 = _4450;\n                }\n                else\n                {\n                    _4538 = (_4511 - _4478) / _4429;\n                }\n                tau += (_4379 * max(_4538, 0.0));\n            }\n            vec4 _4561 = frag_color;\n            vec3 _4569 = mix(_4561.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4569.x;\n            frag_color.y = _4569.y;\n            frag_color.z = _4569.z;\n        }\n    }\n}\n\n",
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
            "size": 128,
            "struct_name": "fa_material",
            "inst_name": "_873",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[103];\nuniform vec4 fa_material[8];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D fa_scene_tex_light_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _106 = fa_linear_to_srgb(param);\n        c = _106;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _115 = fa_srgb_to_linear(param_1);\n            c = _115;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _195 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _199 = _195.y;\n    return vec2(_195.x, mix(_199, 1.0 - _199, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _239 = base_mode < 0.5;\n    bool _250;\n    if (!_239)\n    {\n        _250 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _250 = _239;\n    }\n    float _251;\n    if (_250)\n    {\n        _251 = shape_half.x;\n    }\n    else\n    {\n        _251 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _251);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_scene_color(vec2 uv_1)\n{\n    if (quad_fs_params[97].x <= 0.0)\n    {\n        return vec4(0.0);\n    }\n    vec2 _152 = (uv_1 * quad_fs_params[97].xy) + quad_fs_params[97].zw;\n    float _155 = _152.y;\n    _152.y = mix(_155, 1.0 - _155, quad_fs_params[60].z);\n    return textureLod(fa_scene_tex_light_smp, clamp(_152, vec2(0.0), vec2(1.0)), 0.0);\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec2 param = i.screen_uv + (vec2(fa_material[1].x + fa_material[3].x, 0.0) * quad_fs_params[60].xy);\n    s.color = vec4(mix(fa_scene_color(param).xyz, fa_material[4].xyz, vec3(fa_material[4].w)), 1.0);\n}\n\nvoid main()\n{\n    vec4 _334 = texture(tex_smp, uv);\n    vec3 param = _334.xyz;\n    float param_1 = xform.y;\n    vec3 _345 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_345, _334.w) * color;\n    float param_2 = 0.0;\n    vec4 _399 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_399);\n    fragment(param_3, param_4);\n    _399 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "size": 128,
            "struct_name": "fa_material",
            "inst_name": "_267",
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
