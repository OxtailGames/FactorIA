{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "7c25637663261de49f6c7be2073caa7aa3ae76391f68175a44a2b78cdab8a4f2",
  "slang": "glsl430",
  "params": [],
  "textures": [
    "mask"
  ],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nuniform vec4 vs_params[8];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _177 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _182 = _177;\n        _182.x = _82.x;\n        _182.y = _82.y;\n        _182.z = _82.z;\n        _177 = _182;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _177;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[103];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\nlayout(binding = 8) uniform sampler2D mask_mask_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1112 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1122 = _1112 + vec3(dot(_1112, _1112.yzx + vec3(33.3300018310546875)));\n    return fract((_1122.x + _1122.y) * _1122.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1207 = int(fa_fx_v + 0.5);\n    int t = _1207;\n    int param = _1207;\n    vec4 _1211 = fa_fx_texel(param);\n    vec4 h0 = _1211;\n    fa_fx_glyph = _1211.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1238 = t;\n        int _1239 = _1238 + int(h0.x - 0.5);\n        t = _1239;\n        int param_2 = _1239;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1247 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1252 = fa_fx_texel(param_4);\n    t += 3;\n    int _1259 = int(h0.x + 0.5);\n    fa_fx_mask = _1259;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1252.xy;\n    vec2 cell = gcell;\n    vec2 _1274;\n    if (fa_fx_glyph)\n    {\n        _1274 = gframe.xy;\n    }\n    else\n    {\n        _1274 = _1247.xy;\n    }\n    vec2 lo = _1274;\n    vec2 _1285;\n    if (fa_fx_glyph)\n    {\n        _1285 = gframe.zw;\n    }\n    else\n    {\n        _1285 = _1247.zw;\n    }\n    vec2 hi = _1285;\n    if (h0.y > 0.5)\n    {\n        vec2 _1301 = _1247.xy;\n        vec2 _1304 = _1247.zw;\n        vec2 _1308 = floor(((uv - _1301) / _1304) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1308;\n        vec2 _1315 = _1301 + (_1308 * _1304);\n        lo = _1315;\n        hi = _1315 + _1252.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1259 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1259 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1259 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1259 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1259 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1259 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1259 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1259 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1463 = (_1259 & 256) != 0;\n    if (_1463)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1259 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1487 = (_1259 & 1024) != 0;\n    if (_1487)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1499 = (_1259 & 2048) != 0;\n    if (_1499)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1511 = (_1259 & 4096) != 0;\n    if (_1511)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1259 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1259 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1259 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1259 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1590 = (_1259 & 131072) != 0;\n    if (_1590)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1259 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1619 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1499)\n        {\n            float _1633 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1638 = (lo + hi) * 0.5;\n            p = _1638 + ((p - _1638) * vec2(1.0 / _1633, _1633));\n        }\n        if (_1590)\n        {\n            float _1658;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1658 = 1.0 - _1619.y;\n            }\n            else\n            {\n                _1658 = _1619.y;\n            }\n            float _1668 = clamp(_1658, 0.0, 1.0);\n            vec2 _4577 = p;\n            _4577.x = _4577.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1668) * _1668) * fa_fx_upp.x);\n            p = _4577;\n        }\n        if (_1487)\n        {\n            vec2 _1702 = (p - lo) / fa_fx_upp;\n            float _1707 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1711 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_1702.y * _1707) + _1711), fa_fx_wave.y * sin((_1702.x * _1707) + _1711)) * fa_fx_upp);\n        }\n        if (_1463)\n        {\n            float _1756 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_1756, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_1756 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4586 = p;\n                _4586.x = _4586.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4586;\n            }\n        }\n        if (_1511)\n        {\n            vec2 _1805 = (p - lo) / fa_fx_upp;\n            vec2 _1811 = (hi - lo) / fa_fx_upp;\n            vec2 _1830 = lo + ((floor((floor(_1805 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1833 = _1805.x;\n            bool _1834 = _1833 >= 0.0;\n            bool _1840;\n            if (_1834)\n            {\n                _1840 = _1805.y >= 0.0;\n            }\n            else\n            {\n                _1840 = _1834;\n            }\n            bool _1848;\n            if (_1840)\n            {\n                _1848 = _1833 <= _1811.x;\n            }\n            else\n            {\n                _1848 = _1840;\n            }\n            bool _1856;\n            if (_1848)\n            {\n                _1856 = _1805.y <= _1811.y;\n            }\n            else\n            {\n                _1856 = _1848;\n            }\n            vec2 _1858;\n            if (_1856)\n            {\n                vec2 _1864 = fa_fx_upp * 0.5;\n                _1858 = clamp(_1830, lo + _1864, hi - _1864);\n            }\n            else\n            {\n                _1858 = _1830;\n            }\n            p = _1858;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _690 = fa_linear_to_srgb(param);\n        c = _690;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _698 = fa_srgb_to_linear(param_1);\n            c = _698;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1880 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _1880.x);\n    }\n    vec3 param = _1880.xyz;\n    float param_1 = xform.y;\n    vec3 _1894 = fa_tex_fix(param, param_1);\n    return vec4(_1894, _1880.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1906 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1912 = _1906.x;\n    bool _1914 = p.x >= (fa_fx_lo.x - _1912);\n    bool _1925;\n    if (_1914)\n    {\n        _1925 = p.y >= (fa_fx_lo.y - _1906.y);\n    }\n    else\n    {\n        _1925 = _1914;\n    }\n    bool _1936;\n    if (_1925)\n    {\n        _1936 = p.x <= (fa_fx_hi.x + _1912);\n    }\n    else\n    {\n        _1936 = _1925;\n    }\n    bool _1947;\n    if (_1936)\n    {\n        _1947 = p.y <= (fa_fx_hi.y + _1906.y);\n    }\n    else\n    {\n        _1947 = _1936;\n    }\n    return _1947;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _735 = fa_srgb_to_linear(param);\n        c = _735;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _1961;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _1967 = fa_linear_to_srgb(param);\n            _1961 = _1967;\n        }\n        else\n        {\n            _1961 = c;\n        }\n        vec3 res = c;\n        int _1980 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _1980; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2004 = fa_fx_texel(param_2);\n            vec3 param_3 = _2004.xyz;\n            vec3 _2019 = scene_rgb(param_3);\n            res = mix(res, _2019, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1961, fa_fx_texel(param_1).xyz))) * _2004.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4602 = t;\n        _4602.w = 0.0;\n        t = _4602;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2089 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2093 = fa_fx_p - _2089;\n        vec2 param_2 = _2093;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2099 = fa_fx_p + _2089;\n        vec2 param_3 = _2099;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2093;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4604 = tr;\n            _4604.w = 0.0;\n            tr = _4604;\n        }\n        vec2 param_5 = _2099;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4606 = tb;\n            _4606.w = 0.0;\n            tb = _4606;\n        }\n        float _2128 = max(t.w, max(tr.w, tb.w));\n        vec3 _2149;\n        if (_2128 > 9.9999997473787516355514526367188e-06)\n        {\n            _2149 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2128);\n        }\n        else\n        {\n            _2149 = t.xyz;\n        }\n        t = vec4(_2149, _2128);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2172 = fa_fx_recolor(param_6);\n        vec4 _4617 = t;\n        _4617.x = _2172.x;\n        _4617.y = _2172.y;\n        _4617.z = _2172.z;\n        t = _4617;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _709 = texture(tex_smp, p);\n    vec3 param = _709.xyz;\n    float param_1 = xform.y;\n    vec3 _719 = fa_tex_fix(param, param_1);\n    return vec4(_719, _709.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2184;\n    if (fa_fx_v > 0.5)\n    {\n        _2184 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2184 = tex_color(param);\n    }\n    return _2184;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3007 = (world_xy * quad_fs_params[101].xy) + quad_fs_params[101].zw;\n    vec4 _3014 = textureLod(fx_gi_tex_light_smp, _3007, 0.0);\n    float _3017 = _3007.x;\n    bool _3018 = _3017 >= 0.0;\n    bool _3024;\n    if (_3018)\n    {\n        _3024 = _3007.y >= 0.0;\n    }\n    else\n    {\n        _3024 = _3018;\n    }\n    bool _3030;\n    if (_3024)\n    {\n        _3030 = _3017 <= 1.0;\n    }\n    else\n    {\n        _3030 = _3024;\n    }\n    bool _3036;\n    if (_3030)\n    {\n        _3036 = _3007.y <= 1.0;\n    }\n    else\n    {\n        _3036 = _3030;\n    }\n    bool _3043;\n    if (_3036)\n    {\n        _3043 = _3014.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3043 = _3036;\n    }\n    vec3 _3044;\n    if (_3043)\n    {\n        _3044 = (_3014.xyz / vec3(_3014.w)) * quad_fs_params[102].x;\n    }\n    else\n    {\n        _3044 = vec3(0.0);\n    }\n    return _3044;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _200 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_200.x * 255.0) + 0.5) * 256.0) + floor((_200.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _302 = floor(tt);\n    float _312 = _302 - (1024.0 * floor(_302 * 0.0009765625));\n    float _315 = _312 + 1.0;\n    float i1 = _315;\n    if (_315 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _312;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _302);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _352 = length(d);\n    float result = 1.0;\n    if (_352 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _363 = atan(d.y, d.x);\n        float a = _363;\n        float _366;\n        if (_363 < 0.0)\n        {\n            _366 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _366 = a;\n        }\n        a = _366;\n        float _376 = _366 * 162.9746551513671875;\n        float _385 = min((size * 10.0) / _352, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _411 = floor(_376 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _385));\n            float param = v;\n            float param_1 = _411 - (1024.0 * floor(_411 * 0.0009765625));\n            float _425 = shadow_texel(param, param_1) * radius;\n            if (_425 < _352)\n            {\n                sum += _425;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _457 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _352)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _475 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _481 = 1.0 - (0.800000011920928955078125 * abs(_475));\n                float param_2 = v;\n                float param_3 = _376 + (_475 * _457);\n                float param_4 = _352;\n                float param_5 = radius;\n                acc += (_481 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _481;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _224 = length(d);\n    if (_224 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _237 = atan(d.y, d.x);\n    float a = _237;\n    float _240;\n    if (_237 < 0.0)\n    {\n        _240 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _240 = a;\n    }\n    a = _240;\n    float _252 = _240 * 162.9746551513671875;\n    float _257 = min(floor(_252), 1023.0);\n    float _264 = _257 + 1.0;\n    float i1 = _264;\n    if (_264 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _257;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _224) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _224) + 0.5, 0.0, 1.0), _252 - _257);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _562 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _566 = _562.x + 0.5;\n    vec2 c = vec2(_566, 0.5 - _562.y);\n    bool _574 = _566 >= 0.0;\n    bool _580;\n    if (_574)\n    {\n        _580 = c.x <= 1.0;\n    }\n    else\n    {\n        _580 = _574;\n    }\n    bool _586;\n    if (_580)\n    {\n        _586 = c.y >= 0.0;\n    }\n    else\n    {\n        _586 = _580;\n    }\n    bool _592;\n    if (_586)\n    {\n        _592 = c.y <= 1.0;\n    }\n    else\n    {\n        _592 = _586;\n    }\n    vec2 _594 = c;\n    vec2 _599 = clamp(_594, vec2(0.001953125), vec2(0.998046875));\n    c = _599;\n    return vec3(cell.x + (_599.x * cell.w), cell.y + (_599.y * cell.z), float(_592));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 65].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 65];\n    vec4 param_1 = quad_fs_params[i * 1 + 81];\n    vec2 param_2 = d;\n    vec3 _2981 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _2981.xy, 0.0);\n    return cookie_value(param_3) * _2981.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3066 = quad_fs_params[0].y > 0.5;\n    if (_3066)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3102 = fa_tex_fix(param, param_1);\n        vec3 _3105 = (_3102 * 2.0) - vec3(1.0);\n        float _3112 = cos(params.y);\n        float _3114 = sin(params.y);\n        n = normalize(vec3((vec2(_3112, _3114) * _3105.x) + ((vec2(-_3114, _3112) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3105.y), max(_3105.z, 0.0500000007450580596923828125)));\n    }\n    bool _3147 = !_3066;\n    bool _3153;\n    if (_3147)\n    {\n        _3153 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3153 = _3147;\n    }\n    vec3 _3156;\n    if (_3153)\n    {\n        _3156 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3156 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3156;\n    if (quad_fs_params[102].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3181;\n    if (_3153)\n    {\n        _3181 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3181 = _3153;\n    }\n    if (_3181)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3307;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3218;\n        if (!_3153)\n        {\n            _3218 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3218 = _3153;\n        }\n        if (_3218)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3244 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3244) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3263 = vec3(_3244, quad_fs_params[i * 1 + 5].z);\n            l = _3263 / vec3(max(length(_3263), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3244;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3244;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3066)\n        {\n            _3307 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3307 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3307));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3566 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3570 = uv * _3566;\n    float _3576 = _3566.x;\n    float _3578 = _3566.y;\n    float _3580 = clamp(shape_rs.x, 0.0, min(_3576, _3578));\n    vec2 _3591 = (abs(_3570) - _3566) + vec2(_3580);\n    float d = (length(max(_3591, vec2(0.0))) + min(max(_3591.x, _3591.y), 0.0)) - _3580;\n    float ax = params.y;\n    bool _3612 = params.y > 15.0;\n    if (_3612)\n    {\n        ax -= 20.0;\n    }\n    float _3623;\n    if (ax <= (-1.5))\n    {\n        _3623 = (-2.0) - ax;\n    }\n    else\n    {\n        _3623 = 0.0;\n    }\n    if (_3623 > 0.0)\n    {\n        float _3637 = _3623 * 0.5;\n        d = abs(d + _3637) - _3637;\n    }\n    float _3645 = fwidth(d);\n    float _3646 = max(_3645, 9.9999997473787516355514526367188e-05);\n    float _3656 = clamp(0.5 - (d / max(shape_rs.y, _3646)), 0.0, 1.0);\n    float _3661;\n    if (shape_rs.y > _3646)\n    {\n        _3661 = (_3656 * _3656) * (3.0 - (2.0 * _3656));\n    }\n    else\n    {\n        _3661 = _3656;\n    }\n    vec4 c = color;\n    bool _3681 = (_3623 <= 0.0) && (ax > (-0.5));\n    if (_3681)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3695 = cos(ax);\n            float _3697 = sin(ax);\n            g = ((dot(_3570, vec2(_3695, _3697)) / max((abs(_3695) * _3576) + (abs(_3697) * _3578), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3612)\n        {\n            vec4 _3740 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3740;\n            vec3 param = _3740.xyz;\n            float param_1 = xform.y;\n            vec3 _3747 = fa_tex_fix(param, param_1);\n            vec4 _4682 = c;\n            _4682.x = _3747.x;\n            _4682.y = _3747.y;\n            _4682.z = _3747.z;\n            c = _4682;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3759 = scene_rgb(param_2);\n            vec4 _3784 = mix(vec4(color.xyz * color.w, color.w), vec4(_3759 * color2.w, color2.w), vec4(g));\n            float _3786 = _3784.w;\n            vec3 _3788;\n            if (_3786 > 9.9999997473787516355514526367188e-06)\n            {\n                _3788 = _3784.xyz / vec3(_3786);\n            }\n            else\n            {\n                _3788 = color.xyz;\n            }\n            c = vec4(_3788, _3786);\n        }\n    }\n    vec4 _4691 = c;\n    _4691.w = _4691.w * _3661;\n    c = _4691;\n    if (_3681 || (shape_rs.y > 0.0))\n    {\n        float _3833 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3842 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3842 + vec3(_3833 * 0.0039215688593685626983642578125);\n            vec3 _3848 = fa_srgb_to_linear(param_4);\n            vec4 _4694 = c;\n            _4694.x = _3848.x;\n            _4694.y = _3848.y;\n            _4694.z = _3848.z;\n            c = _4694;\n        }\n        else\n        {\n            vec4 _3858 = c;\n            vec3 _3861 = _3858.xyz + vec3(_3833 * 0.0039215688593685626983642578125);\n            vec4 _4701 = _3858;\n            _4701.x = _3861.x;\n            _4701.y = _3861.y;\n            _4701.z = _3861.z;\n            c = _4701;\n        }\n        vec4 _4706 = c;\n        _4706.w = clamp(_4706.w + ((_3833 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4706.w)), 0.0, 1.0);\n        c = _4706;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3344 = vec2(quad_fs_params[64].x, 0.0);\n    vec4 _3348 = textureGrad(tex_smp, fa_fx_p - _3344, fa_fx_ddx, fa_fx_ddy);\n    float _3349 = _3348.w;\n    vec4 _3361 = textureGrad(tex_smp, fa_fx_p + _3344, fa_fx_ddx, fa_fx_ddy);\n    float _3362 = _3361.w;\n    vec2 _3370 = vec2(0.0, quad_fs_params[64].y);\n    vec4 _3374 = textureGrad(tex_smp, fa_fx_p - _3370, fa_fx_ddx, fa_fx_ddy);\n    float _3375 = _3374.w;\n    vec4 _3387 = textureGrad(tex_smp, fa_fx_p + _3370, fa_fx_ddx, fa_fx_ddy);\n    float _3388 = _3387.w;\n    float _3403 = _3349 - _3362;\n    float _3406 = _3388 - _3375;\n    float _3416 = cos(params.y);\n    float _3418 = sin(params.y);\n    vec2 _3444 = ((vec2(_3416, _3418) * _3403) + ((vec2(-_3418, _3416) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3406)) / vec2(max(length(vec2(_3403, _3406)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3490 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3493 = length(_3490);\n            att = pow(clamp(1.0 - (_3493 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3490 / vec2(max(_3493, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3490;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3490;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3444, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[63].xyz) * (a0 * (1.0 - min(min(_3349, _3362), min(_3375, _3388))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _764 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _768 = _764.y;\n    return vec2(_764.x, mix(_768, 1.0 - _768, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _805 = base_mode < 0.5;\n    bool _816;\n    if (!_805)\n    {\n        _816 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _816 = _805;\n    }\n    float _817;\n    if (_816)\n    {\n        _817 = shape_half.x;\n    }\n    else\n    {\n        _817 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _817);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec4 _836 = texture(mask_mask_smp, vec2(0.0500000007450580596923828125));\n    s.color.x = _836.x;\n    s.color.y = _836.y;\n    s.color.z = _836.z;\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _869 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _874;\n    if (fa_fx_glyph)\n    {\n        _874 = _869.x;\n    }\n    else\n    {\n        _874 = _869.w;\n    }\n    bool _887 = p.x >= lo.x;\n    bool _895;\n    if (_887)\n    {\n        _895 = p.y >= lo.y;\n    }\n    else\n    {\n        _895 = _887;\n    }\n    bool _903;\n    if (_895)\n    {\n        _903 = p.x <= hi.x;\n    }\n    else\n    {\n        _903 = _895;\n    }\n    bool _911;\n    if (_903)\n    {\n        _911 = p.y <= hi.y;\n    }\n    else\n    {\n        _911 = _903;\n    }\n    return _911 ? _874 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1136 = floor(p);\n    vec2 _1139 = fract(p);\n    vec2 _1148 = (_1139 * _1139) * (vec2(3.0) - (_1139 * 2.0));\n    vec2 param = _1136;\n    vec2 param_1 = _1136 + vec2(1.0, 0.0);\n    float _1159 = _1148.x;\n    vec2 param_2 = _1136 + vec2(0.0, 1.0);\n    vec2 param_3 = _1136 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1159), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1159), _1148.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _920 = float((i % 3) - 1);\n    vec2 d = vec2(_920, float((i / 3) - 1));\n    bool _928 = _920 != 0.0;\n    bool _934;\n    if (_928)\n    {\n        _934 = d.y != 0.0;\n    }\n    else\n    {\n        _934 = _928;\n    }\n    if (_934 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _964;\n    float _1016;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _964 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _964 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _964;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _964) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1014 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1016 = min(m, _1014);\n            }\n            else\n            {\n                _1016 = max(m, _1014);\n            }\n            m = _1016;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1037 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1053 = (radius * float(k)) / _1037;\n        float _1060 = 1.0 - (float(k - 1) / _1037);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1053) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1060 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1037 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2208 = fa_fx_p - fa_fx_lo;\n    vec2 _2213 = _2208 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2217 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2218 = fa_fx_lo - _2217;\n    vec2 _2223 = fa_fx_hi + _2217;\n    bool _2229 = fa_fx_p.x >= _2218.x;\n    bool _2237;\n    if (_2229)\n    {\n        _2237 = fa_fx_p.y >= _2218.y;\n    }\n    else\n    {\n        _2237 = _2229;\n    }\n    bool _2245;\n    if (_2237)\n    {\n        _2245 = fa_fx_p.x <= _2223.x;\n    }\n    else\n    {\n        _2245 = _2237;\n    }\n    bool _2253;\n    if (_2245)\n    {\n        _2253 = fa_fx_p.y <= _2223.y;\n    }\n    else\n    {\n        _2253 = _2245;\n    }\n    bool inside = _2253;\n    bool _2255 = !_2253;\n    bool _2261;\n    if (_2255)\n    {\n        _2261 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2261 = _2255;\n    }\n    if (_2261)\n    {\n        vec2 _2268 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2268;\n        bool _2273 = fa_fx_in(param);\n        bool _2282;\n        if (!_2273)\n        {\n            vec2 param_1 = fa_fx_p + _2268;\n            _2282 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2282 = _2273;\n        }\n        inside = _2282;\n    }\n    float _2285;\n    if (inside)\n    {\n        _2285 = c.w;\n    }\n    else\n    {\n        _2285 = 0.0;\n    }\n    float alpha = _2285;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2218;\n    vec2 param_4 = _2223;\n    float _2302 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2208) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2345 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2352 = smoothstep(_2345, _2345 + 0.0199999995529651641845703125, n);\n        float _2356 = _2345 + fa_fx_dis_b.x;\n        alpha *= _2352;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2376 = scene_rgb(param_6);\n        rgb = mix(rgb, _2376, vec3(((1.0 - smoothstep(_2356, _2356 + 0.0199999995529651641845703125, n)) * _2352) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2415 = ((dot(_2213 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2426 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2432 = smoothstep(_2426, _2426 + 0.0199999995529651641845703125, _2415);\n        float _2436 = _2426 + fa_fx_burn_c.x;\n        alpha *= _2432;\n        vec3 _2475 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2479 = scene_rgb(param_7);\n        vec3 _2482 = mix(_2475, _2479, vec3((((1.0 - smoothstep(_2436, _2436 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2415)) * _2432) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2482;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2487 = scene_rgb(param_8);\n        rgb = mix(_2482, _2487, vec3(((1.0 - smoothstep(_2436, _2436 + 0.0199999995529651641845703125, _2415)) * _2432) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2508 = cos(fa_fx_grad_b.w);\n            float _2511 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2213 - vec2(0.5), vec2(_2508, _2511)) / ((abs(_2508) + abs(_2511)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2539 = scene_rgb(param_9);\n            rgb = mix(rgb, _2539, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2574 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2590 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2590 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2574))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2574), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2218;\n            vec2 param_14 = _2223;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2649 = scene_rgb(param_19);\n            rgb = mix(rgb, _2649, vec3((_2302 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _2668 = scene_rgb(param_20);\n            rgb = mix(rgb, _2668, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2701 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _2706 = 0.5 * _2701;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _2724 = scene_rgb(param_21);\n            rgb = mix(rgb, _2724, vec3((1.0 - smoothstep(0.0, _2706, abs(((dot(_2213 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2701, 1.0 + _2706, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _2740 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2758 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _2762 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _2762;\n            vec2 param_23 = _2218;\n            vec2 param_24 = _2223;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2758; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _2762 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2218;\n                vec2 param_29 = _2223;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2814 = ((s / (2.0 + float(_2758))) * fa_fx_shad_a.w) * _2740;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _2818 = scene_rgb(param_30);\n            acc = vec4(_2818 * _2814, _2814);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2218;\n            vec2 param_33 = _2223;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _2854 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2740;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _2858 = scene_rgb(param_37);\n            acc = vec4(_2858 * _2854, _2854) + (acc * (1.0 - _2854));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2218;\n            vec2 param_40 = _2223;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _2903 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2302)) * fa_fx_outl_a.w) * _2740;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _2907 = scene_rgb(param_45);\n            acc = vec4(_2907 * _2903, _2903) + (acc * (1.0 - _2903));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _2932 = acc;\n    vec4 _2936 = vec4(rgb * alpha, alpha) + (_2932 * (1.0 - alpha));\n    acc = _2936;\n    vec3 _2940;\n    if (_2936.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2940 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _2940 = rgb;\n    }\n    return vec4(_2940, acc.w);\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3887 = fa_fx_v > 0.5;\n    if (_3887)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3899 = params.x > 31.5;\n    if (_3899)\n    {\n        mode -= 32.0;\n    }\n    float _3907 = mode;\n    bool _3909 = _3907 > 15.5;\n    if (_3909)\n    {\n        mode -= 16.0;\n    }\n    float _3917 = mode;\n    bool _3919 = _3917 > 7.5;\n    if (_3919)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3909)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3909)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _3977 = fa_fx_color();\n                vec4 _3979 = _3977 * color;\n                vec4 param_4 = _3979;\n                float param_5 = mode;\n                float _3986 = _3979.w;\n                frag_color = vec4(lit_color(param_4, param_5), _3986);\n                if (quad_fs_params[63].w > 0.5)\n                {\n                    float param_6 = _3986;\n                    float param_7 = mode;\n                    vec4 _4002 = frag_color;\n                    vec3 _4004 = _4002.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4004.x;\n                    frag_color.y = _4004.y;\n                    frag_color.z = _4004.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_3887)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4026 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4030 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4030 * _4026.xyz, color.w * _4026.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4062 = length(uv);\n                    float _4065 = fwidth(_4062);\n                    float _4066 = max(_4065, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4062) / _4066) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4062) / _4066) + 0.5, 0.0, 1.0) * clamp(((_4062 - params.y) / _4066) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4106 = clamp(1.0 - _4062, 0.0, 1.0);\n                            cov = (_4106 * _4106) * (3.0 - (2.0 * _4106));\n                        }\n                    }\n                    vec3 _4115;\n                    if (_3909)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4115 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4115 = color.xyz;\n                    }\n                    frag_color = vec4(_4115, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[61].w > 0.5)\n    {\n        vec3 e = quad_fs_params[61].xyz;\n        if (quad_fs_params[61].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[62].xy) + quad_fs_params[62].zw, fa_fx_ddx * quad_fs_params[62].xy, fa_fx_ddy * quad_fs_params[62].xy).xyz;\n            float param_12 = quad_fs_params[61].w - 2.0;\n            vec3 _4179 = fa_tex_fix(param_11, param_12);\n            e *= _4179;\n        }\n        vec4 _4183 = frag_color;\n        vec3 _4185 = _4183.xyz + e;\n        frag_color.x = _4185.x;\n        frag_color.y = _4185.y;\n        frag_color.z = _4185.z;\n    }\n    float param_13 = mode;\n    QuadInput _4195 = fa_quad_input(param_13);\n    vec4 _4520 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(fa_fx_p, _4195.color, _4195.world_pos, _4195.screen_uv, _4195.time, _4195.mode, _4195.custom, _4195.life);\n    QuadSurface param_15 = QuadSurface(_4520);\n    fragment(param_14, param_15);\n    _4520 = param_15.color;\n    frag_color = param_15.color;\n    if (_3887)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3899)\n    {\n        vec4 _4220 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4225 = scene_rgb(param_17);\n        vec3 _4229 = mix(_4220.xyz, _4225, vec3(color2.w));\n        frag_color.x = _4229.x;\n        frag_color.y = _4229.y;\n        frag_color.z = _4229.z;\n    }\n    if (_3919)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4252 = quad_fs_params[53].w > 0.0;\n    bool _4260;\n    if (!_4252)\n    {\n        _4260 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4260 = _4252;\n    }\n    if (_4260)\n    {\n        vec3 _4274 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4280 = dot(_4274, quad_fs_params[55].xyz);\n        bool _4284 = quad_fs_params[55].w > 0.5;\n        float _4285;\n        if (_4284)\n        {\n            _4285 = _4280;\n        }\n        else\n        {\n            _4285 = length(_4274);\n        }\n        float _4297 = _4285 - quad_fs_params[54].x;\n        if (_4297 > 0.0)\n        {\n            float _4306 = quad_fs_params[53].w * _4297;\n            float tau = _4306 * _4306;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4322;\n                if (_4284)\n                {\n                    _4322 = world_xy.y - (quad_fs_params[55].y * _4280);\n                }\n                else\n                {\n                    _4322 = quad_fs_params[56].y;\n                }\n                float _4343 = mix(_4322, world_xy.y, clamp(quad_fs_params[54].x / _4285, 0.0, 1.0));\n                float _4347 = world_xy.y - _4343;\n                float _4352 = _4343 - quad_fs_params[54].z;\n                float _4357 = world_xy.y - quad_fs_params[54].z;\n                bool _4360 = _4352 <= 0.0;\n                bool _4361 = !_4360;\n                bool _4367;\n                if (_4361)\n                {\n                    _4367 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4367 = _4360;\n                }\n                float _4368;\n                if (_4367)\n                {\n                    _4368 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4368 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4352, 80.0));\n                }\n                bool _4395;\n                if (_4361)\n                {\n                    _4395 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4395 = _4360;\n                }\n                float _4396;\n                if (_4395)\n                {\n                    _4396 = quad_fs_params[54].y * _4352;\n                }\n                else\n                {\n                    _4396 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4352, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4421 = _4357 <= 0.0;\n                bool _4428;\n                if (!_4421)\n                {\n                    _4428 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4428 = _4421;\n                }\n                float _4429;\n                if (_4428)\n                {\n                    _4429 = quad_fs_params[54].y * _4357;\n                }\n                else\n                {\n                    _4429 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4357, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4456;\n                if (abs(_4347) < 0.001000000047497451305389404296875)\n                {\n                    _4456 = _4368;\n                }\n                else\n                {\n                    _4456 = (_4429 - _4396) / _4347;\n                }\n                tau += (_4297 * max(_4456, 0.0));\n            }\n            vec4 _4479 = frag_color;\n            vec3 _4487 = mix(_4479.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4487.x;\n            frag_color.y = _4487.y;\n            frag_color.z = _4487.z;\n        }\n    }\n}\n\n",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 4,
            "sampler_slot": 3,
            "glsl_name": "mask_mask_smp"
          }
        ]
      }
    },
    "quad_plain": {
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[103];\nlayout(binding = 0) uniform sampler2D tex_smp;\nlayout(binding = 1) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 7) in vec3 xform;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _101 = fa_linear_to_srgb(param);\n        c = _101;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _110 = fa_srgb_to_linear(param_1);\n            c = _110;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _143 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _149 = _143.y;\n    return vec2(_143.x, mix(_149, 1.0 - _149, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _192 = base_mode < 0.5;\n    bool _203;\n    if (!_192)\n    {\n        _203 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _203 = _192;\n    }\n    float _204;\n    if (_203)\n    {\n        _204 = shape_half.x;\n    }\n    else\n    {\n        _204 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _204);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec4 _229 = texture(mask_mask_smp, vec2(0.0500000007450580596923828125));\n    s.color.x = _229.x;\n    s.color.y = _229.y;\n    s.color.z = _229.z;\n}\n\nvoid main()\n{\n    vec4 _244 = texture(tex_smp, uv);\n    vec3 param = _244.xyz;\n    float param_1 = xform.y;\n    vec3 _255 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_255, _244.w) * color;\n    float param_2 = 0.0;\n    vec4 _311 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_311);\n    fragment(param_3, param_4);\n    _311 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
          }
        ],
        "samplers": [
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
