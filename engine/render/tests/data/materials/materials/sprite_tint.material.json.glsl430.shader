{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "7c25637663261de49f6c7be2073caa7aa3ae76391f68175a44a2b78cdab8a4f2",
  "slang": "glsl430",
  "params": [
    "tint"
  ],
  "textures": [],
  "kind": "sprite",
  "programs": {
    "quad": {
      "vs": "#version 430\n\nuniform vec4 vs_params[8];\nlayout(location = 0) in vec3 position;\nlayout(location = 1) in vec2 texcoord0;\nlayout(location = 2) in vec4 color0;\nlayout(location = 0) out vec2 uv;\nlayout(location = 1) out vec4 color;\nlayout(location = 7) out vec3 xform;\nlayout(location = 2) out vec2 params;\nlayout(location = 3) in vec2 params0;\nlayout(location = 3) out vec2 world_xy;\nlayout(location = 8) out float world_z;\nlayout(location = 4) out vec4 color2;\nlayout(location = 4) in vec4 color2_0;\nlayout(location = 5) out vec2 shape_half;\nlayout(location = 5) in vec2 shape_half0;\nlayout(location = 6) out vec2 shape_rs;\nlayout(location = 6) in vec2 shape_rs0;\nlayout(location = 9) flat out float fa_fx_v;\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvoid main()\n{\n    vec4 _174 = color0;\n    if (vs_params[4].x > 0.5)\n    {\n        vec3 param = color0.xyz;\n        vec3 _82 = fa_srgb_to_linear(param);\n        vec4 _179 = _174;\n        _179.x = _82.x;\n        _179.y = _82.y;\n        _179.z = _82.z;\n        _174 = _179;\n    }\n    gl_Position = mat4(vs_params[0], vs_params[1], vs_params[2], vs_params[3]) * vec4(position, 1.0);\n    uv = texcoord0;\n    color = _174;\n    xform = vs_params[4].xyz;\n    params = params0;\n    world_xy = position.xy;\n    world_z = position.z;\n    color2 = color2_0;\n    shape_half = shape_half0;\n    shape_rs = shape_rs0;\n    float _147 = mod(params0.x, 8.0);\n    bool _150 = _147 < 0.5;\n    bool _161;\n    if (!_150)\n    {\n        _161 = (_147 > 3.5) && (_147 < 6.5);\n    }\n    else\n    {\n        _161 = _150;\n    }\n    float _162;\n    if (_161)\n    {\n        _162 = shape_half0.y;\n    }\n    else\n    {\n        _162 = 0.0;\n    }\n    fa_fx_v = _162;\n}\n\n",
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[103];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_fx_tex_fa_fx_smp;\nlayout(binding = 1) uniform sampler2D tex_smp;\nlayout(binding = 2) uniform sampler2D normal_tex_smp;\nlayout(binding = 3) uniform sampler2D fx_gi_tex_light_smp;\nlayout(binding = 4) uniform sampler2D light_tex_light_smp;\nlayout(binding = 5) uniform sampler2D shadow_tex_shadow_smp;\nlayout(binding = 6) uniform sampler2D fx_cookie_tex_light_smp;\nlayout(binding = 7) uniform sampler2D fx_emissive_tex_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 9) flat in float fa_fx_v;\nlayout(location = 2) in vec2 params;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 4) in vec4 color2;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 8) in float world_z;\nbool fa_fx_glyph;\nint fa_fx_pass;\nint fa_fx_mask;\nfloat fa_fx_grain;\nvec2 fa_fx_upp;\nvec2 fa_fx_cell;\nvec2 fa_fx_p;\nvec2 fa_fx_lo;\nvec2 fa_fx_hi;\nvec4 fa_fx_outl_a;\nvec4 fa_fx_outl_b;\nvec4 fa_fx_inner_a;\nvec4 fa_fx_inner_b;\nvec4 fa_fx_flash_a;\nvec4 fa_fx_shine_a;\nvec4 fa_fx_shine_b;\nvec4 fa_fx_glow_a;\nvec4 fa_fx_glow_b;\nvec4 fa_fx_dis_a;\nvec4 fa_fx_dis_b;\nvec4 fa_fx_burn_a;\nvec4 fa_fx_burn_b;\nvec4 fa_fx_burn_c;\nvec4 fa_fx_shad_a;\nvec4 fa_fx_shad_b;\nvec4 fa_fx_glitch;\nvec4 fa_fx_split;\nvec4 fa_fx_wave;\nvec4 fa_fx_wob;\nvec4 fa_fx_pix;\nvec4 fa_fx_hue;\nvec4 fa_fx_pal_h;\nint fa_fx_pal_t;\nvec4 fa_fx_holo_a;\nvec4 fa_fx_holo_b;\nvec4 fa_fx_grad_a;\nvec4 fa_fx_grad_b;\nvec4 fa_fx_wind;\nvec2 fa_fx_ddx;\nvec2 fa_fx_ddy;\n\nvec4 fa_fx_texel(int t)\n{\n    return texelFetch(fa_fx_tex_fa_fx_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_fx_hash(vec2 p)\n{\n    vec3 _1123 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _1133 = _1123 + vec3(dot(_1123, _1123.yzx + vec3(33.3300018310546875)));\n    return fract((_1133.x + _1133.y) * _1133.z);\n}\n\nvoid fa_fx_begin()\n{\n    int _1218 = int(fa_fx_v + 0.5);\n    int t = _1218;\n    int param = _1218;\n    vec4 _1222 = fa_fx_texel(param);\n    vec4 h0 = _1222;\n    fa_fx_glyph = _1222.x < (-0.5);\n    vec4 gframe = vec4(0.0);\n    vec2 gcell = vec2(0.0);\n    if (fa_fx_glyph)\n    {\n        int param_1 = t + 1;\n        gframe = fa_fx_texel(param_1);\n        gcell = h0.yz;\n        fa_fx_pass = int(h0.w + 0.5);\n        int _1249 = t;\n        int _1250 = _1249 + int(h0.x - 0.5);\n        t = _1250;\n        int param_2 = _1250;\n        h0 = fa_fx_texel(param_2);\n    }\n    int param_3 = t + 1;\n    vec4 _1258 = fa_fx_texel(param_3);\n    int param_4 = t + 2;\n    vec4 _1263 = fa_fx_texel(param_4);\n    t += 3;\n    int _1270 = int(h0.x + 0.5);\n    fa_fx_mask = _1270;\n    fa_fx_grain = h0.z;\n    fa_fx_upp = _1263.xy;\n    vec2 cell = gcell;\n    vec2 _1285;\n    if (fa_fx_glyph)\n    {\n        _1285 = gframe.xy;\n    }\n    else\n    {\n        _1285 = _1258.xy;\n    }\n    vec2 lo = _1285;\n    vec2 _1296;\n    if (fa_fx_glyph)\n    {\n        _1296 = gframe.zw;\n    }\n    else\n    {\n        _1296 = _1258.zw;\n    }\n    vec2 hi = _1296;\n    if (h0.y > 0.5)\n    {\n        vec2 _1312 = _1258.xy;\n        vec2 _1315 = _1258.zw;\n        vec2 _1319 = floor(((uv - _1312) / _1315) + vec2(9.9999997473787516355514526367188e-05));\n        cell = _1319;\n        vec2 _1326 = _1312 + (_1319 * _1315);\n        lo = _1326;\n        hi = _1326 + _1263.zw;\n    }\n    fa_fx_cell = cell;\n    fa_fx_p = uv;\n    fa_fx_lo = lo;\n    fa_fx_hi = hi;\n    if ((_1270 & 1) != 0)\n    {\n        int param_5 = t;\n        fa_fx_outl_a = fa_fx_texel(param_5);\n        int param_6 = t + 1;\n        fa_fx_outl_b = fa_fx_texel(param_6);\n        t += 2;\n    }\n    if ((_1270 & 2) != 0)\n    {\n        int param_7 = t;\n        fa_fx_inner_a = fa_fx_texel(param_7);\n        int param_8 = t + 1;\n        fa_fx_inner_b = fa_fx_texel(param_8);\n        t += 2;\n    }\n    if ((_1270 & 4) != 0)\n    {\n        int param_9 = t;\n        fa_fx_flash_a = fa_fx_texel(param_9);\n        t++;\n    }\n    if ((_1270 & 8) != 0)\n    {\n        int param_10 = t;\n        fa_fx_shine_a = fa_fx_texel(param_10);\n        int param_11 = t + 1;\n        fa_fx_shine_b = fa_fx_texel(param_11);\n        t += 2;\n    }\n    if ((_1270 & 16) != 0)\n    {\n        int param_12 = t;\n        fa_fx_glow_a = fa_fx_texel(param_12);\n        int param_13 = t + 1;\n        fa_fx_glow_b = fa_fx_texel(param_13);\n        t += 2;\n    }\n    if ((_1270 & 32) != 0)\n    {\n        int param_14 = t;\n        fa_fx_dis_a = fa_fx_texel(param_14);\n        int param_15 = t + 1;\n        fa_fx_dis_b = fa_fx_texel(param_15);\n        t += 2;\n    }\n    if ((_1270 & 64) != 0)\n    {\n        int param_16 = t;\n        fa_fx_burn_a = fa_fx_texel(param_16);\n        int param_17 = t + 1;\n        fa_fx_burn_b = fa_fx_texel(param_17);\n        int param_18 = t + 2;\n        fa_fx_burn_c = fa_fx_texel(param_18);\n        t += 3;\n    }\n    if ((_1270 & 128) != 0)\n    {\n        int param_19 = t;\n        fa_fx_shad_a = fa_fx_texel(param_19);\n        int param_20 = t + 1;\n        fa_fx_shad_b = fa_fx_texel(param_20);\n        t += 2;\n    }\n    bool _1474 = (_1270 & 256) != 0;\n    if (_1474)\n    {\n        int param_21 = t;\n        fa_fx_glitch = fa_fx_texel(param_21);\n        t++;\n    }\n    if ((_1270 & 512) != 0)\n    {\n        int param_22 = t;\n        fa_fx_split = fa_fx_texel(param_22);\n        t++;\n    }\n    bool _1498 = (_1270 & 1024) != 0;\n    if (_1498)\n    {\n        int param_23 = t;\n        fa_fx_wave = fa_fx_texel(param_23);\n        t++;\n    }\n    bool _1510 = (_1270 & 2048) != 0;\n    if (_1510)\n    {\n        int param_24 = t;\n        fa_fx_wob = fa_fx_texel(param_24);\n        t++;\n    }\n    bool _1522 = (_1270 & 4096) != 0;\n    if (_1522)\n    {\n        int param_25 = t;\n        fa_fx_pix = fa_fx_texel(param_25);\n        t++;\n    }\n    if ((_1270 & 8192) != 0)\n    {\n        int param_26 = t;\n        fa_fx_hue = fa_fx_texel(param_26);\n        t++;\n    }\n    if ((_1270 & 16384) != 0)\n    {\n        int param_27 = t;\n        fa_fx_pal_h = fa_fx_texel(param_27);\n        fa_fx_pal_t = t + 1;\n        t += (1 + (2 * int(fa_fx_pal_h.z + 0.5)));\n    }\n    if ((_1270 & 32768) != 0)\n    {\n        int param_28 = t;\n        fa_fx_holo_a = fa_fx_texel(param_28);\n        int param_29 = t + 1;\n        fa_fx_holo_b = fa_fx_texel(param_29);\n        t += 2;\n    }\n    if ((_1270 & 65536) != 0)\n    {\n        int param_30 = t;\n        fa_fx_grad_a = fa_fx_texel(param_30);\n        int param_31 = t + 1;\n        fa_fx_grad_b = fa_fx_texel(param_31);\n        t += 2;\n    }\n    bool _1601 = (_1270 & 131072) != 0;\n    if (_1601)\n    {\n        int param_32 = t;\n        fa_fx_wind = fa_fx_texel(param_32);\n        t++;\n    }\n    if ((_1270 & 138496) != 0)\n    {\n        vec2 p = uv;\n        vec2 _1630 = (uv - lo) / max(hi - lo, vec2(9.9999999747524270787835121154785e-07));\n        if (_1510)\n        {\n            float _1644 = 1.0 + (fa_fx_wob.x * sin(6.283185482025146484375 * fa_fx_wob.y));\n            vec2 _1649 = (lo + hi) * 0.5;\n            p = _1649 + ((p - _1649) * vec2(1.0 / _1644, _1644));\n        }\n        if (_1601)\n        {\n            float _1669;\n            if (fa_fx_wind.w > 0.5)\n            {\n                _1669 = 1.0 - _1630.y;\n            }\n            else\n            {\n                _1669 = _1630.y;\n            }\n            float _1679 = clamp(_1669, 0.0, 1.0);\n            vec2 _4589 = p;\n            _4589.x = _4589.x - (((((fa_fx_wind.x * sin(6.283185482025146484375 * fa_fx_wind.y)) + fa_fx_wind.z) * _1679) * _1679) * fa_fx_upp.x);\n            p = _4589;\n        }\n        if (_1498)\n        {\n            vec2 _1713 = (p - lo) / fa_fx_upp;\n            float _1718 = 6.283185482025146484375 / max(fa_fx_wave.z, 1.0);\n            float _1722 = 6.283185482025146484375 * fa_fx_wave.w;\n            p += (vec2(fa_fx_wave.x * sin((_1713.y * _1718) + _1722), fa_fx_wave.y * sin((_1713.x * _1718) + _1722)) * fa_fx_upp);\n        }\n        if (_1474)\n        {\n            float _1767 = mod(floor((p.y - lo.y) / (fa_fx_upp.y * fa_fx_glitch.y)), 4096.0);\n            vec2 param_33 = vec2(_1767, fa_fx_glitch.w);\n            vec2 param_34 = vec2(_1767 + 37.0, fa_fx_glitch.w + 11.0);\n            if (fa_fx_hash(param_33) < fa_fx_glitch.x)\n            {\n                vec2 _4598 = p;\n                _4598.x = _4598.x + ((((fa_fx_hash(param_34) * 2.0) - 1.0) * fa_fx_glitch.z) * fa_fx_upp.x);\n                p = _4598;\n            }\n        }\n        if (_1522)\n        {\n            vec2 _1816 = (p - lo) / fa_fx_upp;\n            vec2 _1822 = (hi - lo) / fa_fx_upp;\n            vec2 _1841 = lo + ((floor((floor(_1816 / vec2(fa_fx_pix.x)) + vec2(0.5)) * fa_fx_pix.x) + vec2(0.5)) * fa_fx_upp);\n            float _1844 = _1816.x;\n            bool _1845 = _1844 >= 0.0;\n            bool _1851;\n            if (_1845)\n            {\n                _1851 = _1816.y >= 0.0;\n            }\n            else\n            {\n                _1851 = _1845;\n            }\n            bool _1859;\n            if (_1851)\n            {\n                _1859 = _1844 <= _1822.x;\n            }\n            else\n            {\n                _1859 = _1851;\n            }\n            bool _1867;\n            if (_1859)\n            {\n                _1867 = _1816.y <= _1822.y;\n            }\n            else\n            {\n                _1867 = _1859;\n            }\n            vec2 _1869;\n            if (_1867)\n            {\n                vec2 _1875 = fa_fx_upp * 0.5;\n                _1869 = clamp(_1841, lo + _1875, hi - _1875);\n            }\n            else\n            {\n                _1869 = _1841;\n            }\n            p = _1869;\n        }\n        fa_fx_p = p;\n    }\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _693 = fa_linear_to_srgb(param);\n        c = _693;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _701 = fa_srgb_to_linear(param_1);\n            c = _701;\n        }\n    }\n    return c;\n}\n\nvec4 fa_fx_tex_color(vec2 p)\n{\n    vec4 _1891 = textureLod(tex_smp, p, 0.0);\n    if (fa_fx_glyph)\n    {\n        return vec4(1.0, 1.0, 1.0, _1891.x);\n    }\n    vec3 param = _1891.xyz;\n    float param_1 = xform.y;\n    vec3 _1905 = fa_tex_fix(param, param_1);\n    return vec4(_1905, _1891.w);\n}\n\nbool fa_fx_in(vec2 p)\n{\n    vec2 _1917 = fa_fx_upp * 0.00999999977648258209228515625;\n    float _1923 = _1917.x;\n    bool _1925 = p.x >= (fa_fx_lo.x - _1923);\n    bool _1936;\n    if (_1925)\n    {\n        _1936 = p.y >= (fa_fx_lo.y - _1917.y);\n    }\n    else\n    {\n        _1936 = _1925;\n    }\n    bool _1947;\n    if (_1936)\n    {\n        _1947 = p.x <= (fa_fx_hi.x + _1923);\n    }\n    else\n    {\n        _1947 = _1936;\n    }\n    bool _1958;\n    if (_1947)\n    {\n        _1958 = p.y <= (fa_fx_hi.y + _1917.y);\n    }\n    else\n    {\n        _1958 = _1947;\n    }\n    return _1958;\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _738 = fa_srgb_to_linear(param);\n        c = _738;\n    }\n    return c;\n}\n\nvec3 fa_fx_recolor(inout vec3 c)\n{\n    if ((fa_fx_mask & 16384) != 0)\n    {\n        vec3 _1972;\n        if (xform.x > 0.5)\n        {\n            vec3 param = max(c, vec3(0.0));\n            vec3 _1978 = fa_linear_to_srgb(param);\n            _1972 = _1978;\n        }\n        else\n        {\n            _1972 = c;\n        }\n        vec3 res = c;\n        int _1991 = int(fa_fx_pal_h.z + 0.5);\n        for (int i = 0; i < _1991; i++)\n        {\n            int param_1 = fa_fx_pal_t + (2 * i);\n            int param_2 = (fa_fx_pal_t + (2 * i)) + 1;\n            vec4 _2015 = fa_fx_texel(param_2);\n            vec3 param_3 = _2015.xyz;\n            vec3 _2030 = scene_rgb(param_3);\n            res = mix(res, _2030, vec3(((1.0 - smoothstep(0.5 * fa_fx_pal_h.y, fa_fx_pal_h.y, distance(_1972, fa_fx_texel(param_1).xyz))) * _2015.w) * fa_fx_pal_h.x));\n        }\n        c = res;\n    }\n    if ((fa_fx_mask & 8192) != 0)\n    {\n        c = max(((c * fa_fx_hue.x) + (cross(vec3(0.57735025882720947265625), c) * fa_fx_hue.y)) + (vec3(0.57735025882720947265625) * (dot(vec3(0.57735025882720947265625), c) * (1.0 - fa_fx_hue.x))), vec3(0.0));\n    }\n    return c;\n}\n\nvec4 fa_fx_picture()\n{\n    vec2 param = fa_fx_p;\n    vec4 t = fa_fx_tex_color(param);\n    vec2 param_1 = fa_fx_p;\n    if (!fa_fx_in(param_1))\n    {\n        vec4 _4614 = t;\n        _4614.w = 0.0;\n        t = _4614;\n    }\n    if ((fa_fx_mask & 512) != 0)\n    {\n        vec2 _2100 = fa_fx_split.xy * fa_fx_upp;\n        vec2 _2104 = fa_fx_p - _2100;\n        vec2 param_2 = _2104;\n        vec4 tr = fa_fx_tex_color(param_2);\n        vec2 _2110 = fa_fx_p + _2100;\n        vec2 param_3 = _2110;\n        vec4 tb = fa_fx_tex_color(param_3);\n        vec2 param_4 = _2104;\n        if (!fa_fx_in(param_4))\n        {\n            vec4 _4616 = tr;\n            _4616.w = 0.0;\n            tr = _4616;\n        }\n        vec2 param_5 = _2110;\n        if (!fa_fx_in(param_5))\n        {\n            vec4 _4618 = tb;\n            _4618.w = 0.0;\n            tb = _4618;\n        }\n        float _2139 = max(t.w, max(tr.w, tb.w));\n        vec3 _2160;\n        if (_2139 > 9.9999997473787516355514526367188e-06)\n        {\n            _2160 = vec3(tr.x * tr.w, t.y * t.w, tb.z * tb.w) / vec3(_2139);\n        }\n        else\n        {\n            _2160 = t.xyz;\n        }\n        t = vec4(_2160, _2139);\n    }\n    if (!fa_fx_glyph)\n    {\n        vec3 param_6 = t.xyz;\n        vec3 _2183 = fa_fx_recolor(param_6);\n        vec4 _4629 = t;\n        _4629.x = _2183.x;\n        _4629.y = _2183.y;\n        _4629.z = _2183.z;\n        t = _4629;\n    }\n    return t;\n}\n\nvec4 tex_color(vec2 p)\n{\n    vec4 _712 = texture(tex_smp, p);\n    vec3 param = _712.xyz;\n    float param_1 = xform.y;\n    vec3 _722 = fa_tex_fix(param, param_1);\n    return vec4(_722, _712.w);\n}\n\nvec4 fa_fx_color()\n{\n    vec4 _2195;\n    if (fa_fx_v > 0.5)\n    {\n        _2195 = fa_fx_picture();\n    }\n    else\n    {\n        vec2 param = uv;\n        _2195 = tex_color(param);\n    }\n    return _2195;\n}\n\nvec3 gi_irradiance()\n{\n    vec2 _3019 = (world_xy * quad_fs_params[101].xy) + quad_fs_params[101].zw;\n    vec4 _3026 = textureLod(fx_gi_tex_light_smp, _3019, 0.0);\n    float _3029 = _3019.x;\n    bool _3030 = _3029 >= 0.0;\n    bool _3036;\n    if (_3030)\n    {\n        _3036 = _3019.y >= 0.0;\n    }\n    else\n    {\n        _3036 = _3030;\n    }\n    bool _3042;\n    if (_3036)\n    {\n        _3042 = _3029 <= 1.0;\n    }\n    else\n    {\n        _3042 = _3036;\n    }\n    bool _3048;\n    if (_3042)\n    {\n        _3048 = _3019.y <= 1.0;\n    }\n    else\n    {\n        _3048 = _3042;\n    }\n    bool _3055;\n    if (_3048)\n    {\n        _3055 = _3026.w > 0.0199999995529651641845703125;\n    }\n    else\n    {\n        _3055 = _3048;\n    }\n    vec3 _3056;\n    if (_3055)\n    {\n        _3056 = (_3026.xyz / vec3(_3026.w)) * quad_fs_params[102].x;\n    }\n    else\n    {\n        _3056 = vec3(0.0);\n    }\n    return _3056;\n}\n\nfloat shadow_texel(float v, float i)\n{\n    vec4 _203 = textureLod(shadow_tex_shadow_smp, vec2((i + 0.5) * 0.0009765625, v), 0.0);\n    return ((floor((_203.x * 255.0) + 0.5) * 256.0) + floor((_203.y * 255.0) + 0.5)) * 1.525902189314365386962890625e-05;\n}\n\nfloat light_shadow_tap(float v, float tt, float dist, float radius)\n{\n    float _305 = floor(tt);\n    float _315 = _305 - (1024.0 * floor(_305 * 0.0009765625));\n    float _318 = _315 + 1.0;\n    float i1 = _318;\n    if (_318 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _315;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - dist) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - dist) + 0.5, 0.0, 1.0), tt - _305);\n}\n\nfloat light_shadow_soft(float v, float size, vec2 d, float radius)\n{\n    float _355 = length(d);\n    float result = 1.0;\n    if (_355 >= 9.9999997473787516355514526367188e-05)\n    {\n        float _366 = atan(d.y, d.x);\n        float a = _366;\n        float _369;\n        if (_366 < 0.0)\n        {\n            _369 = a + 6.283185482025146484375;\n        }\n        else\n        {\n            _369 = a;\n        }\n        a = _369;\n        float _379 = _369 * 162.9746551513671875;\n        float _388 = min((size * 10.0) / _355, 0.699999988079071044921875) * 162.9746551513671875;\n        float sum = 0.0;\n        float n = 0.0;\n        for (int k = 0; k < 12; k++)\n        {\n            float _414 = floor(_379 + ((((float(k) + 0.5) * 0.16666667163372039794921875) - 1.0) * _388));\n            float param = v;\n            float param_1 = _414 - (1024.0 * floor(_414 * 0.0009765625));\n            float _428 = shadow_texel(param, param_1) * radius;\n            if (_428 < _355)\n            {\n                sum += _428;\n                n += 1.0;\n            }\n        }\n        if (n > 0.5)\n        {\n            float _460 = min(size * ((1.0 / max(sum / n, 1.0)) - (1.0 / _355)), 0.699999988079071044921875) * 162.9746551513671875;\n            float acc = 0.0;\n            float wsum = 0.0;\n            for (int k_1 = 0; k_1 < 16; k_1++)\n            {\n                float _478 = ((float(k_1) + 0.5) * 0.125) - 1.0;\n                float _484 = 1.0 - (0.800000011920928955078125 * abs(_478));\n                float param_2 = v;\n                float param_3 = _379 + (_478 * _460);\n                float param_4 = _355;\n                float param_5 = radius;\n                acc += (_484 * light_shadow_tap(param_2, param_3, param_4, param_5));\n                wsum += _484;\n            }\n            result = acc / wsum;\n        }\n    }\n    return result;\n}\n\nfloat light_shadow(float v, vec2 d, float radius)\n{\n    float _227 = length(d);\n    if (_227 < 9.9999997473787516355514526367188e-05)\n    {\n        return 1.0;\n    }\n    float _240 = atan(d.y, d.x);\n    float a = _240;\n    float _243;\n    if (_240 < 0.0)\n    {\n        _243 = a + 6.283185482025146484375;\n    }\n    else\n    {\n        _243 = a;\n    }\n    a = _243;\n    float _255 = _243 * 162.9746551513671875;\n    float _260 = min(floor(_255), 1023.0);\n    float _267 = _260 + 1.0;\n    float i1 = _267;\n    if (_267 > 1023.5)\n    {\n        i1 = 0.0;\n    }\n    float param = v;\n    float param_1 = _260;\n    float param_2 = v;\n    float param_3 = i1;\n    return mix(clamp(((shadow_texel(param, param_1) * radius) - _227) + 0.5, 0.0, 1.0), clamp(((shadow_texel(param_2, param_3) * radius) - _227) + 0.5, 0.0, 1.0), _255 - _260);\n}\n\nfloat light_shadow_sized(float v, float size, vec2 d, float radius)\n{\n    float r = 1.0;\n    if (size > 0.0)\n    {\n        float param = v;\n        float param_1 = size;\n        vec2 param_2 = d;\n        float param_3 = radius;\n        r = light_shadow_soft(param, param_1, param_2, param_3);\n    }\n    else\n    {\n        float param_4 = v;\n        vec2 param_5 = d;\n        float param_6 = radius;\n        r = light_shadow(param_4, param_5, param_6);\n    }\n    return r;\n}\n\nvec3 cookie_coord(vec4 cell, vec4 xf, vec2 off)\n{\n    vec2 _565 = vec2((xf.x * off.x) + (xf.y * off.y), (xf.x * off.y) - (xf.y * off.x)) * xf.z;\n    float _569 = _565.x + 0.5;\n    vec2 c = vec2(_569, 0.5 - _565.y);\n    bool _577 = _569 >= 0.0;\n    bool _583;\n    if (_577)\n    {\n        _583 = c.x <= 1.0;\n    }\n    else\n    {\n        _583 = _577;\n    }\n    bool _589;\n    if (_583)\n    {\n        _589 = c.y >= 0.0;\n    }\n    else\n    {\n        _589 = _583;\n    }\n    bool _595;\n    if (_589)\n    {\n        _595 = c.y <= 1.0;\n    }\n    else\n    {\n        _595 = _589;\n    }\n    vec2 _597 = c;\n    vec2 _602 = clamp(_597, vec2(0.001953125), vec2(0.998046875));\n    c = _602;\n    return vec3(cell.x + (_602.x * cell.w), cell.y + (_602.y * cell.z), float(_595));\n}\n\nfloat cookie_value(vec4 t)\n{\n    return dot(t.xyz, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) * t.w;\n}\n\nfloat cookie_att(int i, vec2 d)\n{\n    if (quad_fs_params[i * 1 + 65].w == 0.0)\n    {\n        return 1.0;\n    }\n    vec4 param = quad_fs_params[i * 1 + 65];\n    vec4 param_1 = quad_fs_params[i * 1 + 81];\n    vec2 param_2 = d;\n    vec3 _2993 = cookie_coord(param, param_1, param_2);\n    vec4 param_3 = textureLod(fx_cookie_tex_light_smp, _2993.xy, 0.0);\n    return cookie_value(param_3) * _2993.z;\n}\n\nvec3 lit_color(vec4 base, float mode)\n{\n    vec3 n = vec3(0.0, 0.0, 1.0);\n    bool _3078 = quad_fs_params[0].y > 0.5;\n    if (_3078)\n    {\n        vec3 param = textureGrad(normal_tex_smp, (fa_fx_p * quad_fs_params[2].xy) + quad_fs_params[2].zw, fa_fx_ddx * quad_fs_params[2].xy, fa_fx_ddy * quad_fs_params[2].xy).xyz;\n        float param_1 = xform.z;\n        vec3 _3114 = fa_tex_fix(param, param_1);\n        vec3 _3117 = (_3114 * 2.0) - vec3(1.0);\n        float _3124 = cos(params.y);\n        float _3126 = sin(params.y);\n        n = normalize(vec3((vec2(_3124, _3126) * _3117.x) + ((vec2(-_3126, _3124) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3117.y), max(_3117.z, 0.0500000007450580596923828125)));\n    }\n    bool _3159 = !_3078;\n    bool _3165;\n    if (_3159)\n    {\n        _3165 = quad_fs_params[0].z > 0.5;\n    }\n    else\n    {\n        _3165 = _3159;\n    }\n    vec3 _3168;\n    if (_3165)\n    {\n        _3168 = quad_fs_params[3].xyz;\n    }\n    else\n    {\n        _3168 = quad_fs_params[1].xyz;\n    }\n    vec3 total = _3168;\n    if (quad_fs_params[102].x > 0.0)\n    {\n        total += gi_irradiance();\n    }\n    bool _3193;\n    if (_3165)\n    {\n        _3193 = quad_fs_params[0].z < 1.5;\n    }\n    else\n    {\n        _3193 = _3165;\n    }\n    if (_3193)\n    {\n        total += (textureLod(light_tex_light_smp, gl_FragCoord.xy * quad_fs_params[4].xy, 0.0).xyz * quad_fs_params[4].z);\n    }\n    vec3 l;\n    float _3319;\n    for (int i = 0; i < 16; i++)\n    {\n        bool _3230;\n        if (!_3165)\n        {\n            _3230 = float(i) >= quad_fs_params[0].x;\n        }\n        else\n        {\n            _3230 = _3165;\n        }\n        if (_3230)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            l = quad_fs_params[i * 1 + 5].xyz;\n        }\n        else\n        {\n            vec2 _3256 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            att = pow(clamp(1.0 - (length(_3256) / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            vec3 _3275 = vec3(_3256, quad_fs_params[i * 1 + 5].z);\n            l = _3275 / vec3(max(length(_3275), 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param_2 = quad_fs_params[i * 1 + 37].x;\n                float param_3 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_4 = -_3256;\n                float param_5 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param_2, param_3, param_4, param_5);\n            }\n            int param_6 = i;\n            vec2 param_7 = -_3256;\n            att *= cookie_att(param_6, param_7);\n        }\n        if (_3078)\n        {\n            _3319 = max(dot(n, l), 0.0);\n        }\n        else\n        {\n            _3319 = 1.0;\n        }\n        total += (quad_fs_params[i * 1 + 21].xyz * (att * _3319));\n    }\n    return base.xyz * total;\n}\n\nvec4 shape_color()\n{\n    vec2 _3578 = max(shape_half, vec2(9.9999997473787516355514526367188e-05));\n    vec2 _3582 = uv * _3578;\n    float _3588 = _3578.x;\n    float _3590 = _3578.y;\n    float _3592 = clamp(shape_rs.x, 0.0, min(_3588, _3590));\n    vec2 _3603 = (abs(_3582) - _3578) + vec2(_3592);\n    float d = (length(max(_3603, vec2(0.0))) + min(max(_3603.x, _3603.y), 0.0)) - _3592;\n    float ax = params.y;\n    bool _3624 = params.y > 15.0;\n    if (_3624)\n    {\n        ax -= 20.0;\n    }\n    float _3635;\n    if (ax <= (-1.5))\n    {\n        _3635 = (-2.0) - ax;\n    }\n    else\n    {\n        _3635 = 0.0;\n    }\n    if (_3635 > 0.0)\n    {\n        float _3649 = _3635 * 0.5;\n        d = abs(d + _3649) - _3649;\n    }\n    float _3657 = fwidth(d);\n    float _3658 = max(_3657, 9.9999997473787516355514526367188e-05);\n    float _3668 = clamp(0.5 - (d / max(shape_rs.y, _3658)), 0.0, 1.0);\n    float _3673;\n    if (shape_rs.y > _3658)\n    {\n        _3673 = (_3668 * _3668) * (3.0 - (2.0 * _3668));\n    }\n    else\n    {\n        _3673 = _3668;\n    }\n    vec4 c = color;\n    bool _3693 = (_3635 <= 0.0) && (ax > (-0.5));\n    if (_3693)\n    {\n        float g;\n        if (ax > 7.0)\n        {\n            g = length(uv);\n        }\n        else\n        {\n            float _3707 = cos(ax);\n            float _3709 = sin(ax);\n            g = ((dot(_3582, vec2(_3707, _3709)) / max((abs(_3707) * _3588) + (abs(_3709) * _3590), 9.9999997473787516355514526367188e-05)) * 0.5) + 0.5;\n        }\n        g = clamp(g, 0.0, 1.0);\n        if (_3624)\n        {\n            vec4 _3752 = textureLod(tex_smp, vec2((0.5 + (g * 255.0)) * 0.00390625, (floor((color2.x * 255.0) + 0.5) + 0.5) * 0.00390625), 0.0);\n            c = _3752;\n            vec3 param = _3752.xyz;\n            float param_1 = xform.y;\n            vec3 _3759 = fa_tex_fix(param, param_1);\n            vec4 _4694 = c;\n            _4694.x = _3759.x;\n            _4694.y = _3759.y;\n            _4694.z = _3759.z;\n            c = _4694;\n        }\n        else\n        {\n            vec3 param_2 = color2.xyz;\n            vec3 _3771 = scene_rgb(param_2);\n            vec4 _3796 = mix(vec4(color.xyz * color.w, color.w), vec4(_3771 * color2.w, color2.w), vec4(g));\n            float _3798 = _3796.w;\n            vec3 _3800;\n            if (_3798 > 9.9999997473787516355514526367188e-06)\n            {\n                _3800 = _3796.xyz / vec3(_3798);\n            }\n            else\n            {\n                _3800 = color.xyz;\n            }\n            c = vec4(_3800, _3798);\n        }\n    }\n    vec4 _4703 = c;\n    _4703.w = _4703.w * _3673;\n    c = _4703;\n    if (_3693 || (shape_rs.y > 0.0))\n    {\n        float _3845 = fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125)))) - 0.5;\n        if (xform.x > 0.5)\n        {\n            vec3 param_3 = c.xyz;\n            vec3 _3854 = fa_linear_to_srgb(param_3);\n            vec3 param_4 = _3854 + vec3(_3845 * 0.0039215688593685626983642578125);\n            vec3 _3860 = fa_srgb_to_linear(param_4);\n            vec4 _4706 = c;\n            _4706.x = _3860.x;\n            _4706.y = _3860.y;\n            _4706.z = _3860.z;\n            c = _4706;\n        }\n        else\n        {\n            vec4 _3870 = c;\n            vec3 _3873 = _3870.xyz + vec3(_3845 * 0.0039215688593685626983642578125);\n            vec4 _4713 = _3870;\n            _4713.x = _3873.x;\n            _4713.y = _3873.y;\n            _4713.z = _3873.z;\n            c = _4713;\n        }\n        vec4 _4718 = c;\n        _4718.w = clamp(_4718.w + ((_3845 * 0.0039215688593685626983642578125) * step(0.001000000047497451305389404296875, _4718.w)), 0.0, 1.0);\n        c = _4718;\n    }\n    return c;\n}\n\nvec3 rim_color(float a0, float mode)\n{\n    vec2 _3356 = vec2(quad_fs_params[64].x, 0.0);\n    vec4 _3360 = textureGrad(tex_smp, fa_fx_p - _3356, fa_fx_ddx, fa_fx_ddy);\n    float _3361 = _3360.w;\n    vec4 _3373 = textureGrad(tex_smp, fa_fx_p + _3356, fa_fx_ddx, fa_fx_ddy);\n    float _3374 = _3373.w;\n    vec2 _3382 = vec2(0.0, quad_fs_params[64].y);\n    vec4 _3386 = textureGrad(tex_smp, fa_fx_p - _3382, fa_fx_ddx, fa_fx_ddy);\n    float _3387 = _3386.w;\n    vec4 _3399 = textureGrad(tex_smp, fa_fx_p + _3382, fa_fx_ddx, fa_fx_ddy);\n    float _3400 = _3399.w;\n    float _3415 = _3361 - _3374;\n    float _3418 = _3400 - _3387;\n    float _3428 = cos(params.y);\n    float _3430 = sin(params.y);\n    vec2 _3456 = ((vec2(_3428, _3430) * _3415) + ((vec2(-_3430, _3428) * ((mode > 5.5) ? (-1.0) : 1.0)) * _3418)) / vec2(max(length(vec2(_3415, _3418)), 9.9999997473787516355514526367188e-05));\n    vec3 sum = vec3(0.0);\n    vec2 to_l;\n    for (int i = 0; i < 16; i++)\n    {\n        if (float(i) >= quad_fs_params[0].x)\n        {\n            break;\n        }\n        float att = 1.0;\n        if (quad_fs_params[i * 1 + 5].w < 0.0)\n        {\n            to_l = quad_fs_params[i * 1 + 5].xy / vec2(max(length(quad_fs_params[i * 1 + 5].xy), 9.9999997473787516355514526367188e-05));\n        }\n        else\n        {\n            vec2 _3502 = quad_fs_params[i * 1 + 5].xy - world_xy;\n            float _3505 = length(_3502);\n            att = pow(clamp(1.0 - (_3505 / max(quad_fs_params[i * 1 + 5].w, 0.001000000047497451305389404296875)), 0.0, 1.0), quad_fs_params[i * 1 + 21].w);\n            to_l = _3502 / vec2(max(_3505, 9.9999997473787516355514526367188e-05));\n            if (quad_fs_params[i * 1 + 37].x >= 0.0)\n            {\n                float param = quad_fs_params[i * 1 + 37].x;\n                float param_1 = quad_fs_params[i * 1 + 37].y;\n                vec2 param_2 = -_3502;\n                float param_3 = quad_fs_params[i * 1 + 5].w;\n                att *= light_shadow_sized(param, param_1, param_2, param_3);\n            }\n            int param_4 = i;\n            vec2 param_5 = -_3502;\n            att *= cookie_att(param_4, param_5);\n        }\n        sum += (quad_fs_params[i * 1 + 21].xyz * (att * max(dot(_3456, to_l), 0.0)));\n    }\n    return (sum * quad_fs_params[63].xyz) * (a0 * (1.0 - min(min(_3361, _3374), min(_3387, _3400))));\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _772 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _776 = _772.y;\n    return vec2(_772.x, mix(_776, 1.0 - _776, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _813 = base_mode < 0.5;\n    bool _824;\n    if (!_813)\n    {\n        _824 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _824 = _813;\n    }\n    float _825;\n    if (_824)\n    {\n        _825 = shape_half.x;\n    }\n    else\n    {\n        _825 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _825);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec3 fa_scene_rgb(vec3 c)\n{\n    vec3 param = c;\n    vec3 _744 = scene_rgb(param);\n    return _744;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec3 param = fa_material[0].xyz;\n    vec4 _846 = s.color;\n    vec3 _848 = _846.xyz * fa_scene_rgb(param);\n    s.color.x = _848.x;\n    s.color.y = _848.y;\n    s.color.z = _848.z;\n}\n\nfloat fa_fx_a(vec2 p, vec2 lo, vec2 hi)\n{\n    vec4 _880 = textureLod(tex_smp, clamp(p, lo, hi), 0.0);\n    float _885;\n    if (fa_fx_glyph)\n    {\n        _885 = _880.x;\n    }\n    else\n    {\n        _885 = _880.w;\n    }\n    bool _898 = p.x >= lo.x;\n    bool _906;\n    if (_898)\n    {\n        _906 = p.y >= lo.y;\n    }\n    else\n    {\n        _906 = _898;\n    }\n    bool _914;\n    if (_906)\n    {\n        _914 = p.x <= hi.x;\n    }\n    else\n    {\n        _914 = _906;\n    }\n    bool _922;\n    if (_914)\n    {\n        _922 = p.y <= hi.y;\n    }\n    else\n    {\n        _922 = _914;\n    }\n    return _922 ? _885 : 0.0;\n}\n\nfloat fa_fx_noise(vec2 p)\n{\n    vec2 _1147 = floor(p);\n    vec2 _1150 = fract(p);\n    vec2 _1159 = (_1150 * _1150) * (vec2(3.0) - (_1150 * 2.0));\n    vec2 param = _1147;\n    vec2 param_1 = _1147 + vec2(1.0, 0.0);\n    float _1170 = _1159.x;\n    vec2 param_2 = _1147 + vec2(0.0, 1.0);\n    vec2 param_3 = _1147 + vec2(1.0);\n    return mix(mix(fa_fx_hash(param), fa_fx_hash(param_1), _1170), mix(fa_fx_hash(param_2), fa_fx_hash(param_3), _1170), _1159.y);\n}\n\nfloat fa_fx_noise2(vec2 p)\n{\n    vec2 param = p;\n    vec2 param_1 = (p * 2.13000011444091796875) + vec2(17.0);\n    return smoothstep(0.1500000059604644775390625, 0.85000002384185791015625, (0.64999997615814208984375 * fa_fx_noise(param)) + (0.3499999940395355224609375 * fa_fx_noise(param_1)));\n}\n\nvec2 fa_fx_dir(int i, float r)\n{\n    float _931 = float((i % 3) - 1);\n    vec2 d = vec2(_931, float((i / 3) - 1));\n    bool _939 = _931 != 0.0;\n    bool _945;\n    if (_939)\n    {\n        _945 = d.y != 0.0;\n    }\n    else\n    {\n        _945 = _939;\n    }\n    if (_945 && (r > 1.5))\n    {\n        d *= 0.707106769084930419921875;\n    }\n    return d;\n}\n\nfloat fa_fx_ring(vec2 p, vec2 lo, vec2 hi, vec2 upp, float w, int rings, bool lowest)\n{\n    float m = float(lowest);\n    float _975;\n    float _1027;\n    for (int k = 1; k <= rings; k++)\n    {\n        if ((w >= 1.0) && (rings > 1))\n        {\n            _975 = mix(1.0, w, float(k - 1) / float(rings - 1));\n        }\n        else\n        {\n            _975 = (w * float(k)) / float(rings);\n        }\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = _975;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _975) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            float _1025 = fa_fx_a(param_2, param_3, param_4);\n            if (lowest)\n            {\n                _1027 = min(m, _1025);\n            }\n            else\n            {\n                _1027 = max(m, _1025);\n            }\n            m = _1027;\n        }\n    }\n    return m;\n}\n\nfloat fa_fx_glow(vec2 p, vec2 lo, vec2 hi, vec2 upp, float radius, int rings)\n{\n    float s = 0.0;\n    float _1048 = float(rings);\n    for (int k = 1; k <= rings; k++)\n    {\n        float _1064 = (radius * float(k)) / _1048;\n        float _1071 = 1.0 - (float(k - 1) / _1048);\n        for (int i = 0; i < 8; i++)\n        {\n            int param = i + (i / 4);\n            float param_1 = 99.0;\n            vec2 param_2 = p + ((fa_fx_dir(param, param_1) * _1064) * upp);\n            vec2 param_3 = lo;\n            vec2 param_4 = hi;\n            s += (_1071 * fa_fx_a(param_2, param_3, param_4));\n        }\n    }\n    return (s / (4.0 * (_1048 + 1.0))) * 2.0;\n}\n\nvec4 fa_fx_apply(vec4 c)\n{\n    vec2 _2219 = fa_fx_p - fa_fx_lo;\n    vec2 _2224 = _2219 / max(fa_fx_hi - fa_fx_lo, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _2228 = fa_fx_upp * 0.00999999977648258209228515625;\n    vec2 _2229 = fa_fx_lo - _2228;\n    vec2 _2234 = fa_fx_hi + _2228;\n    bool _2240 = fa_fx_p.x >= _2229.x;\n    bool _2248;\n    if (_2240)\n    {\n        _2248 = fa_fx_p.y >= _2229.y;\n    }\n    else\n    {\n        _2248 = _2240;\n    }\n    bool _2256;\n    if (_2248)\n    {\n        _2256 = fa_fx_p.x <= _2234.x;\n    }\n    else\n    {\n        _2256 = _2248;\n    }\n    bool _2264;\n    if (_2256)\n    {\n        _2264 = fa_fx_p.y <= _2234.y;\n    }\n    else\n    {\n        _2264 = _2256;\n    }\n    bool inside = _2264;\n    bool _2266 = !_2264;\n    bool _2272;\n    if (_2266)\n    {\n        _2272 = (fa_fx_mask & 512) != 0;\n    }\n    else\n    {\n        _2272 = _2266;\n    }\n    if (_2272)\n    {\n        vec2 _2279 = fa_fx_split.xy * fa_fx_upp;\n        vec2 param = fa_fx_p - _2279;\n        bool _2284 = fa_fx_in(param);\n        bool _2293;\n        if (!_2284)\n        {\n            vec2 param_1 = fa_fx_p + _2279;\n            _2293 = fa_fx_in(param_1);\n        }\n        else\n        {\n            _2293 = _2284;\n        }\n        inside = _2293;\n    }\n    float _2296;\n    if (inside)\n    {\n        _2296 = c.w;\n    }\n    else\n    {\n        _2296 = 0.0;\n    }\n    float alpha = _2296;\n    vec3 rgb = c.xyz;\n    vec2 param_2 = fa_fx_p;\n    vec2 param_3 = _2229;\n    vec2 param_4 = _2234;\n    float _2313 = fa_fx_a(param_2, param_3, param_4);\n    float fade = 1.0;\n    float n = 0.0;\n    if ((fa_fx_mask & 96) != 0)\n    {\n        vec2 param_5 = (floor(abs(_2219) / fa_fx_upp) / vec2(max(fa_fx_grain, 0.5))) + (fa_fx_cell * 17.3099994659423828125);\n        n = fa_fx_noise2(param_5);\n    }\n    if ((fa_fx_mask & 32) != 0)\n    {\n        float _2356 = mix((-0.039999999105930328369140625) - fa_fx_dis_b.x, 1.0, fa_fx_dis_a.w);\n        float _2363 = smoothstep(_2356, _2356 + 0.0199999995529651641845703125, n);\n        float _2367 = _2356 + fa_fx_dis_b.x;\n        alpha *= _2363;\n        vec3 param_6 = fa_fx_dis_a.xyz;\n        vec3 _2387 = scene_rgb(param_6);\n        rgb = mix(rgb, _2387, vec3(((1.0 - smoothstep(_2367, _2367 + 0.0199999995529651641845703125, n)) * _2363) * fa_fx_dis_b.y));\n        fade *= (1.0 - fa_fx_dis_a.w);\n    }\n    if ((fa_fx_mask & 64) != 0)\n    {\n        float _2426 = ((dot(_2224 - vec2(0.5), fa_fx_burn_c.yz) / ((abs(fa_fx_burn_c.y) + abs(fa_fx_burn_c.z)) + 9.9999997473787516355514526367188e-05)) + 0.5) + ((n - 0.5) * 0.300000011920928955078125);\n        float _2437 = mix((-0.1500000059604644775390625) - fa_fx_burn_c.x, 1.14999997615814208984375, fa_fx_burn_a.w);\n        float _2443 = smoothstep(_2437, _2437 + 0.0199999995529651641845703125, _2426);\n        float _2447 = _2437 + fa_fx_burn_c.x;\n        alpha *= _2443;\n        vec3 _2487 = rgb;\n        vec3 param_7 = fa_fx_burn_b.xyz;\n        vec3 _2491 = scene_rgb(param_7);\n        vec3 _2494 = mix(_2487, _2491, vec3((((1.0 - smoothstep(_2447, _2447 + max(2.0 * fa_fx_burn_c.x, 0.00999999977648258209228515625), _2426)) * _2443) * fa_fx_burn_b.w) * smoothstep(0.0, 0.0500000007450580596923828125, fa_fx_burn_a.w)));\n        rgb = _2494;\n        vec3 param_8 = fa_fx_burn_a.xyz;\n        vec3 _2499 = scene_rgb(param_8);\n        rgb = mix(_2494, _2499, vec3(((1.0 - smoothstep(_2447, _2447 + 0.0199999995529651641845703125, _2426)) * _2443) * fa_fx_burn_c.w));\n        fade *= (1.0 - fa_fx_burn_a.w);\n    }\n    if (fa_fx_pass != 1)\n    {\n        if ((fa_fx_mask & 65536) != 0)\n        {\n            float _2520 = cos(fa_fx_grad_b.w);\n            float _2523 = sin(fa_fx_grad_b.w);\n            vec3 param_9 = mix(fa_fx_grad_a.xyz, fa_fx_grad_b.xyz, vec3(clamp((dot(_2224 - vec2(0.5), vec2(_2520, _2523)) / ((abs(_2520) + abs(_2523)) + 9.9999997473787516355514526367188e-05)) + 0.5, 0.0, 1.0)));\n            vec3 _2551 = scene_rgb(param_9);\n            rgb = mix(rgb, _2551, vec3(fa_fx_grad_a.w));\n        }\n        if ((fa_fx_mask & 32768) != 0)\n        {\n            float _2586 = step(0.5, fract(((fa_fx_p.y - fa_fx_lo.y) / (fa_fx_upp.y * fa_fx_holo_b.x)) + fa_fx_holo_b.z));\n            vec2 param_10 = vec2(fa_fx_holo_b.w, 7.0);\n            vec3 param_11 = fa_fx_holo_a.xyz;\n            vec3 _2602 = scene_rgb(param_11);\n            rgb = mix(rgb, ((_2602 * (0.25 + (1.10000002384185791015625 * dot(rgb, vec3(0.2989999949932098388671875, 0.58700001239776611328125, 0.114000000059604644775390625))))) * (1.0 - (0.449999988079071044921875 * _2586))) * (1.0 - (fa_fx_holo_b.y * fa_fx_hash(param_10))), vec3(fa_fx_holo_a.w));\n            alpha *= mix(1.0, 0.89999997615814208984375 - (0.4000000059604644775390625 * _2586), fa_fx_holo_a.w);\n        }\n        if ((fa_fx_mask & 2) != 0)\n        {\n            vec2 param_12 = fa_fx_p;\n            vec2 param_13 = _2229;\n            vec2 param_14 = _2234;\n            vec2 param_15 = fa_fx_upp;\n            float param_16 = fa_fx_inner_b.x;\n            int param_17 = int(fa_fx_inner_b.y + 0.5);\n            bool param_18 = true;\n            vec3 param_19 = fa_fx_inner_a.xyz;\n            vec3 _2661 = scene_rgb(param_19);\n            rgb = mix(rgb, _2661, vec3((_2313 * (1.0 - fa_fx_ring(param_12, param_13, param_14, param_15, param_16, param_17, param_18))) * fa_fx_inner_a.w));\n        }\n        if ((fa_fx_mask & 4) != 0)\n        {\n            vec3 param_20 = fa_fx_flash_a.xyz;\n            vec3 _2680 = scene_rgb(param_20);\n            rgb = mix(rgb, _2680, vec3(fa_fx_flash_a.w));\n        }\n        if ((fa_fx_mask & 8) != 0)\n        {\n            float _2713 = max(fa_fx_shine_b.y, 0.001000000047497451305389404296875);\n            float _2718 = 0.5 * _2713;\n            vec3 param_21 = fa_fx_shine_a.xyz;\n            vec3 _2736 = scene_rgb(param_21);\n            rgb = mix(rgb, _2736, vec3((1.0 - smoothstep(0.0, _2718, abs(((dot(_2224 - vec2(0.5), fa_fx_shine_b.zw) / ((abs(fa_fx_shine_b.z) + abs(fa_fx_shine_b.w)) + 9.9999997473787516355514526367188e-05)) + 0.5) - mix((-0.5) * _2713, 1.0 + _2718, fa_fx_shine_b.x)))) * fa_fx_shine_a.w));\n        }\n    }\n    vec4 acc = vec4(0.0);\n    if (fa_fx_pass != 2)\n    {\n        float _2752 = color.w * fade;\n        if ((fa_fx_mask & 128) != 0)\n        {\n            int _2770 = int(fa_fx_shad_b.w + 0.5);\n            vec2 _2774 = fa_fx_p - (fa_fx_shad_b.xy * fa_fx_upp);\n            vec2 param_22 = _2774;\n            vec2 param_23 = _2229;\n            vec2 param_24 = _2234;\n            float s = 2.0 * fa_fx_a(param_22, param_23, param_24);\n            for (int i = 0; i < _2770; i++)\n            {\n                int param_25 = i + (i / 4);\n                float param_26 = 99.0;\n                vec2 param_27 = _2774 + ((fa_fx_dir(param_25, param_26) * fa_fx_shad_b.z) * fa_fx_upp);\n                vec2 param_28 = _2229;\n                vec2 param_29 = _2234;\n                s += fa_fx_a(param_27, param_28, param_29);\n            }\n            float _2826 = ((s / (2.0 + float(_2770))) * fa_fx_shad_a.w) * _2752;\n            vec3 param_30 = fa_fx_shad_a.xyz;\n            vec3 _2830 = scene_rgb(param_30);\n            acc = vec4(_2830 * _2826, _2826);\n        }\n        if ((fa_fx_mask & 16) != 0)\n        {\n            vec2 param_31 = fa_fx_p;\n            vec2 param_32 = _2229;\n            vec2 param_33 = _2234;\n            vec2 param_34 = fa_fx_upp;\n            float param_35 = fa_fx_glow_b.x;\n            int param_36 = int(fa_fx_glow_b.y + 0.5);\n            float _2866 = clamp(fa_fx_glow(param_31, param_32, param_33, param_34, param_35, param_36) * fa_fx_glow_a.w, 0.0, 1.0) * _2752;\n            vec3 param_37 = fa_fx_glow_a.xyz;\n            vec3 _2870 = scene_rgb(param_37);\n            acc = vec4(_2870 * _2866, _2866) + (acc * (1.0 - _2866));\n        }\n        if ((fa_fx_mask & 1) != 0)\n        {\n            vec2 param_38 = fa_fx_p;\n            vec2 param_39 = _2229;\n            vec2 param_40 = _2234;\n            vec2 param_41 = fa_fx_upp;\n            float param_42 = fa_fx_outl_b.x;\n            int param_43 = int(fa_fx_outl_b.y + 0.5);\n            bool param_44 = false;\n            float _2915 = ((fa_fx_ring(param_38, param_39, param_40, param_41, param_42, param_43, param_44) * (1.0 - _2313)) * fa_fx_outl_a.w) * _2752;\n            vec3 param_45 = fa_fx_outl_a.xyz;\n            vec3 _2919 = scene_rgb(param_45);\n            acc = vec4(_2919 * _2915, _2915) + (acc * (1.0 - _2915));\n        }\n    }\n    if (fa_fx_pass == 1)\n    {\n        alpha = 0.0;\n    }\n    vec4 _2944 = acc;\n    vec4 _2948 = vec4(rgb * alpha, alpha) + (_2944 * (1.0 - alpha));\n    acc = _2948;\n    vec3 _2952;\n    if (_2948.w > 9.9999997473787516355514526367188e-06)\n    {\n        _2952 = acc.xyz / vec3(acc.w);\n    }\n    else\n    {\n        _2952 = rgb;\n    }\n    return vec4(_2952, acc.w);\n}\n\nvoid main()\n{\n    fa_fx_ddx = dFdx(uv);\n    fa_fx_ddy = dFdy(uv);\n    fa_fx_glyph = false;\n    fa_fx_pass = 0;\n    bool _3899 = fa_fx_v > 0.5;\n    if (_3899)\n    {\n        fa_fx_begin();\n    }\n    else\n    {\n        fa_fx_p = uv;\n    }\n    float mode = params.x;\n    bool _3911 = params.x > 31.5;\n    if (_3911)\n    {\n        mode -= 32.0;\n    }\n    float _3919 = mode;\n    bool _3921 = _3919 > 15.5;\n    if (_3921)\n    {\n        mode -= 16.0;\n    }\n    float _3929 = mode;\n    bool _3931 = _3929 > 7.5;\n    if (_3931)\n    {\n        mode -= 8.0;\n    }\n    if (mode < 0.5)\n    {\n        frag_color = fa_fx_color() * color;\n        if (_3921)\n        {\n            vec4 param = frag_color;\n            float param_1 = 5.0;\n            frag_color = vec4(lit_color(param, param_1), frag_color.w);\n        }\n    }\n    else\n    {\n        if (mode > 6.5)\n        {\n            frag_color = shape_color();\n            if (_3921)\n            {\n                vec4 param_2 = frag_color;\n                float param_3 = 5.0;\n                frag_color = vec4(lit_color(param_2, param_3), frag_color.w);\n            }\n        }\n        else\n        {\n            if (mode > 4.5)\n            {\n                vec4 _3989 = fa_fx_color();\n                vec4 _3991 = _3989 * color;\n                vec4 param_4 = _3991;\n                float param_5 = mode;\n                float _3998 = _3991.w;\n                frag_color = vec4(lit_color(param_4, param_5), _3998);\n                if (quad_fs_params[63].w > 0.5)\n                {\n                    float param_6 = _3998;\n                    float param_7 = mode;\n                    vec4 _4014 = frag_color;\n                    vec3 _4016 = _4014.xyz + rim_color(param_6, param_7);\n                    frag_color.x = _4016.x;\n                    frag_color.y = _4016.y;\n                    frag_color.z = _4016.z;\n                }\n            }\n            else\n            {\n                if (mode > 3.5)\n                {\n                    if (_3899)\n                    {\n                        if (fa_fx_pass == 1)\n                        {\n                            frag_color = vec4(0.0);\n                        }\n                        else\n                        {\n                            vec4 _4038 = fa_fx_picture();\n                            vec3 param_8 = color.xyz;\n                            vec3 _4042 = fa_fx_recolor(param_8);\n                            frag_color = vec4(_4042 * _4038.xyz, color.w * _4038.w);\n                        }\n                    }\n                    else\n                    {\n                        frag_color = vec4(color.xyz, color.w * texture(tex_smp, uv).x);\n                    }\n                }\n                else\n                {\n                    float _4074 = length(uv);\n                    float _4077 = fwidth(_4074);\n                    float _4078 = max(_4077, 9.9999997473787516355514526367188e-05);\n                    float cov;\n                    if (mode < 1.5)\n                    {\n                        cov = clamp(((1.0 - _4074) / _4078) + 0.5, 0.0, 1.0);\n                    }\n                    else\n                    {\n                        if (mode < 2.5)\n                        {\n                            cov = clamp(((1.0 - _4074) / _4078) + 0.5, 0.0, 1.0) * clamp(((_4074 - params.y) / _4078) + 0.5, 0.0, 1.0);\n                        }\n                        else\n                        {\n                            float _4118 = clamp(1.0 - _4074, 0.0, 1.0);\n                            cov = (_4118 * _4118) * (3.0 - (2.0 * _4118));\n                        }\n                    }\n                    vec3 _4127;\n                    if (_3921)\n                    {\n                        vec4 param_9 = color;\n                        float param_10 = 5.0;\n                        _4127 = lit_color(param_9, param_10);\n                    }\n                    else\n                    {\n                        _4127 = color.xyz;\n                    }\n                    frag_color = vec4(_4127, color.w * cov);\n                }\n            }\n        }\n    }\n    if (quad_fs_params[61].w > 0.5)\n    {\n        vec3 e = quad_fs_params[61].xyz;\n        if (quad_fs_params[61].w > 1.5)\n        {\n            vec3 param_11 = textureGrad(fx_emissive_tex_smp, (fa_fx_p * quad_fs_params[62].xy) + quad_fs_params[62].zw, fa_fx_ddx * quad_fs_params[62].xy, fa_fx_ddy * quad_fs_params[62].xy).xyz;\n            float param_12 = quad_fs_params[61].w - 2.0;\n            vec3 _4191 = fa_tex_fix(param_11, param_12);\n            e *= _4191;\n        }\n        vec4 _4195 = frag_color;\n        vec3 _4197 = _4195.xyz + e;\n        frag_color.x = _4197.x;\n        frag_color.y = _4197.y;\n        frag_color.z = _4197.z;\n    }\n    float param_13 = mode;\n    QuadInput _4207 = fa_quad_input(param_13);\n    vec4 _4532 = frag_color;\n    fa_inst_load();\n    QuadInput param_14 = QuadInput(fa_fx_p, _4207.color, _4207.world_pos, _4207.screen_uv, _4207.time, _4207.mode, _4207.custom, _4207.life);\n    QuadSurface param_15 = QuadSurface(_4532);\n    fragment(param_14, param_15);\n    _4532 = param_15.color;\n    frag_color = param_15.color;\n    if (_3899)\n    {\n        vec4 param_16 = frag_color;\n        frag_color = fa_fx_apply(param_16);\n    }\n    if (_3911)\n    {\n        vec4 _4232 = frag_color;\n        vec3 param_17 = color2.xyz;\n        vec3 _4237 = scene_rgb(param_17);\n        vec3 _4241 = mix(_4232.xyz, _4237, vec3(color2.w));\n        frag_color.x = _4241.x;\n        frag_color.y = _4241.y;\n        frag_color.z = _4241.z;\n    }\n    if (_3931)\n    {\n        frag_color = vec4(mix(vec3(1.0), frag_color.xyz, vec3(frag_color.w)), 1.0);\n    }\n    bool _4264 = quad_fs_params[53].w > 0.0;\n    bool _4272;\n    if (!_4264)\n    {\n        _4272 = quad_fs_params[54].y > 0.0;\n    }\n    else\n    {\n        _4272 = _4264;\n    }\n    if (_4272)\n    {\n        vec3 _4286 = vec3(world_xy, world_z) - quad_fs_params[56].xyz;\n        float _4292 = dot(_4286, quad_fs_params[55].xyz);\n        bool _4296 = quad_fs_params[55].w > 0.5;\n        float _4297;\n        if (_4296)\n        {\n            _4297 = _4292;\n        }\n        else\n        {\n            _4297 = length(_4286);\n        }\n        float _4309 = _4297 - quad_fs_params[54].x;\n        if (_4309 > 0.0)\n        {\n            float _4318 = quad_fs_params[53].w * _4309;\n            float tau = _4318 * _4318;\n            if (quad_fs_params[54].y > 0.0)\n            {\n                float _4334;\n                if (_4296)\n                {\n                    _4334 = world_xy.y - (quad_fs_params[55].y * _4292);\n                }\n                else\n                {\n                    _4334 = quad_fs_params[56].y;\n                }\n                float _4355 = mix(_4334, world_xy.y, clamp(quad_fs_params[54].x / _4297, 0.0, 1.0));\n                float _4359 = world_xy.y - _4355;\n                float _4364 = _4355 - quad_fs_params[54].z;\n                float _4369 = world_xy.y - quad_fs_params[54].z;\n                bool _4372 = _4364 <= 0.0;\n                bool _4373 = !_4372;\n                bool _4379;\n                if (_4373)\n                {\n                    _4379 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4379 = _4372;\n                }\n                float _4380;\n                if (_4379)\n                {\n                    _4380 = quad_fs_params[54].y;\n                }\n                else\n                {\n                    _4380 = quad_fs_params[54].y * exp(-min(quad_fs_params[54].w * _4364, 80.0));\n                }\n                bool _4407;\n                if (_4373)\n                {\n                    _4407 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4407 = _4372;\n                }\n                float _4408;\n                if (_4407)\n                {\n                    _4408 = quad_fs_params[54].y * _4364;\n                }\n                else\n                {\n                    _4408 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4364, 80.0)))) / quad_fs_params[54].w;\n                }\n                bool _4433 = _4369 <= 0.0;\n                bool _4440;\n                if (!_4433)\n                {\n                    _4440 = quad_fs_params[54].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _4440 = _4433;\n                }\n                float _4441;\n                if (_4440)\n                {\n                    _4441 = quad_fs_params[54].y * _4369;\n                }\n                else\n                {\n                    _4441 = (quad_fs_params[54].y * (1.0 - exp(-min(quad_fs_params[54].w * _4369, 80.0)))) / quad_fs_params[54].w;\n                }\n                float _4468;\n                if (abs(_4359) < 0.001000000047497451305389404296875)\n                {\n                    _4468 = _4380;\n                }\n                else\n                {\n                    _4468 = (_4441 - _4408) / _4359;\n                }\n                tau += (_4309 * max(_4468, 0.0));\n            }\n            vec4 _4491 = frag_color;\n            vec3 _4499 = mix(_4491.xyz, quad_fs_params[53].xyz, vec3(clamp(1.0 - exp(-clamp(tau, 0.0, 80.0)), 0.0, 1.0)));\n            frag_color.x = _4499.x;\n            frag_color.y = _4499.y;\n            frag_color.z = _4499.z;\n        }\n    }\n}\n\n",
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
            "inst_name": "_761",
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
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_839",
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
      "fs": "#version 430\n\nstruct QuadInput\n{\n    vec2 uv;\n    vec4 color;\n    vec2 world_pos;\n    vec2 screen_uv;\n    float time;\n    float mode;\n    vec4 custom;\n    float life;\n};\n\nstruct QuadSurface\n{\n    vec4 color;\n};\n\nuniform vec4 quad_fs_params[103];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D tex_smp;\n\nlayout(location = 7) in vec3 xform;\nlayout(location = 0) in vec2 uv;\nlayout(location = 1) in vec4 color;\nlayout(location = 3) in vec2 world_xy;\nlayout(location = 5) in vec2 shape_half;\nlayout(location = 0) out vec4 frag_color;\nlayout(location = 2) in vec2 params;\nlayout(location = 4) in vec4 color2;\nlayout(location = 6) in vec2 shape_rs;\nlayout(location = 8) in float world_z;\nlayout(location = 9) flat in float fa_fx_v;\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _107 = fa_linear_to_srgb(param);\n        c = _107;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _116 = fa_srgb_to_linear(param_1);\n            c = _116;\n        }\n    }\n    return c;\n}\n\nvec2 fa_screen_uv()\n{\n    vec2 _169 = (gl_FragCoord.xy - vec2(quad_fs_params[60].w, 0.0)) * quad_fs_params[60].xy;\n    float _174 = _169.y;\n    return vec2(_169.x, mix(_174, 1.0 - _174, quad_fs_params[60].z));\n}\n\nQuadInput fa_quad_input(float base_mode)\n{\n    bool _217 = base_mode < 0.5;\n    bool _228;\n    if (!_217)\n    {\n        _228 = (base_mode > 2.5) && (base_mode < 3.5);\n    }\n    else\n    {\n        _228 = _217;\n    }\n    float _229;\n    if (_228)\n    {\n        _229 = shape_half.x;\n    }\n    else\n    {\n        _229 = 0.0;\n    }\n    return QuadInput(uv, color, world_xy, fa_screen_uv(), quad_fs_params[57].x, base_mode, vec4(0.0), _229);\n}\n\nvoid fa_inst_load()\n{\n}\n\nvec3 scene_rgb(inout vec3 c)\n{\n    if (xform.x > 0.5)\n    {\n        vec3 param = c;\n        vec3 _132 = fa_srgb_to_linear(param);\n        c = _132;\n    }\n    return c;\n}\n\nvec3 fa_scene_rgb(vec3 c)\n{\n    vec3 param = c;\n    vec3 _138 = scene_rgb(param);\n    return _138;\n}\n\nvoid fragment(QuadInput i, inout QuadSurface s)\n{\n    vec3 param = fa_material[0].xyz;\n    vec4 _250 = s.color;\n    vec3 _252 = _250.xyz * fa_scene_rgb(param);\n    s.color.x = _252.x;\n    s.color.y = _252.y;\n    s.color.z = _252.z;\n}\n\nvoid main()\n{\n    vec4 _271 = texture(tex_smp, uv);\n    vec3 param = _271.xyz;\n    float param_1 = xform.y;\n    vec3 _280 = fa_tex_fix(param, param_1);\n    frag_color = vec4(_280, _271.w) * color;\n    float param_2 = 0.0;\n    vec4 _336 = frag_color;\n    fa_inst_load();\n    QuadInput param_3 = fa_quad_input(param_2);\n    QuadSurface param_4 = QuadSurface(_336);\n    fragment(param_3, param_4);\n    _336 = param_4.color;\n    frag_color = param_4.color;\n}\n\n",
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
            "inst_name": "_157",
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
